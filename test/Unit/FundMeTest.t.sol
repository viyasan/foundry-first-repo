// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "../../lib/forge-std/src/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";


contract FundMeTest is Test {
    FundMe fundMe;

    address USER = makeAddr("user");
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant SEND_VALUE = 0.01 ether;
    uint256 constant GAS_PRICE = 1;

    address constant ETH_USD_PRICE_FEED = 0x694AA1769357215DE4FAC081bf1f309aDC325306; // Sepolia ETH/USD price feed

    function setUp() external {
      // fundMe = new FundMe(ETH_USD_PRICE_FEED);
      DeployFundMe deployFundMe = new DeployFundMe();
      fundMe = deployFundMe.run();
      vm.deal(USER, STARTING_BALANCE);
    }

    function testMinimumDollarIsFive() public {
      assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public {
      assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsCorrect() public {
      uint256 version = fundMe.getVersion();
      assertEq(version, 4);
    }

    function testFundFailsWithoutEnoughETH() public {
      vm.expectRevert();
      fundMe.fund();
    }

    function testFundUpdatesFundedDataStructure() public {
      fundMe.fund{value: 10e18}();
      uint256 amountFunded = fundMe.getAddressToAmountFunded(address(this));
      assertEq(amountFunded, 10e18);
    }

    function testDemo() public {}
    }