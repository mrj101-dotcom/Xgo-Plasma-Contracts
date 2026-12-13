# Xgo Plasma Contracts — Compile & Completion Report

**Date:** 14 Dec 2026
**Compiler:** solc 0.8.26 (`solc-linux-amd64-v0.8.26+commit.8a97fa7a`), `--bin --optimize`
**Scope:** all 20 plasma contracts — the 15-contract separate suite in
`~/workspace/plasma-contracts-xgo/contracts/` plus contracts 21–25 in
`~/workspace/smart-contracts-for-sale/contracts/`
**Result: 20 / 20 PASS, 0 errors, 0 warnings. Total 2,326 lines.**

The public `plasma-contracts` OMG fork was not touched. Nothing deployed.
UNAUDITED / EDUCATIONAL ONLY — testnet first, independent audit before any
real funds or real users.

## Per-contract results

| # | Contract | File | Lines | Bytecode (bytes) | Result |
|---|----------|------|------:|-----------------:|--------|
| 01 | XgoPlasmaBond | 01-XgoPlasmaBond.sol | 114 | 2,236 | PASS, 0 warnings |
| 02 | XgoPlasmaCheckpoint | 02-XgoPlasmaCheckpoint.sol | 153 | 3,683 | PASS, 0 warnings |
| 03 | XgoPlasmaFraudProof | 03-XgoPlasmaFraudProof.sol | 116 | 3,290 | PASS, 0 warnings |
| 04 | XgoPlasmaTokenBridge | 04-XgoPlasmaTokenBridge.sol | 150 | 3,956 | PASS, 0 warnings |
| 05 | XgoPlasmaOperator | 05-XgoPlasmaOperator.sol | 103 | 1,965 | PASS, 0 warnings |
| 06 | XgoPlasmaRegistry | 06-XgoPlasmaRegistry.sol | 100 | 5,893 | PASS, 0 warnings |
| 07 | XgoPlasmaExitGame | 07-XgoPlasmaExitGame.sol | 133 | 4,799 | PASS, 0 warnings |
| 08 | XgoPlasmaState | 08-XgoPlasmaState.sol | 94 | 2,473 | PASS, 0 warnings |
| 09 | XgoPlasmaFee | 09-XgoPlasmaFee.sol | 102 | 3,356 | PASS, 0 warnings |
| 10 | XgoPlasmaGovernance | 10-XgoPlasmaGovernance.sol | 128 | 6,021 | PASS, 0 warnings |
| 11 | XgoPlasmaEmergency | 11-XgoPlasmaEmergency.sol | 97 | 2,597 | PASS, 0 warnings |
| 12 | XgoPlasmaUTXO | 12-XgoPlasmaUTXO.sol | 95 | 2,861 | PASS, 0 warnings |
| 13 | XgoPlasmaMerkle | 13-XgoPlasmaMerkle.sol | 58 | 1,115 | PASS, 0 warnings |
| 14 | XgoPlasmaMassExit | 14-XgoPlasmaMassExit.sol | 117 | 3,166 | PASS, 0 warnings |
| 15 | XgoPlasmaWatcher | 15-XgoPlasmaWatcher.sol | 118 | 4,204 | PASS, 0 warnings |
| 21 | XgoPlasmaDeposit | 21-XgoPlasmaDeposit.sol | 104 | 2,891 | PASS, 0 warnings |
| 22 | XgoPlasmaExit | 22-XgoPlasmaExit.sol | 180 | 5,080 | PASS, 0 warnings |
| 23 | XgoPlasmaChallenge | 23-XgoPlasmaChallenge.sol | 131 | 4,467 | PASS, 0 warnings |
| 24 | XgoPlasmaChildChain | 24-XgoPlasmaChildChain.sol | 94 | 2,705 | PASS, 0 warnings |
| 25 | XgoPlasmaVault | 25-XgoPlasmaVault.sol | 139 | 4,952 | PASS, 0 warnings |

## Gaps found in the audit — and what was fixed

The contracts all compiled before this pass, but the suite was not complete:
several documented flows could never actually happen on-chain. All of these
are now fixed (contract code, not just docs):

1. **Exit → Vault was unwired (21–25 flow broken).** `XgoPlasmaExit.finaliseExit()`
   refunded the bond but never told the vault to release funds, and
   `XgoPlasmaVault.releaseExit()` could only be called by the exit contract —
   so funds could never be released at all.
   Fix: `XgoPlasmaExit` gained a `vault` address, `setVault()`, and
   `finaliseExit()` now calls `vault.releaseExit(exitId)` atomically (if the
   vault cannot pay, finalisation reverts and nothing is lost).
2. **Valid challenge left the exit bond stuck.** `XgoPlasmaChallenge` said the
   reward "comes from the exit bond, handled there" — but no code handled it:
   a challenged exit could never be finalised or cancelled, and its bond was
   stuck forever. Also, after an invalid challenge the exit could never be
   challenged again (`challengeByExit` was never cleared).
   Fix: `XgoPlasmaExit.cancelExitByChallenge(exitId, challenger)` (challenge
   contract only) cancels the exit and pays its bond to the challenger;
   `XgoPlasmaChallenge.resolveChallenge()` calls it on a valid challenge and
   clears `challengeByExit` on an invalid one.
3. **Fee rounds lost unclaimed fees.** `XgoPlasmaFee.claimable()` used the
   single `roundTotal` of the latest round, so opening a new round made every
   earlier round unclaimable — those fees were stranded.
   Fix: per-round snapshots `roundTotals[round]`; any past round stays
   claimable.
