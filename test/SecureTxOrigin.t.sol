pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SecureTxOrigin.sol";

contract TxOriginAttackSimulator {
    SecureTxOrigin public target;

    constructor(SecureTxOrigin _target) {
        target = _target;
    }

    function attack() external {
        target.setWithdrawalFee(1000);
    }
}

contract SecureTxOriginTest is Test {
    SecureTxOrigin vault;
    TxOriginAttackSimulator attacker;

    address admin = address(0x1);

    function setUp() public {
        vm.prank(admin);
        vault = new SecureTxOrigin();

        attacker = new TxOriginAttackSimulator(vault);
    }

    function test_TxOriginAttackBlocked() public {
        vm.prank(admin, admin);
        vm.expectRevert("Not owner");
        attacker.attack();

        assertEq(vault.withdrawalFeeBps(), 0);
    }

    function test_OwnerCanUpdateFee() public {
        vm.prank(admin);
        vault.setWithdrawalFee(500);

        assertEq(vault.withdrawalFeeBps(), 500);
    }

    function test_UnauthorizedUserBlocked() public {
        address unauthorized = address(0x2);

        vm.prank(unauthorized);
        vm.expectRevert("Not owner");
        vault.setWithdrawalFee(500);

        assertEq(vault.withdrawalFeeBps(), 0);
    }
}
