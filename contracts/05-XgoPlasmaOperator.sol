// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaOperator — operator registry for a plasma child chain.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaOperator
/// @notice Registry of the operators who run a plasma child chain:
/// register an operator with a signing key, rotate that key, and remove
/// an operator. Only the owner manages the registry, and every change
/// is emitted as an event so the child chain's operator set is public.
contract XgoPlasmaOperator {
    address public owner;

    struct Operator {
        address operatorAddress;
        bytes32 signingKey; // hash / identifier of the operator's signing key
        uint256 registeredAt;
        bool active;
    }

    mapping(address => Operator) public operators;
    address[] public operatorList;

    event OperatorRegistered(address indexed operatorAddress, bytes32 signingKey);
    event OperatorKeyRotated(address indexed operatorAddress, bytes32 oldKey, bytes32 newKey);
    event OperatorRemoved(address indexed operatorAddress);
    event OwnershipTransferred(address indexed oldOwner, address indexed newOwner);

    error NotOwner();
    error AlreadyRegistered();
    error NotRegistered();
    error NotActive();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Register a new operator with its signing key.
    function registerOperator(address operatorAddress, bytes32 signingKey) external onlyOwner {
        if (operators[operatorAddress].registeredAt != 0) revert AlreadyRegistered();
        operators[operatorAddress] = Operator({
            operatorAddress: operatorAddress,
            signingKey: signingKey,
            registeredAt: block.timestamp,
            active: true
        });
        operatorList.push(operatorAddress);
        emit OperatorRegistered(operatorAddress, signingKey);
    }

    /// @notice Rotate an operator's signing key.
    function rotateKey(address operatorAddress, bytes32 newKey) external onlyOwner {
        Operator storage op = operators[operatorAddress];
        if (op.registeredAt == 0) revert NotRegistered();
        if (!op.active) revert NotActive();
        bytes32 oldKey = op.signingKey;
        op.signingKey = newKey;
        emit OperatorKeyRotated(operatorAddress, oldKey, newKey);
    }

    /// @notice Remove (deactivate) an operator. The record stays readable.
    function removeOperator(address operatorAddress) external onlyOwner {
        Operator storage op = operators[operatorAddress];
        if (op.registeredAt == 0) revert NotRegistered();
        op.active = false;
        emit OperatorRemoved(operatorAddress);
    }

    /// @notice Re-activate a previously removed operator.
    function reactivateOperator(address operatorAddress) external onlyOwner {
        Operator storage op = operators[operatorAddress];
        if (op.registeredAt == 0) revert NotRegistered();
        op.active = true;
        emit OperatorRegistered(operatorAddress, op.signingKey);
    }

    function isActiveOperator(address operatorAddress) external view returns (bool) {
        return operators[operatorAddress].active;
    }

    function operatorCount() external view returns (uint256) {
        return operatorList.length;
    }

    function getOperator(address operatorAddress) external view returns (address, bytes32, uint256, bool) {
        Operator storage op = operators[operatorAddress];
        return (op.operatorAddress, op.signingKey, op.registeredAt, op.active);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Operator: zero owner");
        address oldOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}
