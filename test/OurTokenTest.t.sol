// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {OurToken} from "../src/OurToken.sol";
import {DeployOurToken} from "../script/DeployOurToken.s.sol";

contract OurTokenTest is Test {
    OurToken public ourToken;
    DeployOurToken public deployer;

    uint256 constant STARTING_BALANCE = 100 ether;

    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() external {
        deployer = new DeployOurToken();
        ourToken = deployer.run();

        vm.prank(address(msg.sender));
        ourToken.transfer(bob, STARTING_BALANCE);
    }

    // 1. Test Initial Balance
    function testBobBalance() external view {
        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE);
    }

    // 2. Test Allowance
    function testAllowance() public {
        uint256 initialAllowance = 1000 ether;
        uint256 transferAmount = 50 ether;

        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);

        vm.prank(alice);
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);

        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    // 3. Test Transfer
    function testTransfer() public {
        uint256 transferAmount = 10 ether;

        vm.prank(bob);
        ourToken.transfer(alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);

        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    // 4. Test Approve
    function testApprove() public {
        uint256 allowanceAmount = 20 ether;

        vm.prank(bob);
        ourToken.approve(alice, allowanceAmount);

        assertEq(ourToken.allowance(bob, alice), allowanceAmount);
    }

    // 5. Test Allowance Reduction
    function testAllowanceDecreasesAfterTransferFrom() public {
        uint256 initialAllowance = 20 ether;
        uint256 transferAmount = 5 ether;

        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);

        vm.prank(alice);
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(
            ourToken.allowance(bob, alice),
            initialAllowance - transferAmount
        );
    }

    // 6. Test Insufficient Balance
    function testCannotTransferMoreThanBalance() public {
        vm.prank(bob);
        vm.expectRevert();

        ourToken.transfer(alice, STARTING_BALANCE + 1 ether);
    }

    // 7. Test Transfer Without Allowance
    function testCannotTransferFromWithoutAllowance() public {
        vm.prank(alice);
        vm.expectRevert();

        ourToken.transferFrom(bob, alice, 10 ether);
    }

    // 8. Test Insufficient Allowance
    function testCannotTransferMoreThanAllowance() public {
        vm.prank(bob);
        ourToken.approve(alice, 10 ether);

        vm.prank(alice);
        vm.expectRevert();

        ourToken.transferFrom(bob, alice, 11 ether);
    }

    // 9. Test Transfer To Zero Address
    function testCannotTransferToZeroAddress() public {
        vm.prank(bob);
        vm.expectRevert();

        ourToken.transfer(address(0), 10 ether);
    }

    // 10. Test Revoke Allowance
    function testRevokeAllowance() public {
        vm.startPrank(bob);

        ourToken.approve(alice, 20 ether);
        ourToken.approve(alice, 0);

        vm.stopPrank();

        assertEq(ourToken.allowance(bob, alice), 0);
    }

    // 11. Test Total Supply
    function testTransferDoesNotChangeTotalSupply() public {
        uint256 initialSupply = ourToken.totalSupply();

        vm.prank(bob);
        ourToken.transfer(alice, 10 ether);

        assertEq(ourToken.totalSupply(), initialSupply);
    }

    // 12. Fuzz Test Transfer
    function testFuzzTransfer(uint256 amount) public {
        amount = bound(amount, 0, STARTING_BALANCE);

        vm.prank(bob);
        ourToken.transfer(alice, amount);

        assertEq(ourToken.balanceOf(alice), amount);

        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - amount);
    }
}
