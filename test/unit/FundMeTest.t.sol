// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DevFundMe} from "../../script/DevFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user");

    struct Netword {
        address priceFeed;
    }

    function setUp() public {
        DevFundMe devFundMe = new DevFundMe();
        fundMe = devFundMe.run();
        vm.deal(USER, 10 ether);
    }

    function testOwner() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testVersion() external view {
        assertEq(fundMe.getVersion(), 4);
    }

    function testFundFailRevert() external {
        vm.expectRevert();
        fundMe.fund();
    }
    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: 1 ether}();
        _;
    }

    function testAddressToAmountFunded() external funded {
        uint256 amount = fundMe.getAddressToAmountFunded(USER);
        assertEq(1 ether, amount);
    }

    function testFunders() external funded {
        address funder = fundMe.getFunders(0);
        assertEq(USER, funder);
    }

    function testOnlyOwnerWithdraw() external funded {
        uint256 startOwnerBalance = fundMe.getOwner().balance;
        uint256 startFundMeBalance = address(fundMe).balance;

        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        uint256 endOwnerBalance = fundMe.getOwner().balance;
        uint256 endFundMeBalance = address(fundMe).balance;

        assertEq(startOwnerBalance + startFundMeBalance, endOwnerBalance);
        assertEq(0, endFundMeBalance);
    }
}
