// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMyToken {
    
    function requestToken()external;
    function mint(address to, uint256 amount) external;
    function getRemainingTime(address user) external view returns(uint256);

    function faucetAmount() external view returns (uint256);
    function MAX_SUPPLY() external view returns (uint256);
}