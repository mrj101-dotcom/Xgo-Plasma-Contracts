# 03 — Fraud Proof (XgoPlasmaFraudProof)

- **Contract:** `XgoPlasmaFraudProof`
- **File:** `contracts/03-XgoPlasmaFraudProof.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

If the operator posts a wrong checkpoint, anyone can submit a **fraud proof** — a proof hash plus a short note describing the fault — while the checkpoint is still in its challenge window. A designated **verifier** reviews the proof. If it is valid, the checkpoint is rejected. If not, the proof is recorded as invalid and nothing changes. A checkpoint can only be killed with evidence.

## Key terms defined

- **Fraud proof** — evidence that a checkpoint is wrong: a `proofHash` (hash of the proof) and a `note` describing the fault.
- **Verifier** — the address allowed to rule on proofs. Defaults to the owner.
- **Challenge window** — the period (set by the checkpoint contract) during which a proof may be submitted.

## Key functions

| Function | What it does |
|---|---|
| `submitFraudProof(checkpointId, proofHash, note)` | Anyone may call, but only while the checkpoint is in its challenge window. Records the proof and returns its id. |
| `resolveFraudProof(id, valid, reason)` | Verifier only. Marks the proof resolved. If valid, it calls the checkpoint contract to reject that checkpoint. |
| `setVerifier(_verifier)` / `setCheckpoint(_checkpoint)` | Owner only. Changes who rules on proofs, and which checkpoint contract is used. |
| `proofCount()` / `getProof(id)` (view) | Read how many proofs exist, and the details of one. |

## Key events

- `FraudProofSubmitted(id, checkpointId, submitter, proofHash)`
- `FraudProofResolved(id, checkpointId, valid, reason)`
- `VerifierSet(verifier)` · `CheckpointSet(checkpoint)`

## Key errors

`NotOwner`, `NotVerifier`, `NotInChallengeWindow`, `AlreadyResolved`, `NoCheckpoint`

## Inputs / outputs

- **In:** a checkpoint id, a proof hash, a note, a ruling (valid / invalid) and a reason.
- **Out:** a proof id; a rejected checkpoint (when a proof is ruled valid).

## Links to other contracts

- **02 — Checkpoint (`XgoPlasmaCheckpoint`)** — this contract talks to it through the `ICheckpoint` interface (`rejectCheckpoint`, `getCheckpoint`, `inChallengeWindow`). It is the only caller allowed to reject a checkpoint.
- **23 — Challenge (`XgoPlasmaChallenge`)** is the parallel mechanism for exits: it challenges fraudulent *exits*, while this contract challenges fraudulent *checkpoints*.
- **15 — Watcher (`XgoPlasmaWatcher`)** — watchers are the people most likely to spot a bad checkpoint and submit a proof here.
