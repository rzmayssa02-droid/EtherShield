pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/VulnerableFrontRunning.sol";

contract VulnerableFrontRunningTest is Test {
    VulnerableFrontRunning vault;

    address alice = address(0xA11CE);
    address attacker = address(0xB0B);

    string answer = "secret";

    function setUp() public {
        vm.deal(address(this), 1 ether);

        bytes32 answerHash = keccak256(bytes(answer));

        vault = new VulnerableFrontRunning{value: 1 ether}(answerHash);
    }

    function test_AliceWinsWhenFirst() public {
        vm.prank(alice);
        vault.submitAnswer(answer);

        assertEq(vault.winner(), alice);
        assertEq(alice.balance, 1 ether);

        vm.prank(attacker);
        vm.expectRevert("Reward claimed");
        vault.submitAnswer(answer);
    }

    function test_AttackerWinsWhenFirst() public {
        vm.prank(attacker);
        vault.submitAnswer(answer);

        assertEq(vault.winner(), attacker);
        assertEq(attacker.balance, 1 ether);

        vm.prank(alice);
        vm.expectRevert("Reward claimed");
        vault.submitAnswer(answer);
    }
}
