// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SecureVault.sol";

contract SecureVaultFuzzTest is Test {
    SecureVault vault;

    address alice = address(0xA11CE);
    address bob = address(0xB0B);

    function setUp() public {
        vault = new SecureVault();
    }

    function testFuzz_DepositAndWithdraw(uint96 rawAmount) public {
        uint256 amount = bound(uint256(rawAmount), 1, 100 ether);

        vm.deal(alice, amount);

        vm.prank(alice);
        vault.deposit{value: amount}();

        assertEq(vault.balances(alice), amount);
        assertEq(address(vault).balance, amount);

        vm.prank(alice);
        vault.withdraw();

        assertEq(vault.balances(alice), 0);
        assertEq(address(vault).balance, 0);
        assertEq(alice.balance, amount);
    }

    function testFuzz_UsersFundsStaySeparate(uint96 rawAlice, uint96 rawBob) public {
        uint256 amountAlice = bound(uint256(rawAlice), 1, 100 ether);
        uint256 amountBob = bound(uint256(rawBob), 1, 100 ether);

        vm.deal(alice, amountAlice);
        vm.deal(bob, amountBob);

        vm.prank(alice);
        vault.deposit{value: amountAlice}();

        vm.prank(bob);
        vault.deposit{value: amountBob}();

        assertEq(address(vault).balance, amountAlice + amountBob);

        vm.prank(alice);
        vault.withdraw();

        assertEq(vault.balances(alice), 0);
        assertEq(vault.balances(bob), amountBob);
        assertEq(address(vault).balance, amountBob);

        vm.prank(bob);
        vault.withdraw();

        assertEq(address(vault).balance, 0);
        assertEq(alice.balance, amountAlice);
        assertEq(bob.balance, amountBob);
    }
}
