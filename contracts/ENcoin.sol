// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

contract ENcoin is ERC20, Ownable, Pausable {
    address public immutable treasury;

    constructor(
        string memory name_,
        string memory symbol_,
        address treasury_,
        uint256 initialSupply_
    ) ERC20(name_, symbol_) Ownable(treasury_) {
        require(treasury_ != address(0), "treasury=0");
        treasury = treasury_;
        _mint(treasury_, initialSupply_);
    }

    function pause() external onlyOwner { _pause(); }
    function unpause() external onlyOwner { _unpause(); }

    // Treasury -> user
    function award(address to, uint256 amount) external onlyOwner whenNotPaused {
        _transfer(treasury, to, amount);
    }

    // User -> treasury
    function spend(address from, uint256 amount) external onlyOwner whenNotPaused {
        _transfer(from, treasury, amount);
    }

    function _update(address from, address to, uint256 value)
        internal
        override
        whenNotPaused
    {
        super._update(from, to, value);
    }
}
