© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo Plasma Contracts — Separate Set — Index

Created 14 Dec 2026, separate from the first plasma set (21–25 in `~/workspace/smart-contracts-for-sale/contracts/`). Original Xgo code, Solidity ^0.8.20, unaudited / educational only, no deployment. Full suite completed 14 Dec 2026: 15 contracts, 1,678 lines total. Completion pass (14 Dec 2026) wired the cross-contract flows — see COMPILE-REPORT.md. Whole 20-contract plasma set (15 here + 21–25): 2,326 lines, 20/20 compile clean with solc 0.8.26, 0 warnings.

## Contracts

1. **01-XgoPlasmaBond.sol** — `XgoPlasmaBond`
   - Bond / staking for operators and challengers.
   - `depositBond()` (min 0.01 ETH, 7-day lock), `slash()` (authorised slasher only, bond goes to a recipient), `withdrawBond()` (after lock), `setSlasher()`, `setOperator()`, `setParameters()`, `bondOf()`.

2. **02-XgoPlasmaCheckpoint.sol** — `XgoPlasmaCheckpoint`
   - Checkpoint submission: operator submits a state root for a block range.
   - `submitCheckpoint(stateRoot, startBlock, endBlock)`, `submitCheckpointFromState(startBlock, endBlock)` (root taken from a finalised block in XgoPlasmaState, `setStateContract()`), `finaliseCheckpoint(id)` (after 7-day challenge window), `rejectCheckpoint(id, reason)` (fraud-proof contract only), `inChallengeWindow(id)`, `getCheckpoint(id)`.

3. **03-XgoPlasmaFraudProof.sol** — `XgoPlasmaFraudProof`
   - Fraud proof submission against a pending checkpoint.
   - `submitFraudProof(checkpointId, proofHash, note)`, `resolveFraudProof(id, valid, reason)` — valid proofs reject the checkpoint via the checkpoint contract; invalid proofs are recorded and change nothing. Resolving a valid proof after the challenge window reverts with `CheckpointNotPending`.

4. **04-XgoPlasmaTokenBridge.sol** — `XgoPlasmaTokenBridge`
   - Bridge tokens between root and child chain.
   - `lockEth()`, `lockToken(token, amount)` (needs ERC20 approval), `releaseTokens(depositId, recipient)` (operator only, once per deposit), `releaseForFinalisedExit(depositId, exitId, recipient)` (only when XgoPlasmaExitGame shows the exit Finalised, `setExitGame()`), `getDeposit(id)`.

5. **05-XgoPlasmaOperator.sol** — `XgoPlasmaOperator`
   - Operator registry.
   - `registerOperator(address, signingKey)`, `rotateKey(address, newKey)`, `removeOperator(address)`, `reactivateOperator(address)`, `isActiveOperator(address)`, `transferOwnership(address)`.

6. **06-XgoPlasmaRegistry.sol** — `XgoPlasmaRegistry`
   - Registry of the whole suite: name → version, address, active flag.
   - `registerContract(name, version, address)`, `registerSuite(names, versions, addresses)` (whole suite in one call), `updateContract(name, version, address)`, `deactivateContract(name)`, `getContract(name)`, `lookup(name)`, `listNames()`, `transferOwnership(address)`.

7. **07-XgoPlasmaExitGame.sol** — `XgoPlasmaExitGame`
   - The exit game: start, challenge, finalise.
   - `startExit(outputId, amount)` (payable, 0.01 ETH bond, 7-day window), `challengeExit(exitId, reason)`, `resolveChallenge(exitId, valid, reason)` (operator; valid = cancelled, bond to challenger), `finaliseExit(exitId)` (after window, bond refunded), `getExit(exitId)`.

8. **08-XgoPlasmaState.sol** — `XgoPlasmaState`
   - State commitments: block roots and finality.
   - `commitState(blockNumber, root)` (operator), `disputeState(blockNumber, reason)`, `finaliseState(blockNumber)` (after 7-day delay, if undisputed), `isFinal(blockNumber)`, `getState(blockNumber)`.

9. **09-XgoPlasmaFee.sol** — `XgoPlasmaFee`
   - Fee collection and distribution to operators.
   - `payFee(note)` / `receive()` (ETH), `addOperator(operator, share)` (basis points, max 10000 total), `removeOperator(operator)`, `openRound()` (snapshots the round total — earlier rounds stay claimable), `claimFee(round)`, `claimable(round, operator)`, `listOperators()`.

