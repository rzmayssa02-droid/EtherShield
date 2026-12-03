// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "forge-std/StdInvariant.sol";
import "../src/SecureVault.sol";

contract VaultReentryProbe {
    SecureVault public vault;
    bool public triedReentry;
    bool public reentrySucceeded;
    bool private withdrawing;

    constructor(SecureVault _vault) {
        vault = _vault;
    }

    function attack() external payable {
        require(msg.value > 0, "No amount");

        triedReentry = false;
        reentrySucceeded = false;

        vault.deposit{value: msg.value}();

        withdrawing = true;
        vault.withdraw();
        withdrawing = false;

        (bool ok,) = payable(msg.sender).call{value: address(this).balance}("");
        require(ok, "Return failed");
    }

    receive() external payable {
        if (withdrawing && !triedReentry) {
            triedReentry = true;

            (bool ok,) = address(vault).call(abi.encodeWithSelector(SecureVault.withdraw.selector));

            reentrySucceeded = ok;
        }
    }
}

contract VaultHandler is Test {
    SecureVault public vault;

    address[3] public users;
    uint256[3] public expectedBalances;
    uint256 public totalExpected;
    VaultReentryProbe public probe;
    uint256 public attackAttempts;
    uint256 public successfulReentries;
    uint256 public profitableAttacks;

    constructor(SecureVault _vault) {
        vault = _vault;
        probe = new VaultReentryProbe(_vault);

        users[0] = address(0xA11CE);
        users[1] = address(0xB0B);
        users[2] = address(0xCAFE);
    }

    function deposit(uint8 userSeed, uint96 amountSeed) external {
        uint256 index = uint256(userSeed) % 3;
        address user = users[index];

        uint256 amount = bound(uint256(amountSeed), 1, 10 ether);

        vm.deal(user, user.balance + amount);

        vm.prank(user);
        vault.deposit{value: amount}();

        expectedBalances[index] += amount;
        totalExpected += amount;
    }

    function withdraw(uint8 userSeed) external {
        uint256 index = uint256(userSeed) % 3;
        address user = users[index];

        uint256 amount = expectedBalances[index];

        if (amount == 0) {
            return;
        }

        vm.prank(user);
        vault.withdraw();

        expectedBalances[index] = 0;
        totalExpected -= amount;
    }

    function attemptReentrancy(uint96 rawAmount) external {
        uint256 amount = bound(uint256(rawAmount), 1, 1 ether);

        uint256 expectedBalance = address(this).balance + amount;
        vm.deal(address(this), expectedBalance);

        probe.attack{value: amount}();

        attackAttempts++;

        if (probe.reentrySucceeded()) {
            successfulReentries++;
        }

        if (address(this).balance > expectedBalance) {
            profitableAttacks++;
        }
    }

    receive() external payable {}
}

contract SecureVaultInvariantTest is StdInvariant, Test {
    SecureVault vault;
    VaultHandler handler;

    function setUp() public {
        vault = new SecureVault();
        handler = new VaultHandler(vault);
        targetContract(address(handler));

        bytes4[] memory selectors = new bytes4[](3);
        selectors[0] = VaultHandler.deposit.selector;
        selectors[1] = VaultHandler.withdraw.selector;
        selectors[2] = VaultHandler.attemptReentrancy.selector;

        targetSelector(FuzzSelector({addr: address(handler), selectors: selectors}));
    }

    function invariant_VaultBalanceMatchesDeposits() public view {
        assertEq(address(vault).balance, handler.totalExpected(), "Vault balance does not match expected funds");
    }

    function invariant_UserBalancesStayCorrect() public view {
        uint256 sum;

        for (uint256 i = 0; i < 3; i++) {
            uint256 expected = handler.expectedBalances(i);
            uint256 actual = vault.balances(handler.users(i));

            assertEq(actual, expected, "Incorrect user balance");

            sum += actual;
        }

        assertEq(sum, handler.totalExpected());
    }

    function test_ReentryCallbackExecuted() public {
        handler.deposit(0, uint96(5 ether));

        handler.attemptReentrancy(uint96(1 ether));

        VaultReentryProbe probe = handler.probe();

        assertEq(handler.attackAttempts(), 1);
        assertTrue(probe.triedReentry(), "Reentry not attempted");
        assertFalse(probe.reentrySucceeded(), "Reentry succeeded");

        assertEq(handler.successfulReentries(), 0);
        assertEq(handler.profitableAttacks(), 0);

        assertEq(address(vault).balance, 5 ether);
        assertEq(vault.balances(handler.users(0)), 5 ether);
        assertEq(handler.totalExpected(), 5 ether);
        assertEq(address(probe).balance, 0);
    }

    function invariant_ReentrancyNeverSucceeds() public view {
        assertEq(handler.successfulReentries(), 0, "Reentrancy succeeded");

        assertEq(handler.profitableAttacks(), 0, "Attacker gained extra funds");
    }
}
