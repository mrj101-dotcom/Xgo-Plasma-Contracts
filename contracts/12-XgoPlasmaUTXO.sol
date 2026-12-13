// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaUTXO — UTXO-style output tracking: create, spend, exit an output.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaUTXO
/// @notice Tracks unspent transaction outputs (UTXOs) on the plasma chain.
/// An output is created (by the operator, e.g. on deposit), spent once
/// (by its owner, creating a new output), and can be exited by its owner.
/// Spending an already-spent output is rejected — that is the double-spend
/// protection this contract provides on-chain.
contract XgoPlasmaUTXO {
    address public owner;
    address public operator;

    enum OutputStatus { None, Unspent, Spent, Exited }

    struct Output {
        address ownerAddr;
        uint256 amount;
        bytes32 token; // bytes32(0) = ETH, otherwise a token identifier
        OutputStatus status;
        uint256 createdAt;
        bytes32 spentBy;
    }

    mapping(bytes32 => Output) public outputs;
    uint256 public outputCount;

    event OutputCreated(bytes32 indexed outputId, address indexed ownerAddr, uint256 amount);
    event OutputSpent(bytes32 indexed outputId, bytes32 indexed newOutputId);
    event OutputExited(bytes32 indexed outputId, address indexed ownerAddr, uint256 amount);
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

    function createOutput(address ownerAddr, uint256 amount, bytes32 token) external onlyOperator returns (bytes32 outputId) {
        require(ownerAddr != address(0), "zero address");
        require(amount > 0, "zero amount");
        outputId = keccak256(abi.encodePacked(ownerAddr, amount, token, block.timestamp, outputCount));
        outputs[outputId] = Output(ownerAddr, amount, token, OutputStatus.Unspent, block.timestamp, bytes32(0));
        outputCount += 1;
        emit OutputCreated(outputId, ownerAddr, amount);
    }

    function spendOutput(bytes32 outputId, bytes32 newOutputId, address newOwner, uint256 newAmount) external {
        Output storage o = outputs[outputId];
        require(o.status == OutputStatus.Unspent, "not unspent");
        require(msg.sender == o.ownerAddr, "not owner");
        require(outputs[newOutputId].status == OutputStatus.None, "new output exists");
        require(newAmount <= o.amount, "amount exceeds output"); // no creating value from nothing
        o.status = OutputStatus.Spent;
        o.spentBy = newOutputId;
        outputs[newOutputId] = Output(newOwner, newAmount, o.token, OutputStatus.Unspent, block.timestamp, bytes32(0));
        outputCount += 1;
        emit OutputSpent(outputId, newOutputId);
    }

    function exitOutput(bytes32 outputId) external {
        Output storage o = outputs[outputId];
        require(o.status == OutputStatus.Unspent, "not unspent");
        require(msg.sender == o.ownerAddr, "not owner");
        o.status = OutputStatus.Exited;
        emit OutputExited(outputId, msg.sender, o.amount);
    }

    function getOutput(bytes32 outputId) external view returns (Output memory) {
        return outputs[outputId];
    }

    function isUnspent(bytes32 outputId) external view returns (bool) {
        return outputs[outputId].status == OutputStatus.Unspent;
    }
}
