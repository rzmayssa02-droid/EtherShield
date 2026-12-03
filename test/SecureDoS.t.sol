pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SecureDoS.sol";

contract RejectEtherSecure {
    receive() external payable {
        revert("ETH rejected");
    }

    function attemptWithdraw(SecureDoS vault) external {
        vault.withdraw();
    }
}

contract SecureDoSTest is Test {
    SecureDoS vault;
    RejectEtherSecure attacker;

    address payable userA = payable(address(0xA11CE));
    address payable userB = payable(address(0xB0B));

    function setUp() public {
        attacker = new RejectEtherSecure();

        address payable[] memory recipients = new address payable[](3);
        recipients[0] = userA;
        recipients[1] = payable(address(attacker));
        recipients[2] = userB;

        vault = new SecureDoS(recipients);

        vm.deal(address(this), 3 ether);
        vault.fund{value: 3 ether}();
    }

    function test_RevertingRecipientDoesNotBlockOthers() public {
        vault.distribute();

        assertEq(vault.pendingWithdrawals(userA), 1 ether);
        assertEq(vault.pendingWithdrawals(address(attacker)), 1 ether);
        assertEq(vault.pendingWithdrawals(userB), 1 ether);

        vm.expectRevert("Transfer failed");
        attacker.attemptWithdraw(vault);

        vm.prank(userA);
        vault.withdraw();

        vm.prank(userB);
        vault.withdraw();

        assertEq(userA.balance, 1 ether);
        assertEq(userB.balance, 1 ether);
        assertEq(address(vault).balance, 1 ether);
        assertEq(vault.pendingWithdrawals(address(attacker)), 1 ether);
    }

    function test_DoubleWithdrawalBlocked() public {
        vault.distribute();

        vm.prank(userA);
        vault.withdraw();

        vm.prank(userA);
        vm.expectRevert("No funds");
        vault.withdraw();

        assertEq(userA.balance, 1 ether);
    }
}
