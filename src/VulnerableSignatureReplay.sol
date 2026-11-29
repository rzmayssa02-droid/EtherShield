pragma solidity ^0.8.20;

contract VulnerableSignatureReplay {
    address public signer;

    constructor(address _signer) payable {
        require(_signer != address(0), "Invalid signer");
        signer = _signer;
    }

    function claim(address recipient, uint256 amount, uint8 v, bytes32 r, bytes32 s) external {
        bytes32 message = keccak256(abi.encodePacked(address(this), recipient, amount));

        bytes32 ethSignedMessage = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", message));

        address recovered = ecrecover(ethSignedMessage, v, r, s);

        require(recovered == signer, "Invalid signature");

        (bool success,) = payable(recipient).call{value: amount}("");

        require(success, "Transfer failed");
    }

    receive() external payable {}
}
