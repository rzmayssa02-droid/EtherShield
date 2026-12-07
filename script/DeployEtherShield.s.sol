pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "forge-std/console2.sol";

import "../src/VulnerableVault.sol";
import "../src/SecureVault.sol";

import "../src/VulnerableAccessControl.sol";
import "../src/SecureAccessControl.sol";

import "../src/VulnerableTxOrigin.sol";
import "../src/SecureTxOrigin.sol";

import "../src/VulnerableSignatureReplay.sol";
import "../src/SecureSignatureReplay.sol";

import "../src/VulnerableFrontRunning.sol";
import "../src/SecureFrontRunning.sol";

import "../src/VulnerableDoS.sol";
import "../src/SecureDoS.sol";

contract RejectEtherAnvil {
    receive() external payable {
        revert("ETH rejected");
    }
}

contract DeployEtherShield is Script {
    function run() external {
        require(block.chainid == 31337, "Local Anvil only");

        address signer = vm.addr(0xA11CE);
        bytes32 answerHash = keccak256(bytes("secret"));

        vm.startBroadcast();

        // Reentrancy
        console2.log("VulnerableVault:", address(new VulnerableVault()));

        console2.log("SecureVault:", address(new SecureVault()));

        // Access Control
        console2.log("VulnerableAccessControl:", address(new VulnerableAccessControl()));

        console2.log("SecureAccessControl:", address(new SecureAccessControl()));

        // tx.origin
        console2.log("VulnerableTxOrigin:", address(new VulnerableTxOrigin()));

        console2.log("SecureTxOrigin:", address(new SecureTxOrigin()));

        // Signature Replay
        console2.log("VulnerableSignatureReplay:", address(new VulnerableSignatureReplay{value: 5 ether}(signer)));

        console2.log("SecureSignatureReplay:", address(new SecureSignatureReplay{value: 5 ether}(signer)));

        // Front-running
        console2.log("VulnerableFrontRunning:", address(new VulnerableFrontRunning{value: 1 ether}(answerHash)));

        console2.log("SecureFrontRunning:", address(new SecureFrontRunning{value: 1 ether}(answerHash, 1 days)));

        // Denial of Service
        RejectEtherAnvil rejector = new RejectEtherAnvil();

        address payable[] memory recipients = new address payable[](3);

        recipients[0] = payable(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);

        recipients[1] = payable(address(rejector));

        recipients[2] = payable(0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC);

        VulnerableDoS vulnerableDoS = new VulnerableDoS(recipients);
        SecureDoS secureDoS = new SecureDoS(recipients);

        vulnerableDoS.fund{value: 3 ether}();
        secureDoS.fund{value: 3 ether}();

        console2.log("VulnerableDoS:", address(vulnerableDoS));
        console2.log("SecureDoS:", address(secureDoS));
        console2.log("RejectEtherAnvil:", address(rejector));

        vm.stopBroadcast();
    }
}
