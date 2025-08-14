// SPDX-License-Identifier: LGPL-3.0-only
pragma solidity 0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title TestToken - Simple ERC20 Token for development and testing
/// @author ...
/// @notice This token is intended for testing escrow payments and other smart contract interactions

contract TestToken is ERC20 {
    /// @notice Owner of the token contract (can mint new tokens)
    address public immutable owner;

    /// @dev Sets the token name and symbol, and assigns the deployer as the owner
    /// @param name_ Token name
    /// @param symbol_ Token symbol
    constructor(string memory name_, string memory symbol_) ERC20(name_, symbol_) {
        owner = msg.sender;
    }

    /// @dev Restricts function access to the contract owner
    modifier onlyOwner() {
        require(msg.sender == owner, "You are not the owner");
        _;
    }

    /// @notice Mints new tokens to a specific address (only callable by owner)
    /// @param to Address to receive the minted tokens
    /// @param amount Number of tokens to mint (in smallest unit, e.g. wei for tokens)
    function mintTokens(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
}
