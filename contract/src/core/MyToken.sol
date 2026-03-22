// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IMyToken} from "../interfaces/IMyToken.sol";


contract MyToken is ERC20, Ownable, IMyToken {

    uint256 public constant override MAX_SUPPLY = 10_000_000 * 10**18;
    uint256 public override faucetAmount = 100 * 10**18;

    mapping(address => uint256) public lastRequestTime;

    error CooldownNotFinished (uint256 timeRemaining);
    error MaxSupplyReached();

    event TokensRequested(address indexed user, uint256 amount);
    event TokensMinted(address indexed to, uint256 amount);


    constructor() ERC20("BishopToken", "BTK") Ownable(msg.sender){}

    function requestToken() external override {
                uint256 remaining = getRemainingTime(msg.sender);

                if (remaining > 0) {
                    revert CooldownNotFinished(remaining);
                }

                if (totalSupply() + faucetAmount > MAX_SUPPLY){
                    revert MaxSupplyReached();
                }

                lastRequestTime[msg.sender] = block.timestamp;

                _mint(msg.sender, faucetAmount);

                emit TokensRequested(msg.sender, faucetAmount );
            
    }

    function mint(address to, uint256 amount) external override onlyOwner{
        if(totalSupply() + amount > MAX_SUPPLY) revert MaxSupplyReached();

        _mint(to, amount);

        emit TokensMinted(to, amount);
    }

    function getRemainingTime (address user) public view override returns(uint256){

        uint256 last = lastRequestTime[user];
                if (last == 0) {
                    return 0;  
                }

            uint256 nextTime = lastRequestTime[user] + 1 days;

            if(block.timestamp >= nextTime) return 0;

            return nextTime - block.timestamp;
    }

    function setFaucetAmount(uint256 _amount) external onlyOwner {
        faucetAmount = _amount;
    }

    function canRequestToken(address user) public view returns (bool) {
    return getRemainingTime(user) == 0;
    }

    function getNextRequestTime(address user) external view returns (uint256) {
    return lastRequestTime[user] + 1 days;
}

function getUserLastRequest(address user) external view returns (uint256) {
    return lastRequestTime[user];
}
function getFaucetAmount() external view returns (uint256) {
    return faucetAmount;
}
}
