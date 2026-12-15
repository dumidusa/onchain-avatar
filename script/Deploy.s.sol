// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {OnchainAvatar} from "../src/OnchainAvatar.sol";

/// Deploys the contract and mints token #1 to the deployer's wallet.
contract Deploy is Script {
    function run() external returns (OnchainAvatar avatar) {
        vm.startBroadcast();
        address me = msg.sender; // the wallet signing the transactions
        avatar = new OnchainAvatar(me);
        avatar.mint(me);
        vm.stopBroadcast();
        console.log("OnchainAvatar deployed at:", address(avatar));
        console.log("Token #1 owner:", me);
    }
}
