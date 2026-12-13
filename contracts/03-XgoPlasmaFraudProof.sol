// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaFraudProof — fraud proof submission for plasma checkpoints.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

interface ICheckpoint {
    function rejectCheckpoint(uint256 id, string calldata reason) external;
    function getCheckpoint(uint256 id) external view returns (bytes32, uint256, uint256, uint256, uint8);
    function inChallengeWindow(uint256 id) external view returns (bool);
}

/// @title XgoPlasmaFraudProof
/// @notice Anyone may submit a fraud proof against a pending checkpoint:
/// a proof hash plus a short note describing the fault. The owner (or a
/// designated verifier) reviews the proof; if it is valid the checkpoint
/// is rejected through the checkpoint contract, and if it is not valid the
/// proof is marked invalid. A valid proof is the only way a checkpoint
/// can be rejected, so checkpoints cannot be killed without evidence.
contract XgoPlasmaFraudProof {
    address public owner;
    address public verifier; // who may rule on a proof (defaults to owner)
    ICheckpoint public checkpoint;

    struct FraudProof {
        uint256 checkpointId;
        address submitter;
        bytes32 proofHash;
        string note;
        uint256 submittedAt;
        bool resolved;
        bool valid;
    }

    FraudProof[] public proofs;

    event FraudProofSubmitted(uint256 indexed id, uint256 indexed checkpointId, address indexed submitter, bytes32 proofHash);
    event FraudProofResolved(uint256 indexed id, uint256 indexed checkpointId, bool valid, string reason);
    event VerifierSet(address indexed verifier);
    event CheckpointSet(address indexed checkpoint);

    error NotOwner();
    error NotVerifier();
    error NotInChallengeWindow();
    error AlreadyResolved();
    error NoCheckpoint();
    error CheckpointNotPending();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyVerifier() {
        if (msg.sender != verifier) revert NotVerifier();
        _;
    }

    constructor(address _checkpoint) {
        owner = msg.sender;
        verifier = msg.sender;
        if (_checkpoint == address(0)) revert NoCheckpoint();
        checkpoint = ICheckpoint(_checkpoint);
    }

    function setVerifier(address _verifier) external onlyOwner {
        verifier = _verifier;
        emit VerifierSet(_verifier);
    }

    function setCheckpoint(address _checkpoint) external onlyOwner {
        if (_checkpoint == address(0)) revert NoCheckpoint();
        checkpoint = ICheckpoint(_checkpoint);
        emit CheckpointSet(_checkpoint);
    }

    /// @notice Submit a fraud proof against a checkpoint still in its window.
    function submitFraudProof(uint256 checkpointId, bytes32 proofHash, string calldata note) external returns (uint256 id) {
        if (!checkpoint.inChallengeWindow(checkpointId)) revert NotInChallengeWindow();
        id = proofs.length;
        proofs.push(FraudProof({
            checkpointId: checkpointId,
            submitter: msg.sender,
            proofHash: proofHash,
            note: note,
            submittedAt: block.timestamp,
            resolved: false,
            valid: false
        }));
        emit FraudProofSubmitted(id, checkpointId, msg.sender, proofHash);
    }

    /// @notice Rule on a proof. Valid => the checkpoint is rejected.
    /// Invalid => the proof is recorded as invalid and nothing changes.
    function resolveFraudProof(uint256 id, bool valid, string calldata reason) external onlyVerifier {
        FraudProof storage p = proofs[id];
        if (p.resolved) revert AlreadyResolved();
        if (valid && !checkpoint.inChallengeWindow(p.checkpointId)) revert CheckpointNotPending();
        p.resolved = true;
        p.valid = valid;
        if (valid) {
            checkpoint.rejectCheckpoint(p.checkpointId, reason);
        }
        emit FraudProofResolved(id, p.checkpointId, valid, reason);
    }

    function proofCount() external view returns (uint256) {
        return proofs.length;
    }

    function getProof(uint256 id) external view returns (uint256, address, bytes32, string memory, uint256, bool, bool) {
        FraudProof storage p = proofs[id];
        return (p.checkpointId, p.submitter, p.proofHash, p.note, p.submittedAt, p.resolved, p.valid);
    }
}
