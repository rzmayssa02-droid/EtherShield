pragma solidity ^0.8.20;

contract VulnerableFrontRunning {
    bytes32 public immutable answerHash;
    address public winner;

    constructor(bytes32 _answerHash) payable {
        require(msg.value > 0, "No reward");
        answerHash = _answerHash;
    }

    function submitAnswer(string calldata answer) external {
        require(winner == address(0), "Reward claimed");
        require(keccak256(bytes(answer)) == answerHash, "Wrong answer");

        winner = msg.sender;

        (bool success,) = payable(msg.sender).call{value: address(this).balance}("");
        require(success, "Transfer failed");
    }
}
