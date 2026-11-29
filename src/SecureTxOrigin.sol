pragma solidity ^0.8.20;

contract SecureTxOrigin {
    address public owner;
    uint256 public withdrawalFeeBps;

    constructor() {
        owner = msg.sender;
    }
    //on a changer tx par msg pour eviter l'attaque
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    function setWithdrawalFee(uint256 newFee) external onlyOwner {
        require(newFee <= 1000, "Fee too high");
        withdrawalFeeBps = newFee;
    }
}