10. **10-XgoPlasmaGovernance.sol** — `XgoPlasmaGovernance`
    - Simple member governance for parameter changes.
    - `propose(title, parameter, newValue)`, `vote(proposalId, support)`, `tally(proposalId)` (owner, after 3-day voting period, quorum 3, majority wins), `execute(proposalId)`, `addMember(address)`, `removeMember(address)`, `getProposal(proposalId)`.

11. **11-XgoPlasmaEmergency.sol** — `XgoPlasmaEmergency`
    - Emergency pause / escape hatch.
    - `pause(reason)` (owner or guardian), `unpause()` (owner), `isPaused()` (auto-expires after 30-day pause duration), `pauseExpired()`, `recordEmergencyBalance(user, amount)` (owner), `emergencyWithdraw()` (only while paused), `setGuardian(address)`.

12. **12-XgoPlasmaUTXO.sol** — `XgoPlasmaUTXO`
    - UTXO-style output tracking.
    - `createOutput(ownerAddr, amount, token)` (operator), `spendOutput(outputId, newOutputId, newOwner, newAmount)` (owner only, once — double-spend rejected, new amount cannot exceed the output amount), `exitOutput(outputId)`, `getOutput(outputId)`, `isUnspent(outputId)`.

13. **13-XgoPlasmaMerkle.sol** — `XgoPlasmaMerkle`
    - Merkle proof verification helper (pure, no stored state).
    - `verify(leaf, proof, root)`, `leafHash(ownerAddr, amount, outputId)`, `parentHash(left, right)`, `verifySingle(leaf, sibling, root)`.

14. **14-XgoPlasmaMassExit.sol** — `XgoPlasmaMassExit`
    - Mass exit: many users exit together in one round.
    - `openRound()` (owner), `joinRound(roundId, outputId, amount)` (once per output, once per user), `finaliseRound(roundId)` (after 7-day window), `claim(roundId)` (once per participant; pays out via the Vault when one is set with `setVault()`), `getParticipant(roundId, user)`.

15. **15-XgoPlasmaWatcher.sol** — `XgoPlasmaWatcher`
    - Watchtower: watchers monitor exits and flag bad ones.
    - `registerWatcher()` (payable, 0.01 ETH bond), `removeWatcher(watcher)` (owner, bond returned), `flagExit(exitId, reason)`, `flagAndChallengeExit(exitId, reason)` (flags AND opens the challenge in the exit game in one call, `setExitGame()`), `resolveFlag(flagId, upheld)` (owner), `isWatcher(account)`, `listWatchers()`.

## The wired flow

Deposit (21) → child chain spends (UTXO 12, ChildChain 24) → state roots (08)
→ checkpoints (02, optionally from finalised state) → fraud proofs (03) →
exit (22, or ExitGame 07) → challenge (23, watcher flags 15) → finalise →
Vault releases funds (25). Mass exit (14) is the group path when the operator
goes offline. Fees (09), governance (10), emergency (11), registry (06) and
bond (01) support the whole suite. Full deploy order and wiring table:
COMPILE-REPORT.md.

## Compile results

All 15 contracts compile cleanly with solc 0.8.26 (`--bin --optimize`, exit 0, no errors or warnings), re-checked 14 Dec 2026 after the completion pass (see COMPILE-REPORT.md for the full 20-contract report). Non-empty bytecode sizes (bytes):

| Contract | Bytecode |
|---|---|
| XgoPlasmaBond | 2,236 |
| XgoPlasmaCheckpoint | 3,683 |
| XgoPlasmaFraudProof | 3,290 |
| XgoPlasmaTokenBridge | 3,956 |
| XgoPlasmaOperator | 1,965 |
| XgoPlasmaRegistry | 5,893 |
| XgoPlasmaExitGame | 4,799 |
| XgoPlasmaState | 2,473 |
| XgoPlasmaFee | 3,356 |
| XgoPlasmaGovernance | 6,021 |
| XgoPlasmaEmergency | 2,597 |
| XgoPlasmaUTXO | 2,861 |
| XgoPlasmaMerkle | 1,115 |
| XgoPlasmaMassExit | 3,166 |
| XgoPlasmaWatcher | 4,204 |

One fix was needed during the first check: `XgoPlasmaMerkle.verifySingle` passed a `memory` proof array to a `calldata` parameter — the internal verifier now takes `memory`, and the contract recompiled clean. Completion pass fixes (14 Dec 2026): per-round fee snapshots, UTXO amount check, fraud-proof window guard, registry batch seeding, emergency `pauseExpired()`, and the Checkpoint↔State, Bridge↔ExitGame, Watcher↔ExitGame and MassExit↔Vault links.
