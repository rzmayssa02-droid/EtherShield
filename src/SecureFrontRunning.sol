pragma solidity ^0.8.20;

contract SecureFrontRunning {
    bytes32 public immutable answerHash;
    uint256 public immutable commitDeadline;

    mapping(address => bytes32) public commitments;
    address public winner;

    constructor(bytes32 _answerHash, uint256 commitDuration) payable {
        require(msg.value > 0, "No reward");
        require(commitDuration > 0, "Invalid duration");

        answerHash = _answerHash;
        commitDeadline = block.timestamp + commitDuration;
    }

    function commitAnswer(bytes32 commitment) external {
        require(block.timestamp < commitDeadline, "Commit phase ended");
        require(commitment != bytes32(0), "Invalid commitment");
        require(commitments[msg.sender] == bytes32(0), "Already committed");

        commitments[msg.sender] = commitment;
    }

    function revealAnswer(string calldata answer, bytes32 secret) external {
        require(block.timestamp >= commitDeadline, "Reveal not started");
        require(winner == address(0), "Reward claimed");

        bytes32 commitment = keccak256(abi.encode(msg.sender, answer, secret));

        require(commitments[msg.sender] == commitment, "Invalid commitment");
        require(keccak256(bytes(answer)) == answerHash, "Wrong answer");

        winner = msg.sender;

        (bool success,) = payable(msg.sender).call{value: address(this).balance}("");
        require(success, "Transfer failed");
    }
}
