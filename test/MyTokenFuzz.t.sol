// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../MyToken.sol";

contract MyTokenFuzzTest is Test {
    GLDToken token;
    address owner;

    function setUp() public {
        owner = address(this);
        token = new GLDToken(type(uint128).max); // Large supply for fuzzing
    }

    // ========== Transfer Fuzzing Tests ==========

    /// @dev Fuzz test: Transfer should decrease sender balance and increase receiver balance
    function testFuzz_Transfer(address to, uint256 amount) public {
        // Bound amount to valid range
        amount = bound(amount, 0, token.balanceOf(owner));
        
        // Avoid transfer to zero address or to self
        vm.assume(to != address(0) && to != owner);

        uint256 balanceBefore = token.balanceOf(to);
        token.transfer(to, amount);

        assertEq(token.balanceOf(to), balanceBefore + amount);
        assertEq(token.balanceOf(owner), type(uint128).max - amount);
    }

    /// @dev Fuzz test: Total supply remains constant after transfers
    function testFuzz_TotalSupplyConstant(address[] calldata recipients, uint256[] calldata amounts) public {
        vm.assume(recipients.length == amounts.length);
        vm.assume(recipients.length > 0 && recipients.length <= 10);

        uint256 totalSupplyBefore = token.totalSupply();
        uint256 totalTransferred = 0;

        for (uint256 i = 0; i < recipients.length; i++) {
            address to = recipients[i];
            uint256 amount = bound(amounts[i], 0, type(uint128).max - totalTransferred);
            
            if (to != address(0) && to != owner) {
                token.transfer(to, amount);
                totalTransferred += amount;
            }
        }

        assertEq(token.totalSupply(), totalSupplyBefore);
    }

    /// @dev Fuzz test: Approval should set allowance correctly
    function testFuzz_Approve(address spender, uint256 amount) public {
        vm.assume(spender != owner && spender != address(0));

        token.approve(spender, amount);
        assertEq(token.allowance(owner, spender), amount);
    }

    /// @dev Fuzz test: TransferFrom should respect allowance
    function testFuzz_TransferFromRespectAllowance(
        address spender,
        address recipient,
        uint256 allowAmount,
        uint256 transferAmount
    ) public {
        vm.assume(spender != owner && spender != address(0));
        vm.assume(recipient != owner && recipient != address(0));
        vm.assume(spender != recipient);

        allowAmount = bound(allowAmount, 0, type(uint128).max);
        transferAmount = bound(transferAmount, 0, allowAmount);

        token.approve(spender, allowAmount);

        vm.prank(spender);
        token.transferFrom(owner, recipient, transferAmount);

        assertEq(token.allowance(owner, spender), allowAmount - transferAmount);
        assertEq(token.balanceOf(recipient), transferAmount);
    }

    /// @dev Fuzz test: TransferFrom should fail if amount exceeds allowance
    function testFuzz_TransferFromFailsExceedsAllowance(
        address spender,
        address recipient,
        uint256 allowAmount,
        uint256 transferAmount
    ) public {
        vm.assume(spender != owner && spender != address(0));
        vm.assume(recipient != owner && recipient != address(0));
        
        allowAmount = bound(allowAmount, 0, type(uint128).max / 2);
        transferAmount = bound(transferAmount, allowAmount + 1, type(uint128).max);

        token.approve(spender, allowAmount);

        vm.prank(spender);
        vm.expectRevert();
        token.transferFrom(owner, recipient, transferAmount);
    }

    /// @dev Fuzz test: IncreaseAllowance should increase allowance
    function testFuzz_IncreaseAllowance(address spender, uint256 initial, uint256 increase) public {
        vm.assume(spender != owner && spender != address(0));
        
        initial = bound(initial, 0, type(uint128).max / 2);
        increase = bound(increase, 0, type(uint128).max / 2);

        token.approve(spender, initial);
        token.increaseAllowance(spender, increase);

        assertEq(token.allowance(owner, spender), initial + increase);
    }

    /// @dev Fuzz test: DecreaseAllowance should decrease allowance (if sufficient)
    function testFuzz_DecreaseAllowance(address spender, uint256 initial, uint256 decrease) public {
        vm.assume(spender != owner && spender != address(0));
        
        initial = bound(initial, 0, type(uint128).max);
        decrease = bound(decrease, 0, initial);

        token.approve(spender, initial);
        token.decreaseAllowance(spender, decrease);

        assertEq(token.allowance(owner, spender), initial - decrease);
    }

    /// @dev Fuzz test: Balance consistency across multiple operations
    function testFuzz_BalanceConsistency(
        address[] calldata addresses,
        uint256[] calldata amounts
    ) public {
        vm.assume(addresses.length == amounts.length);
        vm.assume(addresses.length > 0 && addresses.length <= 5);

        uint256 sumOfBalances = token.balanceOf(owner);

        for (uint256 i = 0; i < addresses.length; i++) {
            address addr = addresses[i];
            if (addr != address(0) && addr != owner) {
                uint256 amount = bound(amounts[i], 0, sumOfBalances);
                token.transfer(addr, amount);
                sumOfBalances -= amount;
            }
        }

        uint256 totalBalances = token.balanceOf(owner);
        for (uint256 i = 0; i < addresses.length; i++) {
            if (addresses[i] != address(0) && addresses[i] != owner) {
                totalBalances += token.balanceOf(addresses[i]);
            }
        }

        assertEq(totalBalances, token.totalSupply());
    }

    /// @dev Fuzz test: Overflow protection on approve
    function testFuzz_ApproveNoOverflow(address spender, uint256 amount1, uint256 amount2) public {
        vm.assume(spender != owner && spender != address(0));

        token.approve(spender, amount1);
        token.approve(spender, amount2);

        assertEq(token.allowance(owner, spender), amount2);
    }
}
