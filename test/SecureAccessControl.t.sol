
 pragma solidity ^0.8.20;

 import "forge-std/Test.sol";
 import "../src/SecureAccessControl.sol";

 contract SecureAccessControlTest is Test {
     SecureAccessControl vault;

     address admin = address(0x1);
     address attacker = address(0x2);

     function setUp() public {
         vm.prank(admin);
         vault = new SecureAccessControl();
     }

     function test_UnauthorizedOwnershipBlocked() public {
         vm.prank(attacker);
         vm.expectRevert("Not owner");
         vault.changeOwner(attacker);

         assertEq(vault.owner(), admin);
     }

     function test_UnauthorizedFeeChangeBlocked() public {
         vm.prank(attacker);
         vm.expectRevert("Not owner");
         vault.setWithdrawalFee(1000);

         assertEq(vault.withdrawalFeeBps(), 0);
     }

     function test_AuthorizedOwnerCanUpdate() public {
         address newOwner = address(0x3);

         vm.prank(admin);
         vault.changeOwner(newOwner);

         assertEq(vault.owner(), newOwner);

         vm.prank(newOwner);
         vault.setWithdrawalFee(500);

         assertEq(vault.withdrawalFeeBps(), 500);
     }

     function test_ZeroAddressRejected() public {
         vm.prank(admin);
         vm.expectRevert("Invalid owner");
         vault.changeOwner(address(0));

         assertEq(vault.owner(), admin);
     }
 }
