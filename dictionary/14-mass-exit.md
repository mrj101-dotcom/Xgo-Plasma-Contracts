# 14 — Mass Exit (XgoPlasmaMassExit)

- **Contract:** `XgoPlasmaMassExit`
- **File:** `contracts/14-XgoPlasmaMassExit.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

When the operator goes offline, users should not have to exit one by one. A **mass exit round** is opened by the owner, users **join** it with their output id and amount, the round is **finalised** after a challenge window, and each participant can then **claim** their amount once. Joining twice with the same output is rejected.

## Key terms defined

- **Mass exit** — many users exiting together in one round, instead of one exit each.
- **Round** — one mass-exit event: `openedAt`, `challengeDeadline`, `finalised`, `totalAmount`, `participantCount`.
- **Challenge period** — the window before a round can finalise. Default: **7 days**.
- **Participant** — one user in a round: their `outputId`, `amount`, and whether they have `claimed`.

## Key functions

| Function | What it does |
|---|---|
| `openRound()` | Owner only. Opens a new round (challenge deadline = now + challenge period) and returns the round id. |
| `joinRound(roundId, outputId, amount)` | Join a round that exists, is not finalised, and is still inside its window. Amount must be non-zero, the output must not already be used in this round, and the caller must not already have joined. Adds to the round total and participant count. |
| `finaliseRound(roundId)` | Owner only, after the challenge deadline has passed. Marks the round finalised. |
| `claim(roundId)` | A participant claims their amount once, after the round is finalised. Marks them claimed and emits the claim. |
| `setChallengePeriod(newPeriod)` | Owner only. Changes the challenge period for future rounds. |
| `getParticipant(roundId, user)` (view) | Returns one participant's record. |

## Key events

- `RoundOpened(roundId, challengeDeadline)`
- `Joined(roundId, user, outputId, amount)`
- `RoundFinalised(roundId, totalAmount, participantCount)`
- `Claimed(roundId, user, amount)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"no round"`, `"finalised"`, `"window closed"`, `"zero amount"`, `"output already used"`, `"already joined"`, `"already finalised"`, `"window open"`, `"not finalised"`, `"not a participant"`, `"already claimed"`) rather than custom errors.

## Inputs / outputs

- **In:** an output id and an amount to join a round with.
- **Out:** a round id; a claim record. Note: this contract **records the claim on-chain only** — the code says funds are released by the vault in a real deployment.

## Links to other contracts

- **12 — UTXO (`XgoPlasmaUTXO`)** — the `outputId` a user joins with is a UTXO tracked there.
- **07 — Exit Game / 22 — Exit** — the single-user version of this: one exit at a time, with its own challenge. Mass exit is the group version.
- **25 — Vault (`XgoPlasmaVault`)** — the contract the code points to for actually releasing the funds behind a mass-exit claim.
- **11 — Emergency (`XgoPlasmaEmergency`)** — the other escape route: mass exit is orderly and group-based, emergency withdrawal is a paused-system shortcut.
