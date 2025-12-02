// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract TaxToken is ERC20, Ownable {
    uint256 public tax = 3; // 3%
    address public treasury;

    constructor(address treasury_, uint256 supply)
        ERC20("Tax Token", "TAX")
        Ownable(msg.sender)
    {
        require(treasury_ != address(0), "treasury=0");
        treasury = treasury_;
        _mint(msg.sender, supply * 10 ** decimals());
    }

    // В OZ v5 комиссия делается через _update
    function _update(address from, address to, uint256 value)
        internal
        override
    {
        if (from == address(0) || to == address(0) || value == 0) {
            super._update(from, to, value);
            return;
        }

        uint256 fee = (value * tax) / 100;
        uint256 sendAmount = value - fee;

        super._update(from, treasury, fee);
        super._update(from, to, sendAmount);
    }

    function setTax(uint256 newTax) external onlyOwner {
        require(newTax <= 10, "max 10%");
        tax = newTax;
    }

    function setTreasury(address newTreasury) external onlyOwner {
        require(newTreasury != address(0), "treasury=0");
        treasury = newTreasury;
    }
}