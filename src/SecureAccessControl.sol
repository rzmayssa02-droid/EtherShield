
 pragma solidity ^0.8.20;

 contract SecureAccessControl {
     address public owner;
     uint256 public withdrawalFeeBps;

     event OwnershipTransferred(
         address indexed previousOwner,
         address indexed newOwner
     );

     constructor() {
         owner = msg.sender;
     }
     // Restrict sensitive operations to the owner
     modifier onlyOwner() {
         require(msg.sender == owner, "Not owner");
         _;
     }

     function changeOwner(address newOwner) external onlyOwner {
         require(newOwner != address(0), "Invalid owner");

         address previousOwner = owner;
         owner = newOwner;

         emit OwnershipTransferred(previousOwner, newOwner);
     }

     function setWithdrawalFee(uint256 newFee) external onlyOwner {
         require(newFee <= 1000, "Fee too high");
         withdrawalFeeBps = newFee;
     }
 }
