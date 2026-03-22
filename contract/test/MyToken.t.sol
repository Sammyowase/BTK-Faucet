// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/core/MyToken.sol";

contract MyTokenTest is Test {
    
    MyToken token;

    address owner;
    address user;
    address reciever;


    function setUp() public {
        owner = address(this);
        user = address(1);
        reciever = address(2);


        token = new MyToken();
    }

    function testUserCanRequestToken() public {

        vm.prank(user);
        token.requestToken();

        assertEq(token.balanceOf(user), token.faucetAmount());
    }

    function tetstCannotRequestTwiceWithin24Hours() public{
        vm.startPrank(user);

        token.requestToken();

        vm.expectRevert();
        token.requestToken();

        vm.stopPrank();
    }
    

//     function testCanRequestAfter24Hours() public {
//     vm.startPrank(user);

//     token.requestToken();

//     vm.warp(block.timestamp + 1 days);

//     token.requestToken();

//     assertEq(token.balanceOf(user), token.faucetAmount() * 2);

//     vm.stopPrank();
// }

function testCanRequestAfter24Hours() public {
    vm.startPrank(user);

    token.requestToken();

    vm.warp(block.timestamp + 1 days);

    token.requestToken();

    assertEq(token.balanceOf(user), token.faucetAmount() * 2);

    vm.stopPrank();
}

function testNonOwnerCannotMint() public {
    vm.prank(user);

    vm.expectRevert();
    token.mint(user, 100);
}

function testTransfer() public {
    vm.prank(user);
    token.requestToken();

    vm.prank(user);
    token.transfer(reciever, 50);

    assertEq(token.balanceOf(reciever), 50);
}

      function testGetRemainingTime() public {
    vm.prank(user);
    token.requestToken();

    uint256 remaining = token.getRemainingTime(user);

    assertGt(remaining, 0);
    
}

function testRemainingTimeResetsAfter24Hours() public {
    vm.prank(user);
    token.requestToken();

    vm.warp(block.timestamp + 1 days);

    uint256 remaining = token.getRemainingTime(user);

    assertEq(remaining, 0);
}

function testCanRequestInitially() public {
    bool canRequest = token.canRequestToken(user);

    assertTrue(canRequest);
}

function testCannotRequestImmediatelyAfter() public {
    vm.prank(user);
    token.requestToken();

    bool canRequest = token.canRequestToken(user);

    assertFalse(canRequest);
}

function testRevertsWithCooldownError() public {
    vm.startPrank(user);

    token.requestToken();

    uint256 remaining = token.getRemainingTime(user);

    vm.expectRevert(
        abi.encodeWithSelector(
            MyToken.CooldownNotFinished.selector,
            remaining
        )
    );

    token.requestToken();

    vm.stopPrank();
}
}
