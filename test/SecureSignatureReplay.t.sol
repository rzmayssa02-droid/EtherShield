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

    function signClaim(uint256 amount, uint256 nonce, uint256 deadline)
        internal
        view
        returns (uint8, bytes32, bytes32)
    {
        bytes32 message = keccak256(abi.encode(address(vault), block.chainid, recipient, amount, nonce, deadline));

        bytes32 digest = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", message));

        return vm.sign(signerKey, digest);
    }

    function test_ValidClaimWorks() public {
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1, deadline);

        vault.claim(recipient, 1 ether, 1, deadline, v, r, s);

        assertEq(recipient.balance, 1 ether);
        assertTrue(vault.usedNonces(1));
    }

    function test_SignatureReplayBlocked() public {
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1, deadline);

        vault.claim(recipient, 1 ether, 1, deadline, v, r, s);

        vm.expectRevert("Nonce already used");
        vault.claim(recipient, 1 ether, 1, deadline, v, r, s);

        assertEq(recipient.balance, 1 ether);
        assertEq(address(vault).balance, 4 ether);
    }

    function test_NewNonceWorks() public {
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v1, bytes32 r1, bytes32 s1) = signClaim(1 ether, 1, deadline);

        vault.claim(recipient, 1 ether, 1, deadline, v1, r1, s1);

        (uint8 v2, bytes32 r2, bytes32 s2) = signClaim(1 ether, 2, deadline);

        vault.claim(recipient, 1 ether, 2, deadline, v2, r2, s2);

        assertEq(recipient.balance, 2 ether);
        assertTrue(vault.usedNonces(1));
        assertTrue(vault.usedNonces(2));
    }

    function test_InvalidSignatureRejected() public {
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1, deadline);

        vm.expectRevert("Invalid signature");
        vault.claim(recipient, 2 ether, 1, deadline, v, r, s);
    }

    function test_ExpiredSignatureRejected() public {
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1, deadline);

        vm.warp(deadline + 1);

        vm.expectRevert("Signature expired");
        vault.claim(recipient, 1 ether, 1, deadline, v, r, s);

        assertFalse(vault.usedNonces(1));
        assertEq(address(vault).balance, 5 ether);
    }

    function test_DeadlineCannotBeModified() public {
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, 1, deadline);

        vm.expectRevert("Invalid signature");
        vault.claim(recipient, 1 ether, 1, deadline + 1 days, v, r, s);

        assertFalse(vault.usedNonces(1));
    }

    function test_MalleableSignatureRejected() public {
        uint256 deadline = block.timestamp + 1 days;
        uint256 nonce = 7;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(1 ether, nonce, deadline);

        uint256 curveOrder = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141;

        bytes32 highS = bytes32(curveOrder - uint256(s));
        uint8 flippedV = v == 27 ? 28 : 27;

        vm.expectRevert("Invalid signature");
        vault.claim(recipient, 1 ether, nonce, deadline, flippedV, r, highS);

        assertFalse(vault.usedNonces(nonce));
        assertEq(address(vault).balance, 5 ether);

        // Verify that the original valid signature still works.
        vault.claim(recipient, 1 ether, nonce, deadline, v, r, s);

        assertTrue(vault.usedNonces(nonce));
        assertEq(recipient.balance, 1 ether);
        assertEq(address(vault).balance, 4 ether);
    }
}
