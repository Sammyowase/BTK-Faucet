// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/core/MyToken.sol";

contract DeployMyToken is Script {
    function run() external {
        // start broadcasting txs to network
        vm.startBroadcast();

        // deploy the token
        MyToken token = new MyToken();

        console.log("Token deployed at:", address(token));

        vm.stopBroadcast();
    }
}

//0x9F72CAB486B52ff08d00D81E0718750B70c15B64