4. **UTXO could create value from nothing.** `spendOutput()` never checked
   `newAmount <= amount`.
   Fix: added the check.
5. **Fraud proof could revert after the window closed.** Resolving a valid
   proof after the checkpoint left Pending reverted inside
   `rejectCheckpoint`, with no clear error.
   Fix: `resolveFraudProof()` now reverts early with `CheckpointNotPending`
   if the checkpoint is no longer in its challenge window.
6. **Cross-contract links were documentation only.** Checkpoint ↔ State,
   Bridge ↔ ExitGame, Watcher ↔ ExitGame, MassExit ↔ Vault had no code.
   Fixes (all optional, set by owner, zero-address = feature off):
   - `XgoPlasmaCheckpoint.submitCheckpointFromState(start, end)` — builds a
     checkpoint from the finalised state root of `endBlock` in
     `XgoPlasmaState` (`setStateContract()`).
   - `XgoPlasmaTokenBridge.releaseForFinalisedExit(depositId, exitId, recipient)`
     — releases only when `XgoPlasmaExitGame` shows the exit Finalised
     (`setExitGame()`).
   - `XgoPlasmaWatcher.flagAndChallengeExit(exitId, reason)` — flags an exit
     AND opens the challenge in the exit game in one call (`setExitGame()`).
   - `XgoPlasmaMassExit.claim()` now pays out via the vault when one is set
     (`setVault()`); `XgoPlasmaVault.releaseMassExit(roundId, user, amount)`
     pays ETH once per (round, user) (`setMassExitContract()`).
7. **Registry had no batch seeding.** Fix: `XgoPlasmaRegistry.registerSuite(names, versions, addresses)` registers the whole suite in one call.
8. **Emergency pause expiry was hard to read.** Fix: `XgoPlasmaEmergency.pauseExpired()` view, alongside `isPaused()`.

## The full wired flow (deploy order)

```
1. Deploy XgoPlasmaRegistry, XgoPlasmaOperator, XgoPlasmaBond
2. Deploy XgoPlasmaDeposit (operator) and XgoPlasmaVault (exit, deposit)
3. Deploy XgoPlasmaExit, then XgoPlasmaChallenge (exit, operator)
   - Exit.setChallengeContract(challenge) ; Exit.setVault(vault)
   - Vault.setExitContract(exit) ; Vault.setDepositContract(deposit)
   - Deposit.setOperator(exit) so exits can be marked started
4. Deploy XgoPlasmaChildChain (operator) and XgoPlasmaState (operator)
5. Deploy XgoPlasmaCheckpoint (operator), XgoPlasmaFraudProof (checkpoint)
   - Checkpoint.setFraudProof(fraudProof) ; Checkpoint.setStateContract(state)
   - FraudProof.setCheckpoint(checkpoint)
6. Deploy XgoPlasmaTokenBridge (operator), XgoPlasmaExitGame,
   XgoPlasmaUTXO, XgoPlasmaMerkle (pure, no wiring)
   - Bridge.setExitGame(exitGame) (optional)
7. Deploy XgoPlasmaMassExit, XgoPlasmaWatcher, XgoPlasmaFee,
   XgoPlasmaGovernance, XgoPlasmaEmergency
   - MassExit.setVault(vault) ; Vault.setMassExitContract(massExit)
   - Watcher.setExitGame(exitGame) (optional)
   - Bond.setSlasher(challenge) so a valid challenge can slash bonds
8. Register everything in the Registry with registerSuite()
```

End-to-end user flow:

```
depositEth()/depositToken()          (21 Deposit — funds locked)
  -> child chain spends (UTXO 12, ChildChain 24 submits blocks)
  -> operator commits state roots (08 State) and checkpoints (02)
  -> fraud proofs can reject bad checkpoints (03, 7-day window)
  -> user starts an exit (22 Exit, 0.01 ETH bond; or 07 ExitGame)
  -> anyone can challenge it (23 Challenge, 0.01 ETH bond; watcher 15 can flag)
  -> valid challenge cancels the exit, bond to challenger (22+23)
  -> invalid challenge returns the exit to Pending, challenger bond slashed
  -> after 7 days unchallenged: finaliseExit() refunds bond AND
     the Vault releases the funds (25) — atomically
  -> operator offline? MassExit (14) round: join, finalise, claim via Vault
  -> fees collected and shared per round (09); governance votes params (10);
     emergency pause + recorded-balance withdrawals (11)
```

## Known limits (by design, documented in the contracts)

- `XgoPlasmaExitGame` (07) is a standalone exit-game variant: it records
  finalisation and refunds the bond, but does not move funds — use 22+23+25
  for the wired funds flow, or wire it to the Bridge via
  `releaseForFinalisedExit()`.
- `XgoPlasmaGovernance.execute()` records the decision on-chain; applying a
  parameter change to another contract is done by the owner reading it.
- `XgoPlasmaEmergency.emergencyWithdraw()` only pays balances the owner
  recorded with `recordEmergencyBalance()`; the contract must be funded.
- Merkle proofs are verified off-chain/on demand; no contract in the suite
  currently verifies a Merkle proof as part of an exit — `XgoPlasmaMerkle`
  is the helper for front-ends and future wiring.
- No contract here verifies child-chain transactions — fraud proofs are
  submitted as a proof hash + note and ruled on by the verifier/operator.
  A production plasma chain needs full transaction validation.
- No deployment has been made. Testnet first, independent audit before any
  real funds.
