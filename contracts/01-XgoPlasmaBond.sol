// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaBond — bond / staking for plasma operators and challengers.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaBond
/// @notice Operators and challengers stake a bond. A bond can be slashed
/// (by an authorised slasher, e.g. the challenge contract) for bad behaviour,
/// and withdrawn after a lock period once it is no longer needed.
contract XgoPlasmaBond {
    address public owner;
    address public slasher; // authorised contract that may slash bonds

    uint256 public lockPeriod = 7 days;
    uint256 public minimumBond = 0.01 ether;

    struct Bond {
        uint256 amount;
        uint256 lockedUntil;
        bool active;
    }

    mapping(address => Bond) public bonds;
    mapping(address => bool) public isOperator;

    event BondDeposited(address indexed staker, uint256 amount, uint256 lockedUntil);
    event BondSlashed(address indexed staker, uint256 amount, address indexed recipient);
    event BondWithdrawn(address indexed staker, uint256 amount);
    event SlasherSet(address indexed slasher);
    event OperatorSet(address indexed operator, bool isOperator);

    error NotOwner();
    error NotSlasher();
    error BondTooSmall();
    error NoActiveBond();
    error StillLocked();
    error AlreadyOperator();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlySlasher() {
        if (msg.sender != slasher) revert NotSlasher();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Set the authorised slasher contract.
    function setSlasher(address _slasher) external onlyOwner {
        slasher = _slasher;
        emit SlasherSet(_slasher);
    }

    /// @notice Mark an address as an operator (for display / gating only).
    function setOperator(address _operator, bool _isOperator) external onlyOwner {
        isOperator[_operator] = _isOperator;
        emit OperatorSet(_operator, _isOperator);
    }

    /// @notice Deposit (or top up) a bond. Locks the bond for `lockPeriod`.
    function depositBond() external payable {
        if (msg.value < minimumBond) revert BondTooSmall();
        Bond storage b = bonds[msg.sender];
        b.amount += msg.value;
        b.lockedUntil = block.timestamp + lockPeriod;
        b.active = true;
        emit BondDeposited(msg.sender, msg.value, b.lockedUntil);
    }

    /// @notice Slash a staker's bond, sending it to `recipient`.
    /// Only the authorised slasher contract may call this.
    function slash(address staker, address recipient) external onlySlasher {
        Bond storage b = bonds[staker];
        if (!b.active || b.amount == 0) revert NoActiveBond();
        uint256 amount = b.amount;
        b.amount = 0;
        b.active = false;
        (bool ok, ) = recipient.call{value: amount}("");
        require(ok, "Bond: transfer failed");
        emit BondSlashed(staker, amount, recipient);
    }

    /// @notice Withdraw a bond after its lock period has passed.
    function withdrawBond() external {
        Bond storage b = bonds[msg.sender];
        if (!b.active || b.amount == 0) revert NoActiveBond();
        if (block.timestamp < b.lockedUntil) revert StillLocked();
        uint256 amount = b.amount;
        b.amount = 0;
        b.active = false;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Bond: transfer failed");
        emit BondWithdrawn(msg.sender, amount);
    }

    /// @notice Change the lock period / minimum bond (owner only).
    function setParameters(uint256 _lockPeriod, uint256 _minimumBond) external onlyOwner {
        lockPeriod = _lockPeriod;
        minimumBond = _minimumBond;
    }

    /// @notice Read a staker's bond.
    function bondOf(address staker) external view returns (uint256 amount, uint256 lockedUntil, bool active) {
        Bond storage b = bonds[staker];
        return (b.amount, b.lockedUntil, b.active);
    }
}
