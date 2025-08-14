// SPDX-License-Identifier: LGPL-3.0-only
pragma solidity 0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title Escrow Contract - Supports both Ether and ERC20 token payments
/// @author ...
/// @notice This contract holds funds until buyer or arbiter releases them to the seller
/// @dev Compatible with any ERC20 token that follows the standard interface

contract Escrow {
    // ===== State Variables =====

    address public immutable buyer;
    address public immutable seller;
    address public immutable arbiter;
    address public immutable token; // address(0) = Ether

    uint256 public escrowBalance; // Current funds held

    // ===== Custom Errors =====
    error OnlyBuyerOrArbiter();
    error OnlyBuyer();
    error FundsAlreadyDeposited();
    error NoFundsAvailable();
    error InvalidTokenTransfer();
    error InsufficientAllowance();

    // ===== Modifiers =====
    modifier onlyBuyer() {
        if (msg.sender != buyer) revert OnlyBuyer();
        _;
    }

    // ===== Constructor =====

    /// @param _buyer Address of the buyer who deposits funds
    /// @param _seller Address of the seller who will receive funds
    /// @param _arbiter Address of the arbiter in case of dispute
    /// @param _token ERC20 token address (address(0) for Ether)

    constructor(
        address _buyer,
        address _seller,
        address _arbiter,
        address _token
    ) {
        buyer = _buyer;
        seller = _seller;
        arbiter = _arbiter;
        token = _token;
    }

    // ===== Deposit Functions =====

    /// @notice Deposit Ether into the escrow
    function depositEther() external payable onlyBuyer {
        require(token == address(0), "Escrow configured for tokens");
        if (escrowBalance > 0) revert FundsAlreadyDeposited();
        require(msg.value > 0, "Must deposit ETH");

        escrowBalance = msg.value;
    }

    /// @notice Deposit ERC20 tokens into the escrow
    /// @param _amount Amount of tokens to deposit
    
    function depositTokens(uint256 _amount) external onlyBuyer {
        require(token != address(0), "Escrow configured for ETH");
        if (escrowBalance > 0) revert FundsAlreadyDeposited();

        uint256 allowance = IERC20(token).allowance(msg.sender, address(this));
        if (allowance < _amount) revert InsufficientAllowance();

        bool success = IERC20(token).transferFrom(msg.sender, address(this), _amount);
        if (!success) revert InvalidTokenTransfer();

        escrowBalance = _amount;
    }

    // ===== Release Function =====

    /// @notice Release funds to the seller (can be called by buyer or arbiter)
    function releaseFunds() external {
        if (msg.sender != buyer && msg.sender != arbiter) revert OnlyBuyerOrArbiter();
        if (escrowBalance == 0) revert NoFundsAvailable();

        if (token == address(0)) {
            // Pay in ETH
            (bool success, ) = payable(seller).call{value: escrowBalance}("");
            require(success, "ETH transfer failed");
        } else {
            // Pay in Tokens
            bool success = IERC20(token).transfer(seller, escrowBalance);
            if (!success) revert InvalidTokenTransfer();
        }

        escrowBalance = 0;
    }
}
