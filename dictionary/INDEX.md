# Plasma Contracts Dictionary — Index

One file per contract, plus one A–Z glossary. All contracts are original Xgo code, **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

Contract files live in two places:

- Suite 01–15: `~/workspace/plasma-contracts-xgo/contracts/`
- Library 21–25: `~/workspace/smart-contracts-for-sale/contracts/`

## The dictionary

| File | Contract | One-line summary |
|---|---|---|
| [01-bond.md](01-bond.md) | `XgoPlasmaBond` | Operators and challengers stake a bond; a bad actor's bond can be slashed, a good actor's withdrawn after a lock. |
| [02-checkpoint.md](02-checkpoint.md) | `XgoPlasmaCheckpoint` | The operator posts state roots for block ranges; they finalise if nobody proves them wrong in the challenge window. |
| [03-fraud-proof.md](03-fraud-proof.md) | `XgoPlasmaFraudProof` | Anyone can submit proof a checkpoint is wrong; a valid proof gets the checkpoint rejected. |
| [04-token-bridge.md](04-token-bridge.md) | `XgoPlasmaTokenBridge` | Locks tokens on the root chain to move them to the child chain, and releases them back on an operator-confirmed exit. |
| [05-operator.md](05-operator.md) | `XgoPlasmaOperator` | Public registry of who runs the child chain, with signing keys that can be rotated and operators that can be removed. |
| [06-registry.md](06-registry.md) | `XgoPlasmaRegistry` | The suite's address book: every contract's name, version and address in one place. |
| [07-exit-game.md](07-exit-game.md) | `XgoPlasmaExitGame` | The exit rules: start an exit with a bond, anyone may challenge, the operator rules, unchallenged exits finalise. |
| [08-state.md](08-state.md) | `XgoPlasmaState` | Per-block state roots committed by the operator; a root finalises after a delay unless disputed first. |
| [09-fee.md](09-fee.md) | `XgoPlasmaFee` | Collects fees in ETH and shares them out to operators by share, one fixed round at a time. |
| [10-governance.md](10-governance.md) | `XgoPlasmaGovernance` | Token-free, member-based voting on plasma parameters: propose, vote, tally, execute. |
| [11-emergency.md](11-emergency.md) | `XgoPlasmaEmergency` | The escape hatch: owner or guardian pauses the system, users emergency-withdraw their recorded balance; pauses auto-expire. |
| [12-utxo.md](12-utxo.md) | `XgoPlasmaUTXO` | Tracks unspent outputs: created, spent once, or exited — spending an already-spent output is rejected. |
| [13-merkle.md](13-merkle.md) | `XgoPlasmaMerkle` | Pure Merkle proof checks: prove a transaction belongs to a block whose root was committed on-chain. |
| [14-mass-exit.md](14-mass-exit.md) | `XgoPlasmaMassExit` | Many users exit together in one round when the operator goes offline; each participant claims once. |
| [15-watcher.md](15-watcher.md) | `XgoPlasmaWatcher` | Watchtower registry: bonded watchers monitor exits and flag the ones they believe are invalid. |
| [21-deposit.md](21-deposit.md) | `XgoPlasmaDeposit` | The entry point: record ETH / ERC20 deposits on the root chain, each with a receipt id the exit uses. |
| [22-exit.md](22-exit.md) | `XgoPlasmaExit` | Request a withdrawal with a bond; it finalises after the challenge period if unchallenged, and the vault then releases the funds. |
| [23-challenge.md](23-challenge.md) | `XgoPlasmaChallenge` | Challenge a fraudulent exit with a proof hash and a bond; the operator rules, and a wrong challenger loses their bond. |
| [24-child-chain.md](24-child-chain.md) | `XgoPlasmaChildChain` | The child chain's block record: the operator submits blocks in order, anyone can dispute one, the operator resolves it. |
| [25-vault.md](25-vault.md) | `XgoPlasmaVault` | Holds the deposited funds and releases them only on a finalised exit, only when called by the exit contract. |
| [glossary-a-z.md](glossary-a-z.md) | — | A–Z glossary of plasma terms in plain English, for beginners. |

## How the system fits together (short version)

1. **In:** deposit funds (21) or lock them on the bridge (04) → they are spent on the child chain (24), tracked as UTXOs (12).
2. **Secured:** the operator commits state roots (08) and checkpoints (02); anyone can dispute state, submit a fraud proof (03), or watch exits (15).
3. **Out:** start an exit (07 / 22) with a bond, wait out the challenge period, challenge it if it is fraudulent (23) — then the vault (25) releases the funds. If the operator goes offline, exit together (14) or use the emergency hatch (11).
4. **Run it:** operators are registered (05) and staked (01), paid fees by share (09), and the rules are decided by governance (10); every contract is found via the registry (06), and Merkle proofs (13) are how exits are proven.

## Notes

- Each entry was written from the actual contract file — function names, events, errors, defaults (7-day challenge periods, 0.01 ether bonds, 3-day voting, 30-day pause) are taken from the code, not invented.
- Where a contract uses `require` text messages instead of custom errors, the entry says so.
- A copy of this dictionary folder is also kept in the library folder (`~/workspace/smart-contracts-for-sale/dictionary/`) with the same structure, because contracts 21–25 live there.
