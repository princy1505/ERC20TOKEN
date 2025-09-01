// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "https://raw.githubusercontent.com/OpenZeppelin/openzeppelin-contracts/v4.9.3/contracts/token/ERC20/ERC20.sol";
import "https://raw.githubusercontent.com/OpenZeppelin/openzeppelin-contracts/v4.9.3/contracts/access/Ownable.sol";

contract RewardToken is ERC20, Ownable {
    uint256 public rewardRate = 1; // 1% reward per transfer
    uint256 public stakingRewardRate = 10; // 10% annual staking reward (example)

    struct StakeInfo {
        uint256 amount;
        uint256 startTime;
    }

    mapping(address => StakeInfo) public stakes;

    constructor(string memory name, string memory symbol) ERC20(name, symbol) {
        _mint(msg.sender, 1000 * (10 ** uint256(decimals())));
    }

    // --- Normal Mint (by Owner) ---
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    function setRewardRate(uint256 newRate) external onlyOwner {
        rewardRate = newRate;
    }

    // --- Reward on Transfer ---
    function _transfer(address sender, address recipient, uint256 amount) internal virtual override {
        super._transfer(sender, recipient, amount);

        uint256 reward = (amount * rewardRate) / 100;
        if (reward > 0) {
            _mint(sender, reward);
        }
    }

    // --- Staking Functions ---
    function stake(uint256 amount) external {
        require(amount > 0, "Cannot stake 0");
        require(balanceOf(msg.sender) >= amount, "Not enough balance");

        // Transfer tokens from user to contract
        _transfer(msg.sender, address(this), amount);

        // Record staking info
        stakes[msg.sender].amount += amount;
        stakes[msg.sender].startTime = block.timestamp; 
    }

    function unstake() external {
        StakeInfo storage stakeData = stakes[msg.sender];
        require(stakeData.amount > 0, "No staked tokens");

        uint256 stakedAmount = stakeData.amount;

        // Calculate reward (simple time-based reward)
        uint256 stakingDuration = block.timestamp - stakeData.startTime;
        uint256 reward = (stakedAmount * stakingRewardRate * stakingDuration) / (365 days * 100);

        // Reset stake
        stakeData.amount = 0;
        stakeData.startTime = 0;

        // Return staked tokens + reward
        _transfer(address(this), msg.sender, stakedAmount);
        if (reward > 0) {
            _mint(msg.sender, reward);
        }
    }
}
