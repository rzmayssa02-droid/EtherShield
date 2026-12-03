pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/VulnerableDoS.sol";

contract RejectEther {
    receive() external payable {
        revert("ETH rejected");
    }
}

contract VulnerableDoSTest is Test {
    VulnerableDoS vault;
    RejectEther attacker;

    address payable userA = payable(address(0xA11CE));
    address payable userB = payable(address(0xB0B));

    function setUp() public {
        attacker = new RejectEther();

        address payable[] memory recipients = new address payable[](3);
        recipients[0] = userA;
        recipients[1] = payable(address(attacker));
        recipients[2] = userB;

        vault = new VulnerableDoS(recipients);

        vm.deal(address(this), 3 ether);
        vault.fund{value: 3 ether}();
    }

    function test_RevertingRecipientBlocksDistribution() public {
        vm.expectRevert("Payment failed");
        vault.distribute();

        assertEq(userA.balance, 0);
        assertEq(userB.balance, 0);
        assertEq(address(vault).balance, 3 ether);
        assertFalse(vault.distributed());
    }
}
