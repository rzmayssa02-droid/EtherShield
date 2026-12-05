pragma solidity ^0.8.20;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract SecureSignatureReplay {
    address public immutable signer;
    mapping(uint256 => bool) public usedNonces;

    constructor(address _signer) payable {
        require(_signer != address(0), "Invalid signer");
        signer = _signer;
    }

    function claim(address recipient, uint256 amount, uint256 nonce, uint256 deadline, uint8 v, bytes32 r, bytes32 s)
        external
    {
        require(recipient != address(0), "Invalid recipient");
        require(!usedNonces[nonce], "Nonce already used");
        require(block.timestamp <= deadline, "Signature expired");

        bytes32 message = keccak256(abi.encode(address(this), block.chainid, recipient, amount, nonce, deadline));

        bytes32 ethSignedMessage = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", message));

        (address recovered, ECDSA.RecoverError recoverError,) = ECDSA.tryRecover(ethSignedMessage, v, r, s);

        require(recoverError == ECDSA.RecoverError.NoError && recovered == signer, "Invalid signature");

        usedNonces[nonce] = true;

        (bool success,) = payable(recipient).call{value: amount}("");
        require(success, "Transfer failed");
    }

    receive() external payable {}
}
