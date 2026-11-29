pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SecureSignatureReplay.sol";

contract SecureSignatureReplayTest is Test {
    SecureSignatureReplay vault;

    uint256 signerKey = 0xA11CE;
    address signer;
    address recipient = address(0xB0B);

    function setUp() public {
        vm.deal(address(this), 10 ether);

        signer = vm.addr(signerKey);
        vault = new SecureSignatureReplay{value: 5 ether}(signer);
    }

    function signClaim(uint256 amount, uint256 nonce) internal view returns (uint8, bytes32, bytes32) {
        bytes32 message = keccak256(abi.encode(address(vault), block.chainid, recipient, amount, nonce));

        bytes32 digest = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", message));

        return vm.sign(signerKey, digest);
    }

    function test_ValidClaimWorks() public {
        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1);

        vault.claim(recipient, 1 ether, 1, v, r, s);

        assertEq(recipient.balance, 1 ether);
        assertTrue(vault.usedNonces(1));
    }

    function test_SignatureReplayBlocked() public {
        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1);

        vault.claim(recipient, 1 ether, 1, v, r, s);

        vm.expectRevert("Nonce already used");
        vault.claim(recipient, 1 ether, 1, v, r, s);

        assertEq(recipient.balance, 1 ether);
        assertEq(address(vault).balance, 4 ether);
    }

    function test_NewNonceWorks() public {
        (uint8 v1, bytes32 r1, bytes32 s1) = signClaim(1 ether, 1);
        vault.claim(recipient, 1 ether, 1, v1, r1, s1);

        (uint8 v2, bytes32 r2, bytes32 s2) = signClaim(1 ether, 2);
        vault.claim(recipient, 1 ether, 2, v2, r2, s2);

        assertEq(recipient.balance, 2 ether);
        assertTrue(vault.usedNonces(1));
        assertTrue(vault.usedNonces(2));
    }

    function test_InvalidSignatureRejected() public {
        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1);

        vm.expectRevert("Invalid signature");
        vault.claim(recipient, 2 ether, 1, v, r, s);
    }
}
