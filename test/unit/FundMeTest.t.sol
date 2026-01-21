//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

// USE "forge coverage" to see percentage of code tested

//USE forge chisel to test code line my line :)

//USE forge test --mt to do mini test of 1 unit

// USE forge snapshot to test gas efficiency. creates new file "gas-snapshot"

//ANVIL defaults gas price to 0 when testing, use txGasPrice to set gas price for tx

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test{

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;

    FundMe fundMe;

    function setUp() external{
        //fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    function testMinimumDollarIsFive() public{
        console.log(fundMe.MINIMUM_USD());
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMessageSender() public{
        console.log(fundMe.getOwner());
        console.log(msg.sender);

        assertEq(fundMe.getOwner(), address(msg.sender));
    }

    function testPriceFeedVersionIsAccurate()public{
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
        /** */
         * if we want to test this and just put:
         * forge test --mt testPriceFeedVersionIsAccurate
         * it will fail (use mt for single test)
         * why? because anvil spins up a local blockchain so it cant
         *  connect to chainlink datafeed. So what to do? DO THIS:
         *  >> forge test --mt testPriceFeedVersionIsAccurate --fork-url $SEPOLIA_RPC_URL
         * spins anvil, but simulates our transactions like they are on sepolia chain
         * THIS WILL STILL COST GAS 
         */

    }

    function testFundFailsWithoutEnoughEth() public{
        //vv next part should revert
        vm.expectRevert();
        //vv this will cause a revert
        fundMe.fund();
    }

    function testFUndUpdatesFundedDataStructure() public{

        vm.prank(USER); // next TX will be send by user


        fundMe.fund{value: SEND_VALUE}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);

    }

    function testAddsFunderToArrayOfFunders() public{
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);
    }

    // USE MODIFIERS to avoid repeating code
    modifier funded(){
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }
                                              //vv modifier
    function testOnlyOwnerCanWithdraw()public funded{
        
        vm.expectRevert();
        vm.prank(USER);
        fundMe.withdraw();

    }

    function testWithDrawWithSingleFunder() public funded{

        //1. ARANGE
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;
    

        //2. ACT
        uint256 gasStart = gasleft(); //how much gas left in tx call? 
        vm.txGasPrice(GAS_PRICE); //set fake gas price
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        uint256 gasEnd = gasleft();

        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        console.log(gasUsed);

        //3. ASSERT
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(startingFundMeBalance + startingOwnerBalance, endingOwnerBalance);

    }

    function testWIthdrawFromMultipleFunders() public funded{
        uint160 numberOfFUnders = 10;
        uint160 startingFunderIndex = 1;

        for(uint160 i = startingFunderIndex; i < numberOfFUnders; i++){

            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
            

        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        assert(address(fundMe).balance == 0);
        assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);

    }

    function testWIthdrawFromMultipleFundersCheaper() public funded{
        uint160 numberOfFUnders = 10;
        uint160 startingFunderIndex = 1;

        for(uint160 i = startingFunderIndex; i < numberOfFUnders; i++){

            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
            

        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        vm.startPrank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        vm.stopPrank();

        assert(address(fundMe).balance == 0);
        assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);

    }




        


}