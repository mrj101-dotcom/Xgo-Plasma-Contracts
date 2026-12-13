// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaMassExit — mass exit: many users exit together in one round.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

interface IPlasmaVaultMassExit {
    function releaseMassExit(uint256 roundId, address user, uint256 amount) external;
}

/// @title XgoPlasmaMassExit
/// @notice When the operator goes offline, users should not have to exit
/// one by one. A mass exit round is opened by the owner, users join it
/// with their output id and amount, the round is finalised after a
/// challenge window, and each participant can then claim their amount
/// once. Joining twice with the same output is rejected.
contract XgoPlasmaMassExit {
    address public owner;
    address public vault; // XgoPlasmaVault (optional, ETH only): when set, claim() also pays out via the vault

    uint256 public challengePeriod = 7 days;

    struct Round {
        uint256 openedAt;
        uint256 challengeDeadline;
        bool finalised;
        uint256 totalAmount;
        uint256 participantCount;
    }

    struct Participant {
        bytes32 outputId;
        uint256 amount;
        bool claimed;
    }

    mapping(uint256 => Round) public rounds;
    mapping(uint256 => mapping(address => Participant)) public participants;
    mapping(uint256 => mapping(bytes32 => bool)) public outputUsed;
    uint256 public nextRoundId;

    event RoundOpened(uint256 indexed roundId, uint256 challengeDeadline);
    event Joined(uint256 indexed roundId, address indexed user, bytes32 outputId, uint256 amount);
    event RoundFinalised(uint256 indexed roundId, uint256 totalAmount, uint256 participantCount);
    event Claimed(uint256 indexed roundId, address indexed user, uint256 amount);
    event VaultSet(address indexed vault);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setChallengePeriod(uint256 newPeriod) external onlyOwner {
        challengePeriod = newPeriod;
    }

    /// @notice Set the vault that pays mass-exit claims (ETH). The vault must
    /// have this contract set as its massExitContract, or claims only record.
    function setVault(address _vault) external onlyOwner {
        vault = _vault;
        emit VaultSet(_vault);
    }

    function openRound() external onlyOwner returns (uint256 roundId) {
        roundId = nextRoundId++;
        rounds[roundId] = Round(block.timestamp, block.timestamp + challengePeriod, false, 0, 0);
        emit RoundOpened(roundId, rounds[roundId].challengeDeadline);
    }

    function joinRound(uint256 roundId, bytes32 outputId, uint256 amount) external {
        Round storage r = rounds[roundId];
        require(r.openedAt != 0, "no round");
        require(!r.finalised, "finalised");
        require(block.timestamp <= r.challengeDeadline, "window closed");
        require(amount > 0, "zero amount");
        require(!outputUsed[roundId][outputId], "output already used");
        require(participants[roundId][msg.sender].amount == 0, "already joined");
        outputUsed[roundId][outputId] = true;
        participants[roundId][msg.sender] = Participant(outputId, amount, false);
        r.totalAmount += amount;
        r.participantCount += 1;
        emit Joined(roundId, msg.sender, outputId, amount);
    }

    function finaliseRound(uint256 roundId) external onlyOwner {
        Round storage r = rounds[roundId];
        require(r.openedAt != 0, "no round");
        require(!r.finalised, "already finalised");
        require(block.timestamp > r.challengeDeadline, "window open");
        r.finalised = true;
        emit RoundFinalised(roundId, r.totalAmount, r.participantCount);
    }

    function claim(uint256 roundId) external {
        Round storage r = rounds[roundId];
        require(r.finalised, "not finalised");
        Participant storage p = participants[roundId][msg.sender];
        require(p.amount > 0, "not a participant");
        require(!p.claimed, "already claimed");
        p.claimed = true;
        if (vault != address(0)) {
            IPlasmaVaultMassExit(vault).releaseMassExit(roundId, msg.sender, p.amount);
        }
        emit Claimed(roundId, msg.sender, p.amount);
        // NOTE: with no vault set, this contract records the claim on-chain
        // only and funds are released by the vault in a real deployment.
    }

    function getParticipant(uint256 roundId, address user) external view returns (Participant memory) {
        return participants[roundId][user];
    }
}
