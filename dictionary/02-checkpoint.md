# 02 — Checkpoint (XgoPlasmaCheckpoint)

- **Contract:** `XgoPlasmaCheckpoint`
- **File:** `contracts/02-XgoPlasmaCheckpoint.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

The operator regularly posts a **checkpoint**: a short fingerprint (state root) of a range of child-chain blocks, stored on the root chain. Everyone gets a **challenge window** to object. If nobody proves it wrong in time, it **finalises** and becomes the agreed state. If it is proven wrong, it is **rejected**.

## Key terms defined

- **Checkpoint** — a submitted state root covering child-chain blocks from `startBlock` to `endBlock`.
- **State root** — a single hash (`bytes32`) that summarises the whole child-chain state for that range.
- **Challenge window** — the time after submission during which anyone may challenge. Default: **7 days**.
- **Status** — `Pending` (awaiting challenge), `Finalised` (window passed, accepted), `Rejected` (proven invalid).

## Key functions

| Function | What it does |
|---|---|
| `submitCheckpoint(stateRoot, startBlock, endBlock)` | Operator only. Records a new checkpoint. The block range must follow the previous checkpoint (`startBlock > last.endBlock`). Returns the checkpoint id. |
| `finaliseCheckpoint(id)` | Anyone may call once the challenge window has passed. Marks a Pending checkpoint Finalised and updates `latestFinalised`. |
| `rejectCheckpoint(id, reason)` | Only the fraud-proof contract may call this. Marks a Pending checkpoint Rejected. |
| `inChallengeWindow(id)` (view) | True while the checkpoint is Pending and inside its window. |
| `setOperator(_operator)` / `setFraudProof(_fraudProof)` / `setChallengeWindow(_challengeWindow)` | Owner only. Wires up who may submit / reject, and how long the window lasts. |
| `checkpointCount()` / `getCheckpoint(id)` (view) | Read how many checkpoints exist, and the details of one. |

## Key events

- `CheckpointSubmitted(id, stateRoot, startBlock, endBlock)`
- `CheckpointFinalised(id, stateRoot)`
- `CheckpointRejected(id, stateRoot, reason)`
- `OperatorSet(operator)` · `FraudProofSet(fraudProof)`

## Key errors

`NotOwner`, `NotOperator`, `NotFraudProof`, `InvalidRange`, `NotPending`, `ChallengeWindowOpen`, `ChallengeWindowClosed`

## Inputs / outputs

- **In:** a state root hash, a block range, a checkpoint id.
- **Out:** a checkpoint id; the checkpoint's status and `latestFinalised` id.

## Links to other contracts

- **03 — Fraud Proof (`XgoPlasmaFraudProof`)** is the only contract allowed to reject a checkpoint — it calls `rejectCheckpoint()` when a proof is ruled valid.
- **08 — State (`XgoPlasmaState`)** records per-block state roots; checkpoints summarise ranges of those blocks.
- **24 — Child Chain (`XgoPlasmaChildChain`)** is where the blocks being checkpointed come from.
- **07 — Exit Game / 22 — Exit** rely on finalised checkpoints: exits are proven against finalised state.
