# 08 — State (XgoPlasmaState)

- **Contract:** `XgoPlasmaState`
- **File:** `contracts/08-XgoPlasmaState.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

Records **state roots** committed by the operator, one per child-chain block number. A root becomes **final** after a delay, unless it is **disputed** first. Front-ends and exit contracts read finality from here: only final state can be trusted for exits.

## Key terms defined

- **State root** — a `bytes32` hash summarising the child-chain state at one block.
- **Finality delay** — how long after a root is committed before it can finalise. Default: **7 days**.
- **Disputed** — flagged as possibly wrong. A disputed root cannot finalise.

## Key functions

| Function | What it does |
|---|---|
| `commitState(blockNumber, root)` | Operator only. Records a root for a block number. The root must be non-zero and the block must not already be committed. Updates `latestBlockNumber`. |
| `disputeState(blockNumber, reason)` | Anyone may dispute a committed, not-yet-final root with a non-empty reason. Marks it disputed. |
| `finaliseState(blockNumber)` | Anyone may call once the finality delay has passed, if the root is committed, not final and not disputed. Marks it finalised. |
| `isFinal(blockNumber)` (view) | True if that block's root is finalised. |
| `getState(blockNumber)` (view) | Returns the full state-root record for a block. |
| `setOperator(newOperator)` / `setFinalityDelay(newDelay)` | Owner only. Changes the committing operator and the finality delay. |

## Key events

- `StateCommitted(blockNumber, root)`
- `StateFinalised(blockNumber, root)`
- `StateDisputed(blockNumber, disputer, reason)`
- `OperatorSet(operator)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"not operator"`, `"empty root"`, `"already committed"`, `"not committed"`, `"already final"`, `"empty reason"`, `"disputed"`, `"delay not passed"`, `"zero address"`) rather than custom errors.

## Inputs / outputs

- **In:** a block number, a state-root hash, a dispute reason.
- **Out:** whether a block's state is final; the recorded root for a block.

## Links to other contracts

- **02 — Checkpoint (`XgoPlasmaCheckpoint`)** — checkpoints summarise *ranges* of blocks; this contract records the state root of *each* block.
- **24 — Child Chain (`XgoPlasmaChildChain`)** — the blocks whose hashes are committed here are submitted there.
- **03 — Fraud Proof (`XgoPlasmaFraudProof`)** — a fraudulent state root is what a fraud proof is about; disputing here is the lighter-weight flag.
- **07 — Exit Game / 22 — Exit** — exits are proven against final state, which is read from here.
