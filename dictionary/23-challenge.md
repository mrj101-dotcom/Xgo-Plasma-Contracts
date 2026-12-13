# 23 — Challenge (XgoPlasmaChallenge)

- **Contract:** `XgoPlasmaChallenge`
- **File:** `contracts/23-XgoPlasmaChallenge.sol` (in the smart-contracts library, `~/workspace/smart-contracts-for-sale/contracts/`)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

**Challenge a fraudulent plasma exit.** A challenger posts a **bond** and a **proof hash** (for example, proof the funds were already spent on the child chain). The **operator** resolves the challenge: if it is valid, the exit is cancelled and the challenger is rewarded from the exit bond; if it is invalid, the challenger's bond is **slashed** to the exit requester.

## Key terms defined

- **Challenge** — a record: `exitId`, `challenger`, `proofHash`, `proofNote`, `bond`, `createdAt`, `status`.
- **Proof hash** — a hash of the proof that the exit is fraudulent (e.g. proof the funds were already spent).
- **Challenge bond** — ETH posted by the challenger. Default: **0.01 ether**.
- **Challenge status** — `Open`, `Valid`, `Invalid`.
- **One challenge per exit** — `challengeByExit[exitId]` records the challenge for an exit, and a second challenge for the same exit is rejected.

## Key functions

| Function | What it does |
|---|---|
| `challengeExit(exitId, proofHash, proofNote)` (payable) | Open a challenge against an exit. Must send at least the challenge bond, and the exit must not already be challenged. Calls the exit contract to mark it Challenged. Returns the challenge id (ids start at 1). |
| `resolveChallenge(challengeId, valid)` | Operator (or owner) only, while the challenge is Open. Valid = exit was fraudulent: the exit stays cancelled, the challenger keeps their bond (the reward comes from the exit bond). Invalid = the exit is cleared to proceed, and the challenger's bond is slashed to the exit requester. |
| `setOperator(_operator)` / `setExitContract(_exitContract)` | Owner only. Changes who resolves challenges, and which exit contract is used. |
| `getChallenge(challengeId)` (view) | Returns the full challenge record. Reverts for an unknown challenge. |

## Key events

- `ChallengeOpened(challengeId, exitId, challenger, proofHash)`
- `ChallengeResolved(challengeId, exitId, valid, resolver)`
- `OperatorChanged(oldOperator, newOperator)`
- `ExitContractSet(exitContract)`

## Key errors

This contract uses `require` with text messages (`"Not owner"`, `"Not operator"`, `"Zero address"`, `"Bond too low"`, `"Exit already challenged"`, `"Not open"`, `"Bond payout failed"`, `"Unknown challenge"`) rather than custom errors.

## Inputs / outputs

- **In:** an exit id, a proof hash, a proof note, a challenge bond in ETH.
- **Out:** a challenge id; the challenger bond returned to the challenger (valid) or slashed to the exit requester (invalid).

## Links to other contracts

- **22 — Exit (`XgoPlasmaExit`)** — talks to it through the `IPlasmaExitMinimal` interface (`markChallenged`, `clearChallenge`, `getExit`). It is the only contract allowed to change an exit's challenged state.
- **07 — Exit Game (`XgoPlasmaExitGame`)** — the same challenge idea in one contract: anyone challenges with a reason, and the operator rules on it.
- **03 — Fraud Proof (`XgoPlasmaFraudProof`)** — the parallel mechanism for *checkpoints*: submit proof a checkpoint is wrong, and a verifier rules on it.
- **01 — Bond (`XgoPlasmaBond`)** — bonds are the shared mechanism: the challenger stakes money, and loses it if they are wrong.
- **15 — Watcher (`XgoPlasmaWatcher`)** — watchers are the people most likely to spot a fraudulent exit and open a challenge here.
