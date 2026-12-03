pragma solidity ^0.8.20;

contract VulnerableDoS {
    address payable[] public recipients;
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
            (bool success,) = recipients[i].call{value: 1 ether}("");
            require(success, "Payment failed");
        }
    }
}
