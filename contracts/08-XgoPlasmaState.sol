// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaState — state commitments: block roots and finality.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaState
/// @notice Records state roots committed by the operator, one per block
/// number. A root becomes final after the finality delay, unless it is
/// disputed first. Front-ends and exit contracts read finality from here.
contract XgoPlasmaState {
    address public owner;
    address public operator;

    uint256 public finalityDelay = 7 days;

    struct StateRoot {
        bytes32 root;
        uint256 committedAt;
        bool finalised;
        bool disputed;
    }

    mapping(uint256 => StateRoot) public stateRoots;
    uint256 public latestBlockNumber;

    event StateCommitted(uint256 indexed blockNumber, bytes32 root);
    event StateFinalised(uint256 indexed blockNumber, bytes32 root);
    event StateDisputed(uint256 indexed blockNumber, address indexed disputer, string reason);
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

    function setFinalityDelay(uint256 newDelay) external onlyOwner {
        finalityDelay = newDelay;
    }

    function commitState(uint256 blockNumber, bytes32 root) external onlyOperator {
        require(root != bytes32(0), "empty root");
        require(stateRoots[blockNumber].committedAt == 0, "already committed");
        stateRoots[blockNumber] = StateRoot(root, block.timestamp, false, false);
        if (blockNumber > latestBlockNumber) {
            latestBlockNumber = blockNumber;
        }
        emit StateCommitted(blockNumber, root);
    }

    function disputeState(uint256 blockNumber, string calldata reason) external {
        StateRoot storage s = stateRoots[blockNumber];
        require(s.committedAt != 0, "not committed");
        require(!s.finalised, "already final");
        require(bytes(reason).length > 0, "empty reason");
        s.disputed = true;
        emit StateDisputed(blockNumber, msg.sender, reason);
    }

    function finaliseState(uint256 blockNumber) external {
        StateRoot storage s = stateRoots[blockNumber];
        require(s.committedAt != 0, "not committed");
        require(!s.finalised, "already final");
        require(!s.disputed, "disputed");
        require(block.timestamp >= s.committedAt + finalityDelay, "delay not passed");
        s.finalised = true;
        emit StateFinalised(blockNumber, s.root);
    }

    function isFinal(uint256 blockNumber) external view returns (bool) {
        return stateRoots[blockNumber].finalised;
    }

    function getState(uint256 blockNumber) external view returns (StateRoot memory) {
        return stateRoots[blockNumber];
    }
}
