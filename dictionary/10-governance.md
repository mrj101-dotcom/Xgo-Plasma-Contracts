# 10 — Governance (XgoPlasmaGovernance)

- **Contract:** `XgoPlasmaGovernance`
- **File:** `contracts/10-XgoPlasmaGovernance.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

Simple, **token-free, member-based governance** for plasma parameters. Members propose a named parameter change, other members vote for or against during the voting window, and a proposal that passes **quorum** and a **majority** can be executed. Executing records the decision on-chain; applying it to another contract is done by the owner reading it (this contract does not itself change other contracts).

## Key terms defined

- **Member** — an address allowed to propose and vote. The deployer is the first member.
- **Proposal** — a named parameter change: `title`, `parameter`, `newValue`, proposer, votes for / against.
- **Voting period** — how long voting stays open. Default: **3 days**.
- **Quorum** — the minimum total votes needed for a decision. Default: **3**.
- **Status** — `Active`, `Passed`, `Rejected`, `Executed`.

## Key functions

| Function | What it does |
|---|---|
| `propose(title, parameter, newValue)` | Member only. Creates a proposal (title must be non-empty). Returns the proposal id. |
| `vote(proposalId, support)` | Member only, once per proposal, while voting is open. Adds one vote for or against. |
| `tally(proposalId)` | Owner only, after the voting window closes. Passed if total votes ≥ quorum **and** votes for > votes against; otherwise Rejected. |
| `execute(proposalId)` | Owner only. Executes a Passed proposal: marks it Executed and emits the decision. |
| `addMember(member)` / `removeMember(member)` | Owner only. Adds or removes a voting member. |
| `setVotingPeriod(newPeriod)` / `setQuorum(newQuorum)` | Owner only. Changes the voting window and quorum. |
| `getProposal(proposalId)` / `listMembers()` (view) | Read a proposal's details, and the member list. |

## Key events

- `MemberAdded(member)` · `MemberRemoved(member)`
- `ProposalCreated(proposalId, proposer, title)`
- `Voted(proposalId, voter, support)`
- `ProposalExecuted(proposalId, parameter, newValue)`
- `ProposalRejected(proposalId)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"not a member"`, `"zero address"`, `"already member"`, `"not a member"`, `"empty title"`, `"not active"`, `"voting closed"`, `"already voted"`, `"voting open"`, `"not passed"`) rather than custom errors.

## Inputs / outputs

- **In:** a proposal (title, parameter, new value), one vote per member per proposal.
- **Out:** a recorded on-chain decision (Passed / Rejected / Executed) — the owner then applies the parameter change to the relevant contract.

## Links to other contracts

- Every other contract in the suite has owner-set parameters (challenge periods, bonds, fees, pause durations) — this is the contract that lets a *group* decide those parameters instead of one owner acting alone.
- **05 — Operator (`XgoPlasmaOperator`)** — operators are the people who run the chain; governance members are the people who *decide its rules*. They may overlap, but they are different roles.
