pragma solidity ^0.8.20;

contract VulnerableTxOrigin {
    address public owner;
    uint256 public withdrawalFeeBps;

    constructor() {
        owner = msg.sender;
    }

    function setWithdrawalFee(uint256 newFee) external {
        require(tx.origin == owner, "Not owner");
        require(newFee <= 1000, "Fee too high");

        withdrawalFeeBps = newFee;
    }
}
