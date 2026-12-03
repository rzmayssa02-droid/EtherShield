// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "forge-std/console2.sol";

import "../src/VulnerableVault.sol";
import "../src/SecureVault.sol";

contract DeployReentrancy is Script {
    function run() external {
        vm.startBroadcast();

        VulnerableVault vulnerable = new VulnerableVault();
        SecureVault secure = new SecureVault();

        vm.stopBroadcast();

        console2.log("VulnerableVault:", address(vulnerable));
        console2.log("SecureVault:", address(secure));
    }
}
