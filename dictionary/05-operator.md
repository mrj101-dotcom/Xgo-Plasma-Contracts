# 05 — Operator (XgoPlasmaOperator)

- **Contract:** `XgoPlasmaOperator`
- **File:** `contracts/05-XgoPlasmaOperator.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

A public registry of the **operators** who run a plasma child chain. The owner registers an operator with a **signing key**, can rotate that key if it is compromised, and can remove or re-activate an operator. Every change is emitted as an event, so the operator set is public and auditable.

## Key terms defined

- **Operator** — the party that runs the child chain: it submits blocks, checkpoints and releases.
- **Signing key** — a `bytes32` hash / identifier of the operator's signing key, used to identify which key signed child-chain data.
- **Active** — whether an operator is currently in service. Removed operators stay readable in the record.

## Key functions

| Function | What it does |
|---|---|
| `registerOperator(operatorAddress, signingKey)` | Owner only. Registers a new operator. Reverts if already registered. |
| `rotateKey(operatorAddress, newKey)` | Owner only. Replaces an active operator's signing key, emitting the old and new keys. |
| `removeOperator(operatorAddress)` | Owner only. Deactivates an operator (the record stays readable). |
| `reactivateOperator(operatorAddress)` | Owner only. Re-activates a removed operator. |
| `isActiveOperator(operatorAddress)` (view) | True if the operator is currently active. |
| `operatorCount()` / `getOperator(operatorAddress)` (view) | Read how many operators were ever registered, and one operator's details. |
| `transferOwnership(newOwner)` | Owner only. Transfers ownership of this registry. |

## Key events

- `OperatorRegistered(operatorAddress, signingKey)`
- `OperatorKeyRotated(operatorAddress, oldKey, newKey)`
- `OperatorRemoved(operatorAddress)`
- `OwnershipTransferred(oldOwner, newOwner)`

## Key errors

`NotOwner`, `AlreadyRegistered`, `NotRegistered`, `NotActive`

## Inputs / outputs

- **In:** an operator address and a signing-key hash.
- **Out:** the public operator list and each operator's status.

## Links to other contracts

- **01 — Bond (`XgoPlasmaBond`)** — operators stake a bond here as a promise to behave; this registry says *who* they are.
- **02 — Checkpoint, 04 — Token Bridge, 08 — State** — each of these has its own `operator` address; the operators named there should be the ones registered here.
- **06 — Registry (`XgoPlasmaRegistry`)** — the suite-wide address book; it can record where this operator registry lives.
- **09 — Fee (`XgoPlasmaFee`)** — fees are distributed to operators; this registry identifies them.
