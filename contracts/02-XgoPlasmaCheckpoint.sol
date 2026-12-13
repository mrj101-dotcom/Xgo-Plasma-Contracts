// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaCheckpoint — checkpoint submission for a plasma child chain.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

interface IPlasmaState {
    function getState(uint256 blockNumber) external view returns (bytes32 root, uint256 committedAt, bool finalised, bool disputed);
    function isFinal(uint256 blockNumber) external view returns (bool);
}

/// @title XgoPlasmaCheckpoint
/// @notice The operator submits a state root (checkpoint) for a child-chain
/// block range. Each checkpoint has a challenge window; if nobody challenges
/// it in time it finalises, and if it is challenged and found invalid it is
/// rejected. Finalised checkpoints are the agreed state of the child chain.
contract XgoPlasmaCheckpoint {
    address public owner;
    address public operator;
    address public fraudProof; // authorised contract that may reject a checkpoint
    address public stateContract; // XgoPlasmaState (optional): checkpoints can be built from finalised state roots

    uint256 public challengeWindow = 7 days;

    enum Status { Pending, Finalised, Rejected }

    struct Checkpoint {
        bytes32 stateRoot;
        uint256 startBlock;
        uint256 endBlock;
        uint256 submittedAt;
        Status status;
    }

    Checkpoint[] public checkpoints;
    uint256 public latestFinalised;

    event CheckpointSubmitted(uint256 indexed id, bytes32 stateRoot, uint256 startBlock, uint256 endBlock);
    event CheckpointFinalised(uint256 indexed id, bytes32 stateRoot);
    event CheckpointRejected(uint256 indexed id, bytes32 stateRoot, string reason);
    event OperatorSet(address indexed operator);
    event FraudProofSet(address indexed fraudProof);
    event StateContractSet(address indexed stateContract);

    error NotOwner();
    error NotOperator();
    error NotFraudProof();
    error InvalidRange();
    error NotPending();
    error ChallengeWindowOpen();
    error ChallengeWindowClosed();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyOperator() {
        if (msg.sender != operator) revert NotOperator();
        _;
    }

    modifier onlyFraudProof() {
        if (msg.sender != fraudProof) revert NotFraudProof();
        _;
    }

    constructor(address _operator) {
        owner = msg.sender;
        operator = _operator;
    }

    function setOperator(address _operator) external onlyOwner {
        operator = _operator;
        emit OperatorSet(_operator);
    }

    function setFraudProof(address _fraudProof) external onlyOwner {
        fraudProof = _fraudProof;
        emit FraudProofSet(_fraudProof);
    }

    function setStateContract(address _stateContract) external onlyOwner {
        stateContract = _stateContract;
        emit StateContractSet(_stateContract);
    }

    function setChallengeWindow(uint256 _challengeWindow) external onlyOwner {
        challengeWindow = _challengeWindow;
    }

    /// @notice Operator submits a checkpoint for blocks [startBlock, endBlock].
    function submitCheckpoint(bytes32 stateRoot, uint256 startBlock, uint256 endBlock) external onlyOperator returns (uint256 id) {
        if (endBlock < startBlock) revert InvalidRange();
        if (checkpoints.length > 0) {
            Checkpoint storage last = checkpoints[checkpoints.length - 1];
            require(startBlock > last.endBlock, "Checkpoint: must follow previous");
        }
        id = checkpoints.length;
        checkpoints.push(Checkpoint({
            stateRoot: stateRoot,
            startBlock: startBlock,
            endBlock: endBlock,
            submittedAt: block.timestamp,
            status: Status.Pending
        }));
        emit CheckpointSubmitted(id, stateRoot, startBlock, endBlock);
    }

    /// @notice Submit a checkpoint whose root is the finalised state root
    /// of `endBlock` in XgoPlasmaState. Ties checkpoints to finalised state
    /// instead of trusting an operator-supplied root alone.
    function submitCheckpointFromState(uint256 startBlock, uint256 endBlock) external onlyOperator returns (uint256 id) {
        require(stateContract != address(0), "no state contract");
        require(IPlasmaState(stateContract).isFinal(endBlock), "end block not final");
        (bytes32 stateRoot, , , ) = IPlasmaState(stateContract).getState(endBlock);
        return this.submitCheckpoint(stateRoot, startBlock, endBlock);
    }

    /// @notice Finalise a checkpoint once its challenge window has passed.
    function finaliseCheckpoint(uint256 id) external {
        Checkpoint storage c = checkpoints[id];
        if (c.status != Status.Pending) revert NotPending();
        if (block.timestamp < c.submittedAt + challengeWindow) revert ChallengeWindowOpen();
        c.status = Status.Finalised;
        latestFinalised = id;
        emit CheckpointFinalised(id, c.stateRoot);
    }

    /// @notice Reject a checkpoint (called by the fraud-proof contract only).
    function rejectCheckpoint(uint256 id, string calldata reason) external onlyFraudProof {
        Checkpoint storage c = checkpoints[id];
        if (c.status != Status.Pending) revert NotPending();
        c.status = Status.Rejected;
        emit CheckpointRejected(id, c.stateRoot, reason);
    }

    /// @notice Is a checkpoint still inside its challenge window?
    function inChallengeWindow(uint256 id) external view returns (bool) {
        Checkpoint storage c = checkpoints[id];
        return c.status == Status.Pending && block.timestamp < c.submittedAt + challengeWindow;
    }

    function checkpointCount() external view returns (uint256) {
        return checkpoints.length;
    }

    function getCheckpoint(uint256 id) external view returns (bytes32, uint256, uint256, uint256, Status) {
        Checkpoint storage c = checkpoints[id];
        return (c.stateRoot, c.startBlock, c.endBlock, c.submittedAt, c.status);
    }
}
