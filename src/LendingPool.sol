// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MockWETH.sol";
import "./MockDAI.sol";

contract LendingPool {
    // Define Collateral and Borrowable tokens
    MockWETH public collateralToken;
    MockDAI public borrowToken;

    mapping(address => uint256) public collateralBalances;
    mapping(address => uint256) public borrowBalances;

    uint256 public constant LTV = 25; // 25% Loan-to-Value

    constructor(address _collateral, address _borrow) {
        collateralToken = MockWETH(_collateral);
        borrowToken = MockDAI(_borrow);
    }

    function depositCollateral(uint256 amount) external {
        collateralToken.transferFrom(msg.sender, address(this), amount);
        collateralBalances[msg.sender] += amount;
    }

    function borrow(uint256 amount) external {
        uint maxBorrow = (collateralBalances[msg.sender] * LTV) / 100;
        require(borrowBalances[msg.sender] + amount <= maxBorrow, "Exceeds max borrow");
        borrowBalances[msg.sender] += amount;
        borrowToken.transfer(msg.sender, amount);
    }

    function repay(uint256 amount) external {
        borrowToken.transfer(msg.sender, address(this), amount);
        borrowBalances[msg.sender] -= amount;
    }

    function getHealthFactor(address user) external view returns (uint256) {
        if (borrowBalances[user] == 0) return type(uint256).max;
        return (collateralBalances[user] * LTV) / borrowBalances[user];
    }
} 