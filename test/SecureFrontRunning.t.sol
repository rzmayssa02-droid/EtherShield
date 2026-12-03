pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SecureFrontRunning.sol";

contract SecureFrontRunningTest is Test {
    SecureFrontRunning vault;

    address alice = address(0xA11CE);
    address attacker = address(0xB0B);

    string answer = "secret";
    bytes32 secret = keccak256("alice-secret");

    function setUp() public {
        vm.deal(address(this), 1 ether);

        vault = new SecureFrontRunning{value: 1 ether}(keccak256(bytes(answer)), 1 days);
    }

    function aliceCommitment() internal view returns (bytes32) {
        return keccak256(abi.encode(alice, answer, secret));
    }

    function test_ValidRevealWorks() public {
        vm.prank(alice);
        vault.commitAnswer(aliceCommitment());

        vm.warp(vault.commitDeadline());

        vm.prank(alice);
        vault.revealAnswer(answer, secret);

        assertEq(vault.winner(), alice);
        assertEq(alice.balance, 1 ether);
    }

    function test_RevealBeforeDeadlineBlocked() public {
        vm.prank(alice);
        vault.commitAnswer(aliceCommitment());

        vm.prank(alice);
        vm.expectRevert("Reveal not started");
        vault.revealAnswer(answer, secret);
    }

    function test_AttackerCannotCopyCommitment() public {
        bytes32 commitment = aliceCommitment();

        vm.prank(alice);
        vault.commitAnswer(commitment);

        vm.prank(attacker);
        vault.commitAnswer(commitment);

        vm.warp(vault.commitDeadline());

        vm.prank(attacker);
        vm.expectRevert("Invalid commitment");
        vault.revealAnswer(answer, secret);

        vm.prank(alice);
        vault.revealAnswer(answer, secret);

        assertEq(vault.winner(), alice);
        assertEq(alice.balance, 1 ether);
        assertEq(attacker.balance, 0);
    }

    function test_CommitAfterDeadlineBlocked() public {
        vm.warp(vault.commitDeadline());

        vm.prank(attacker);
        vm.expectRevert("Commit phase ended");
        vault.commitAnswer(aliceCommitment());
    }

    function test_WrongSecretRejected() public {
        vm.prank(alice);
        vault.commitAnswer(aliceCommitment());

        vm.warp(vault.commitDeadline());

        vm.prank(alice);
        vm.expectRevert("Invalid commitment");
        vault.revealAnswer(answer, keccak256("wrong-secret"));

        assertEq(vault.winner(), address(0));
    }

    function test_DoubleRewardBlocked() public {
        vm.prank(alice);
        vault.commitAnswer(aliceCommitment());

        vm.warp(vault.commitDeadline());

        vm.prank(alice);
        vault.revealAnswer(answer, secret);

        vm.prank(alice);
        vm.expectRevert("Reward claimed");
        vault.revealAnswer(answer, secret);

        assertEq(alice.balance, 1 ether);
    }
}
