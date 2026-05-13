// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../MyToken.sol";

// OpenZeppelin ERC20 custom errors
error ERC20InsufficientBalance(address sender, uint256 balance, uint256 needed);
error ERC20InsufficientAllowance(address spender, uint256 allowance, uint256 needed);
error ERC20InvalidReceiver(address receiver);

contract MyTokenTest is Test {
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    uint256 public constant SUPPLY = 1000e18;
    GLDToken token;
    address owner;
    address alice;
    address bob;

    function setUp() public {
        owner = address(this);
        alice = address(0x1);
        bob = address(0x2);

        token = new GLDToken(SUPPLY); // 1000 tokens
    }

    // ========== Basic Deployment Tests ==========

    function test_InitialSupply() public {
        assertEq(token.balanceOf(owner), SUPPLY);
        assertEq(token.totalSupply(), SUPPLY);
    }

    function test_TokenName() public {
        assertEq(token.name(), "Gold");
    }

    function test_TokenSymbol() public {
        assertEq(token.symbol(), "GLD");
    }

    function test_TokenDecimals() public {
        assertEq(token.decimals(), 8);
    }

    // ========== Transfer Tests ==========

    function test_Transfer_Success() public {
        uint256 transferAmount = 100e18;
        
        // 验证Transfer事件被正确发出
        vm.expectEmit(true, true, false, true);
        emit Transfer(owner, alice, transferAmount);
        
        token.transfer(alice, transferAmount);

        assertEq(token.balanceOf(alice), transferAmount);
        assertEq(token.balanceOf(owner), 900e18);
    }

    function test_Transfer_InsufficientBalance() public {
        vm.expectRevert(abi.encodeWithSelector(ERC20InsufficientBalance.selector, owner, SUPPLY, 2000e18));
        token.transfer(alice, 2000e18); // More than owner has
    }

    function test_Transfer_ZeroAmount() public {
        token.transfer(alice, 0);
        assertEq(token.balanceOf(alice), 0);
    }

    function test_Transfer_ToZeroAddress() public {
        vm.expectRevert(abi.encodeWithSelector(ERC20InvalidReceiver.selector, address(0)));
        token.transfer(address(0), 100e18);
    }

    // ========== Approval & TransferFrom Tests ==========

    function test_Approve_Success() public {
        uint256 approveAmount = 500e18;
        token.approve(alice, approveAmount);

        assertEq(token.allowance(owner, alice), approveAmount);
    }

    function test_Approve_Overwrite() public {
        token.approve(alice, 100e18);
        token.approve(alice, 200e18);

        assertEq(token.allowance(owner, alice), 200e18);
    }

    function test_TransferFrom_Success() public {
        token.approve(alice, 200e18);

        vm.prank(alice);
        token.transferFrom(owner, bob, 150e18);

        assertEq(token.balanceOf(bob), 150e18);
        assertEq(token.balanceOf(owner), 850e18);
        assertEq(token.allowance(owner, alice), 50e18);
    }

    function test_TransferFrom_ExceedsAllowance() public {
        token.approve(alice, 100e18);

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(ERC20InsufficientAllowance.selector, alice, 100e18, 150e18));
        token.transferFrom(owner, bob, 150e18); // More than approved
    }

    function test_TransferFrom_InsufficientBalance() public {
        token.approve(alice, 2000e18);

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(ERC20InsufficientBalance.selector, owner, SUPPLY, 1500e18));
        token.transferFrom(owner, bob, 1500e18); // More than owner has
    }

    // ========== IncreaseAllowance & DecreaseAllowance Tests ==========

    function test_IncreaseAllowance() public {
        token.approve(alice, 100e18);
        token.increaseAllowance(alice, 50e18);

        assertEq(token.allowance(owner, alice), 150e18);
    }

    function test_DecreaseAllowance() public {
        token.approve(alice, 100e18);
        token.decreaseAllowance(alice, 30e18);

        assertEq(token.allowance(owner, alice), 70e18);
    }

    function test_DecreaseAllowance_BelowZero() public {
        token.approve(alice, 100e18);
        vm.expectRevert(bytes("ERC20: decreased allowance below zero"));
        token.decreaseAllowance(alice, 150e18); // Would go below 0
    }

    // ========== Multiple Transfers Tests ==========

    function test_MultipleTransfers() public {
        token.transfer(alice, 300e18);
        token.transfer(bob, 200e18);

        assertEq(token.balanceOf(alice), 300e18);
        assertEq(token.balanceOf(bob), 200e18);
        assertEq(token.balanceOf(owner), 500e18);
    }

    // ========== Edge Cases ==========

    function test_Transfer_EntireBalance() public {
        token.transfer(alice, 1000e18);

        assertEq(token.balanceOf(alice), 1000e18);
        assertEq(token.balanceOf(owner), 0);
    }

    function test_Allowance_NotSet() public {
        assertEq(token.allowance(owner, alice), 0);
    }
}
