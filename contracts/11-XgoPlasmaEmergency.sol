// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaEmergency — emergency pause / escape hatch, owner-controlled.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaEmergency
/// @notice The escape hatch for the plasma suite. The owner (or a guardian)
/// can pause the system in an emergency, and users can then trigger a
/// plain emergency withdrawal of their recorded ETH balance. Pausing is
/// time-limited: it auto-expires after the pause duration so the system
/// cannot be frozen forever by one call.
contract XgoPlasmaEmergency {
    address public owner;
    address public guardian;

    bool public paused;
    uint256 public pausedAt;
    uint256 public pauseDuration = 30 days;

    mapping(address => uint256) public emergencyBalances;
    mapping(address => bool) public emergencyWithdrawn;

    event Paused(address indexed by, string reason);
    event Unpaused(address indexed by);
    event EmergencyBalanceRecorded(address indexed user, uint256 amount);
    event EmergencyWithdrawn(address indexed user, uint256 amount);
    event GuardianSet(address indexed guardian);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier onlyOwnerOrGuardian() {
        require(msg.sender == owner || msg.sender == guardian, "not owner/guardian");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setGuardian(address newGuardian) external onlyOwner {
        guardian = newGuardian;
        emit GuardianSet(newGuardian);
    }

    function setPauseDuration(uint256 newDuration) external onlyOwner {
        pauseDuration = newDuration;
    }

    function pause(string calldata reason) external onlyOwnerOrGuardian {
        require(!paused, "already paused");
        paused = true;
        pausedAt = block.timestamp;
        emit Paused(msg.sender, reason);
    }

    function unpause() external onlyOwner {
        require(paused, "not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice True while paused and within the pause duration.
    function isPaused() public view returns (bool) {
        return paused && block.timestamp < pausedAt + pauseDuration;
    }

    /// @notice True once the pause duration has passed (paused flag may still be set).
    function pauseExpired() public view returns (bool) {
        return paused && block.timestamp >= pausedAt + pauseDuration;
    }

    function recordEmergencyBalance(address user, uint256 amount) external onlyOwner {
        require(user != address(0), "zero address");
        require(!emergencyWithdrawn[user], "already withdrawn");
        emergencyBalances[user] = amount;
        emit EmergencyBalanceRecorded(user, amount);
    }

    function emergencyWithdraw() external {
        require(isPaused(), "not paused");
        uint256 amount = emergencyBalances[msg.sender];
        require(amount > 0, "no balance");
        require(!emergencyWithdrawn[msg.sender], "already withdrawn");
        emergencyWithdrawn[msg.sender] = true;
        emergencyBalances[msg.sender] = 0;
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "transfer failed");
        emit EmergencyWithdrawn(msg.sender, amount);
    }

    receive() external payable {}
}
