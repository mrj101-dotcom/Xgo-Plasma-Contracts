# 12 — UTXO (XgoPlasmaUTXO)

- **Contract:** `XgoPlasmaUTXO`
- **File:** `contracts/12-XgoPlasmaUTXO.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

Tracks **unspent transaction outputs (UTXOs)** on the plasma chain. An output is **created** (by the operator, e.g. on deposit), **spent once** (by its owner, creating a new output), and can be **exited** by its owner. Spending an already-spent output is rejected — that is the **double-spend protection** this contract provides on-chain.

## Key terms defined

- **UTXO (unspent transaction output)** — a chunk of funds owned by one address. You spend it whole, and spending creates a new UTXO for the recipient.
- **Output id** — the `bytes32` identifier of an output, made by hashing the owner, amount, token, timestamp and output count.
- **Token** — `bytes32(0)` means ETH; any other value is a token identifier.
- **Output status** — `None` (does not exist), `Unspent`, `Spent`, `Exited`.
- **Double-spend** — trying to spend the same output twice. Rejected here because only `Unspent` outputs can be spent.

## Key functions

| Function | What it does |
|---|---|
| `createOutput(ownerAddr, amount, token)` | Operator only. Creates a new Unspent output and returns its id. Amount must be non-zero, owner non-zero. |
| `spendOutput(outputId, newOutputId, newOwner, newAmount)` | The output's owner spends it: the old output becomes Spent (recording `spentBy`), and a new Unspent output is created for `newOwner`. The new output id must not already exist. |
| `exitOutput(outputId)` | The output's owner marks an Unspent output as Exited. (This records the exit; actual fund release happens in the exit / vault contracts.) |
| `getOutput(outputId)` (view) | Returns the full output record. |
| `isUnspent(outputId)` (view) | True only if the output exists and is Unspent. |
| `setOperator(newOperator)` | Owner only. Changes the operator who may create outputs. |

## Key events

- `OutputCreated(outputId, ownerAddr, amount)`
- `OutputSpent(outputId, newOutputId)`
- `OutputExited(outputId, ownerAddr, amount)`
- `OperatorSet(operator)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"not operator"`, `"zero address"`, `"zero amount"`, `"not unspent"`, `"not owner"`, `"new output exists"`) rather than custom errors.

## Inputs / outputs

- **In:** an owner address, an amount, a token identifier, output ids.
- **Out:** output ids; the status of any output.

## Links to other contracts

- **07 — Exit Game (`XgoPlasmaExitGame`)** — its `startExit(outputId, amount)` exits the UTXO identified here.
- **22 — Exit (`XgoPlasmaExit`)** — its exits refer to a `depositId` rather than a UTXO id, but the idea is the same: one specific chunk of funds, exited once.
- **13 — Merkle (`XgoPlasmaMerkle`)** — a Merkle proof shows that a UTXO / transaction belongs to a committed block; `leafHash(owner, amount, outputId)` builds the leaf for a UTXO.
- **14 — Mass Exit (`XgoPlasmaMassExit`)** — users join a mass-exit round with their `outputId`; this contract is where that output's status lives.
- **21 — Deposit (`XgoPlasmaDeposit`)** — a deposit is what creates the first UTXO for a user (the operator creates it here after the deposit lands).
