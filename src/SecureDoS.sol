pragma solidity ^0.8.20;

contract SecureDoS {
    address payable[] public recipients;
    mapping(address => uint256) public pendingWithdrawals;
    bool public distributed;

    constructor(address payable[] memory _recipients) {
        require(_recipients.length > 0, "No recipients");
        recipients = _recipients;
    }

    function fund() external payable {}

    function distribute() external {
        require(!distributed, "Already distributed");

        uint256 total = recipients.length * 1 ether;
        require(address(this).balance >= total, "Insufficient funds");

        distributed = true;

        for (uint256 i = 0; i < recipients.length; i++) {
            pendingWithdrawals[recipients[i]] += 1 ether;
        }
    }

    function withdraw() external {
        uint256 amount = pendingWithdrawals[msg.sender];
        require(amount > 0, "No funds");

        pendingWithdrawals[msg.sender] = 0;

        (bool success,) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");
    }
}
