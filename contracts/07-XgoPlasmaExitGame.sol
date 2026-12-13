// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaExitGame — the exit game: start an exit, challenge it, finalise it.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaExitGame
/// @notice A standard exit has a bond and a challenge window. Anyone may
/// challenge an exit with a reason; the operator rules on the challenge.
/// An unchallenged exit finalises after the window, a validly challenged
/// exit is cancelled and the bond is forfeited to the challenger.
contract XgoPlasmaExitGame {
    address public owner;
    address public operator; // authorised to rule on challenges

    uint256 public challengePeriod = 7 days;
    uint256 public exitBond = 0.01 ether;

    enum ExitStatus { None, Pending, Challenged, Finalised, Cancelled }

    struct Exit {
        address requester;
        bytes32 outputId;
        uint256 amount;
        uint256 bond;
        uint256 startedAt;
        uint256 challengeDeadline;
        ExitStatus status;
        address challenger;
        string challengeReason;
    }

    mapping(uint256 => Exit) public exits;
    uint256 public nextExitId;

    event ExitStarted(uint256 indexed exitId, address indexed requester, bytes32 outputId, uint256 amount);
    event ExitChallenged(uint256 indexed exitId, address indexed challenger, string reason);
    event ExitFinalised(uint256 indexed exitId, address indexed requester, uint256 amount);
    event ExitCancelled(uint256 indexed exitId, address indexed challenger, string reason);
    event OperatorSet(address indexed operator);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier onlyOperator() {
        require(msg.sender == operator, "not operator");
        _;
    }

    constructor() {
        owner = msg.sender;
        operator = msg.sender;
    }

    function setOperator(address newOperator) external onlyOwner {
        require(newOperator != address(0), "zero address");
        operator = newOperator;
        emit OperatorSet(newOperator);
    }

    function setParameters(uint256 newChallengePeriod, uint256 newExitBond) external onlyOwner {
        challengePeriod = newChallengePeriod;
        exitBond = newExitBond;
    }

    function startExit(bytes32 outputId, uint256 amount) external payable returns (uint256 exitId) {
        require(msg.value >= exitBond, "bond required");
        require(amount > 0, "zero amount");
        exitId = nextExitId++;
        exits[exitId] = Exit({
            requester: msg.sender,
            outputId: outputId,
            amount: amount,
            bond: msg.value,
            startedAt: block.timestamp,
            challengeDeadline: block.timestamp + challengePeriod,
            status: ExitStatus.Pending,
            challenger: address(0),
            challengeReason: ""
        });
        emit ExitStarted(exitId, msg.sender, outputId, amount);
    }

    function challengeExit(uint256 exitId, string calldata reason) external {
        Exit storage e = exits[exitId];
        require(e.status == ExitStatus.Pending, "not pending");
        require(block.timestamp <= e.challengeDeadline, "window closed");
        require(bytes(reason).length > 0, "empty reason");
        e.status = ExitStatus.Challenged;
        e.challenger = msg.sender;
        e.challengeReason = reason;
        emit ExitChallenged(exitId, msg.sender, reason);
    }

    /// @notice Operator rules on a challenge. Valid = exit was fraudulent:
    /// it is cancelled and the bond goes to the challenger. Invalid = the
    /// exit goes back to pending with its original deadline.
    function resolveChallenge(uint256 exitId, bool valid, string calldata reason) external onlyOperator {
        Exit storage e = exits[exitId];
        require(e.status == ExitStatus.Challenged, "not challenged");
        if (valid) {
            e.status = ExitStatus.Cancelled;
            uint256 bond = e.bond;
            e.bond = 0;
            (bool ok, ) = payable(e.challenger).call{value: bond}("");
            require(ok, "bond transfer failed");
            emit ExitCancelled(exitId, e.challenger, reason);
        } else {
            e.status = ExitStatus.Pending;
            e.challenger = address(0);
            e.challengeReason = "";
        }
    }

    function finaliseExit(uint256 exitId) external {
        Exit storage e = exits[exitId];
        require(e.status == ExitStatus.Pending, "not pending");
        require(block.timestamp > e.challengeDeadline, "window open");
        e.status = ExitStatus.Finalised;
        uint256 bond = e.bond;
        e.bond = 0;
        (bool ok, ) = payable(e.requester).call{value: bond}("");
        require(ok, "bond refund failed");
        emit ExitFinalised(exitId, e.requester, e.amount);
    }

    function getExit(uint256 exitId) external view returns (Exit memory) {
        return exits[exitId];
    }
}
