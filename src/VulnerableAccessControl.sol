
 pragma solidity ^0.8.20;

 contract VulnerableAccessControl {
     address public owner;
     uint256 public withdrawalFeeBps;

     constructor() {
         owner = msg.sender;
     }

     function changeOwner(address newOwner) external {
         owner = newOwner;
     }

     function setWithdrawalFee(uint256 newFee) external {
         require(msg.sender == owner, "Not owner");
         require(newFee <= 1000, "Fee too high");
         withdrawalFeeBps = newFee;
     }
 }
