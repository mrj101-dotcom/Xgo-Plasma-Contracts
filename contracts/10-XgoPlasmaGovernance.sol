// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaGovernance — simple governance: propose, vote, execute parameter changes.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaGovernance
/// @notice Token-free, member-based governance for plasma parameters.
/// Members propose a named parameter change, other members vote for or
/// against during the voting window, and a proposal that passes quorum
/// and a majority can be executed (it records the decision on-chain;
/// applying it to another contract is done by the owner reading it).
contract XgoPlasmaGovernance {
    address public owner;
    uint256 public votingPeriod = 3 days;
    uint256 public quorum = 3; // minimum total votes for a decision

    mapping(address => bool) public isMember;
    address[] public members;

    enum ProposalStatus { Active, Passed, Rejected, Executed }

    struct Proposal {
        string title;
        string parameter;
        string newValue;
        address proposer;
        uint256 createdAt;
        uint256 votesFor;
        uint256 votesAgainst;
        ProposalStatus status;
    }

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    uint256 public nextProposalId;

    event MemberAdded(address indexed member);
    event MemberRemoved(address indexed member);
    event ProposalCreated(uint256 indexed proposalId, address indexed proposer, string title);
    event Voted(uint256 indexed proposalId, address indexed voter, bool support);
    event ProposalExecuted(uint256 indexed proposalId, string parameter, string newValue);
    event ProposalRejected(uint256 indexed proposalId);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier onlyMember() {
        require(isMember[msg.sender], "not a member");
        _;
    }

    constructor() {
        owner = msg.sender;
        isMember[msg.sender] = true;
        members.push(msg.sender);
    }

    function addMember(address member) external onlyOwner {
        require(member != address(0), "zero address");
        require(!isMember[member], "already member");
        isMember[member] = true;
        members.push(member);
        emit MemberAdded(member);
    }

    function removeMember(address member) external onlyOwner {
        require(isMember[member], "not a member");
        isMember[member] = false;
        emit MemberRemoved(member);
    }

    function setVotingPeriod(uint256 newPeriod) external onlyOwner {
        votingPeriod = newPeriod;
    }

    function setQuorum(uint256 newQuorum) external onlyOwner {
        quorum = newQuorum;
    }

    function propose(string calldata title, string calldata parameter, string calldata newValue) external onlyMember returns (uint256 proposalId) {
        require(bytes(title).length > 0, "empty title");
        proposalId = nextProposalId++;
        proposals[proposalId] = Proposal(title, parameter, newValue, msg.sender, block.timestamp, 0, 0, ProposalStatus.Active);
        emit ProposalCreated(proposalId, msg.sender, title);
    }

    function vote(uint256 proposalId, bool support) external onlyMember {
        Proposal storage p = proposals[proposalId];
        require(p.status == ProposalStatus.Active, "not active");
        require(block.timestamp <= p.createdAt + votingPeriod, "voting closed");
        require(!hasVoted[proposalId][msg.sender], "already voted");
        hasVoted[proposalId][msg.sender] = true;
        if (support) p.votesFor += 1; else p.votesAgainst += 1;
        emit Voted(proposalId, msg.sender, support);
    }

    function tally(uint256 proposalId) external onlyOwner {
        Proposal storage p = proposals[proposalId];
        require(p.status == ProposalStatus.Active, "not active");
        require(block.timestamp > p.createdAt + votingPeriod, "voting open");
        uint256 total = p.votesFor + p.votesAgainst;
        if (total >= quorum && p.votesFor > p.votesAgainst) {
            p.status = ProposalStatus.Passed;
        } else {
            p.status = ProposalStatus.Rejected;
            emit ProposalRejected(proposalId);
        }
    }

    function execute(uint256 proposalId) external onlyOwner {
        Proposal storage p = proposals[proposalId];
        require(p.status == ProposalStatus.Passed, "not passed");
        p.status = ProposalStatus.Executed;
        emit ProposalExecuted(proposalId, p.parameter, p.newValue);
    }

    function getProposal(uint256 proposalId) external view returns (Proposal memory) {
        return proposals[proposalId];
    }

    function listMembers() external view returns (address[] memory) {
        return members;
    }
}
