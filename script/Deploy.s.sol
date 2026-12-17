// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {ReceiptRegistry} from "../src/ReceiptRegistry.sol";

/// forge script script/Deploy.s.sol --rpc-url rh_testnet --account capsoryn-deployer --broadcast
contract Deploy is Script {
    function run() external returns (ReceiptRegistry reg) {
        vm.startBroadcast();
        reg = new ReceiptRegistry();
        vm.stopBroadcast();
        console.log("ReceiptRegistry deployed at", address(reg));
    }
}
