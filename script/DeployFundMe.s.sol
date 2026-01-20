//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import{HelperConfig} from "./HelperCongif.s.sol";

contract DeployFundMe is Script{
    function run() external returns (FundMe){

        HelperConfig helperConfig = new HelperConfig();

        address ethUsdPriceFeed = helperConfig.activeNetworkConfig();

        vm.startBroadcast();
        // The issue: need to make call to contract that will give use price
        //  - cant do that in local chain
        // WE CAN CREATE MOCK contract locally
        //  gives us fake price feed for testing
        
        FundMe fundMe = new FundMe(ethUsdPriceFeed);
        vm.stopBroadcast();
        return fundMe;

    }

}