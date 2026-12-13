# 24 — Child Chain (XgoPlasmaChildChain)

- **Contract:** `XgoPlasmaChildChain`
- **File:** `contracts/24-XgoPlasmaChildChain.sol` (in the smart-contracts library, `~/workspace/smart-contracts-for-sale/contracts/`)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

A simple **child-chain state record**. The operator submits blocks (**block number + block hash**) in order; anyone can read the latest block and check a block hash. A block can be **flagged for dispute**, which the operator can then **resolve**. This is a state record only — the code itself says it does **not** verify transactions or Merkle proofs; a production child chain needs full transaction validation and fraud proofs.

## Key terms defined

- **Child block** — a record: `blockNumber`, `blockHash`, `submitter`, `timestamp`, `disputed`, `resolved`.
- **Latest block** — `latestBlockNumber` is the highest block submitted so far; `latestBlockHash()` returns its hash (or zero if none).
- **Dispute** — anyone flagging a block as possibly containing an invalid transaction. `upheld = true` when resolving means the block was bad.

## Key functions

| Function | What it does |
|---|---|
| `submitBlock(blockHash)` | Operator (or owner) only. Submits the next block in order (block number = latest + 1). The hash must be non-zero. Returns the block number. |
| `disputeBlock(blockNumber, reason)` | Anyone may flag a known block for dispute (once only per block). |
| `resolveDispute(blockNumber, upheld)` | Operator (or owner) only. Resolves a dispute: `upheld = true` means the block was bad. |
| `getBlock(blockNumber)` (view) | Returns the full block record. Reverts for an unknown block. |
| `latestBlockHash()` (view) | Returns the latest block's hash, or zero if no blocks yet. |
| `setOperator(_operator)` | Owner only. Changes the operator. |

## Key events

- `BlockSubmitted(blockNumber, blockHash, submitter, timestamp)`
- `BlockDisputed(blockNumber, disputer, reason)`
- `BlockDisputeResolved(blockNumber, upheld)`
- `OperatorChanged(oldOperator, newOperator)`

## Key errors

This contract uses `require` with text messages (`"Not owner"`, `"Not operator"`, `"Zero address"`, `"Empty block hash"`, `"Unknown block"`, `"Already disputed"`, `"Not disputed"`, `"Already resolved"`) rather than custom errors.

## Inputs / outputs

- **In:** a block hash; a block number and a dispute reason.
- **Out:** block numbers; the latest block hash; a block's dispute status.

## Links to other contracts

- **08 — State (`XgoPlasmaState`)** — the per-block state roots committed there describe the same blocks recorded here; a block's hash and its state root are two views of the same block.
- **02 — Checkpoint (`XgoPlasmaCheckpoint`)** — checkpoints summarise *ranges* of these child-chain blocks with one state root.
- **03 — Fraud Proof (`XgoPlasmaFraudProof`)** — a bad block is what a fraud proof is evidence about.
- **21 — Deposit (`XgoPlasmaDeposit`)** — deposits on the root chain are what get spent on this child chain.
