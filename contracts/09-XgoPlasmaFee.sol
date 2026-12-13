// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaFee — fee collection and distribution to operators.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaFee
/// @notice Collects fees paid in ETH (or recorded for ERC20) and lets the
/// owner distribute them to operators by share. Operators claim their
/// share; the owner can change shares only before a distribution round
/// is opened, so a round is fixed once it starts.
contract XgoPlasmaFee {
    address public owner;

    struct OperatorShare {
        uint256 share; // basis points out of 10000
        uint256 claimed;
        bool active;
    }

    mapping(address => OperatorShare) public operators;
    address[] public operatorList;
    uint256 public totalShares;

    uint256 public currentRound;
    uint256 public roundTotal; // total of the latest round (convenience view)
    mapping(uint256 => uint256) public roundTotals; // round => balance snapshot at open
    mapping(uint256 => mapping(address => uint256)) public roundClaimed;

    event FeeReceived(address indexed payer, uint256 amount, string note);
    event OperatorAdded(address indexed operator, uint256 share);
    event OperatorRemoved(address indexed operator);
    event RoundOpened(uint256 indexed round, uint256 total);
    event FeeClaimed(uint256 indexed round, address indexed operator, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    receive() external payable {
        emit FeeReceived(msg.sender, msg.value, "eth fee");
    }

    function payFee(string calldata note) external payable {
        require(msg.value > 0, "zero fee");
        emit FeeReceived(msg.sender, msg.value, note);
    }

    function addOperator(address operator, uint256 share) external onlyOwner {
        require(operator != address(0), "zero address");
        require(share > 0 && totalShares + share <= 10000, "bad share");
        if (!operators[operator].active) {
            operatorList.push(operator);
        }
        totalShares = totalShares - operators[operator].share + share;
        operators[operator] = OperatorShare(share, operators[operator].claimed, true);
        emit OperatorAdded(operator, share);
    }

    function removeOperator(address operator) external onlyOwner {
        require(operators[operator].active, "not active");
        totalShares -= operators[operator].share;
        operators[operator].active = false;
        operators[operator].share = 0;
        emit OperatorRemoved(operator);
    }

    function openRound() external onlyOwner {
        currentRound += 1;
        roundTotal = address(this).balance;
        require(roundTotal > 0, "no fees");
        roundTotals[currentRound] = roundTotal; // snapshot: earlier rounds stay claimable
        emit RoundOpened(currentRound, roundTotal);
    }

    function claimable(uint256 round, address operator) public view returns (uint256) {
        if (!operators[operator].active) return 0;
        if (round == 0 || round > currentRound) return 0;
        return (roundTotals[round] * operators[operator].share) / 10000 - roundClaimed[round][operator];
    }

    function claimFee(uint256 round) external {
        require(round <= currentRound && round > 0, "unknown round");
        uint256 amount = claimable(round, msg.sender);
        require(amount > 0, "nothing to claim");
        roundClaimed[round][msg.sender] += amount;
        operators[msg.sender].claimed += amount;
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "transfer failed");
        emit FeeClaimed(round, msg.sender, amount);
    }

    function listOperators() external view returns (address[] memory) {
        return operatorList;
    }
}
