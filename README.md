© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo Plasma Contracts — Separate Set

A complete, separate set of **15 original Xgo plasma-style smart contracts**, kept apart from the first set (21–25 in `~/workspace/smart-contracts-for-sale/contracts/`).

**Original Xgo code only. UNAUDITED / EDUCATIONAL ONLY.**
Test on a testnet before any real funds. No security or audit claims. No deployment has been made. No OMG Network code copied. The public `plasma-contracts` fork was not touched.

## Contracts

| # | File | Contract | What it does |
|---|------|----------|--------------|
| 1 | `contracts/01-XgoPlasmaBond.sol` | `XgoPlasmaBond` | Bond / staking for operators and challengers — deposit, slash, withdraw after a lock period |
| 2 | `contracts/02-XgoPlasmaCheckpoint.sol` | `XgoPlasmaCheckpoint` | Checkpoint submission — operator submits a state root, with a challenge window and finalisation |
| 3 | `contracts/03-XgoPlasmaFraudProof.sol` | `XgoPlasmaFraudProof` | Fraud proof submission — submit a proof hash, verifier rules on it, an invalid checkpoint is rejected |
| 4 | `contracts/04-XgoPlasmaTokenBridge.sol` | `XgoPlasmaTokenBridge` | Bridge tokens between root and child chain — lock on one side, release on the other, with events |
| 5 | `contracts/05-XgoPlasmaOperator.sol` | `XgoPlasmaOperator` | Operator registry — register, rotate keys, remove / re-activate operator, with owner controls and events |
| 6 | `contracts/06-XgoPlasmaRegistry.sol` | `XgoPlasmaRegistry` | Registry of the whole suite — look up any plasma contract by name, version and address |
| 7 | `contracts/07-XgoPlasmaExitGame.sol` | `XgoPlasmaExitGame` | Exit game — start an exit with a bond, challenge it, finalise after the window, bond forfeited on a valid challenge |
| 8 | `contracts/08-XgoPlasmaState.sol` | `XgoPlasmaState` | State commitments — operator commits block roots, roots finalise after a delay unless disputed |
| 9 | `contracts/09-XgoPlasmaFee.sol` | `XgoPlasmaFee` | Fee collection and distribution — fees in, operators claim their share per round |
| 10 | `contracts/10-XgoPlasmaGovernance.sol` | `XgoPlasmaGovernance` | Simple governance — members propose parameter changes, vote, tally, execute |
| 11 | `contracts/11-XgoPlasmaEmergency.sol` | `XgoPlasmaEmergency` | Emergency pause / escape hatch — owner or guardian pauses, users emergency-withdraw recorded balances; pause auto-expires |
| 12 | `contracts/12-XgoPlasmaUTXO.sol` | `XgoPlasmaUTXO` | UTXO-style outputs — create, spend once (double-spend rejected), exit an output |
| 13 | `contracts/13-XgoPlasmaMerkle.sol` | `XgoPlasmaMerkle` | Merkle proof verification helper for exits and challenges — pure functions, no stored state |
| 14 | `contracts/14-XgoPlasmaMassExit.sol` | `XgoPlasmaMassExit` | Mass exit — users exit together in one round when the operator goes offline, claim once each |
| 15 | `contracts/15-XgoPlasmaWatcher.sol` | `XgoPlasmaWatcher` | Watchtower — watchers bond, monitor exits, flag invalid ones for the exit game to act on |

## How they fit together

- `XgoPlasmaRegistry` is the directory — every other contract is registered there by name, version and address (`registerSuite()` seeds the whole suite in one call).
- `XgoPlasmaOperator` holds the registry of who may run the child chain.
- `XgoPlasmaBond` stakes those operators (and challengers) so bad behaviour can be slashed.
- `XgoPlasmaState` is where the operator commits block roots; `XgoPlasmaCheckpoint` is where state roots are submitted with a challenge window — `submitCheckpointFromState()` builds a checkpoint from a finalised state root instead of trusting an operator-supplied root alone.
- `XgoPlasmaFraudProof` is how a checkpoint is challenged and, if the proof is valid, rejected.
- `XgoPlasmaMerkle` proves a transaction belongs to a committed block root — used by exits and challenges.
- `XgoPlasmaUTXO` tracks unspent outputs; `XgoPlasmaExitGame` runs single exits and `XgoPlasmaMassExit` runs group exits when the operator goes offline (its `claim()` pays out via the Vault when one is set).
- `XgoPlasmaWatcher` monitors exits and flags bad ones — `flagAndChallengeExit()` opens the challenge in the exit game in the same call.
- `XgoPlasmaTokenBridge` locks tokens on the root chain to move them to the child chain, and releases them back on a confirmed exit (`releaseForFinalisedExit()` requires a finalised exit in the exit game).
- `XgoPlasmaFee` collects fees and pays operators by share (per-round snapshots, so earlier rounds stay claimable).
- `XgoPlasmaGovernance` lets members vote on parameter changes.
- `XgoPlasmaEmergency` is the escape hatch: pause everything and let users withdraw recorded balances.

The wired funds flow lives in contracts 21–25 (Deposit → Exit → Challenge → Vault). Full deploy order, wiring table and completion report: `COMPILE-REPORT.md`.

All Solidity `^0.8.20`. Compile with solc 0.8.26 (see INDEX.md for results).

## Limits

- Educational sample contracts only — not audited, not a production plasma chain.
- Nothing here is deployed, and nothing here moves real funds.
- Use on a testnet first, get an independent audit before any real use.

## Contribute

Want to help add to this project? See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions are welcome via pull request and are licensed to Joel Garland / Xgo — see CONTRIBUTING.md for details.
