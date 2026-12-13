# 07 — Exit Game (XgoPlasmaExitGame)

- **Contract:** `XgoPlasmaExitGame`
- **File:** `contracts/07-XgoPlasmaExitGame.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

The **exit game** is the rules for leaving the child chain. You start an exit by posting a **bond** and naming the output you want to withdraw. Anyone may **challenge** it with a reason during the challenge period. The operator rules on the challenge: if the exit was fraudulent it is cancelled and the bond goes to the challenger; if the challenge was wrong, the exit goes back to pending. An unchallenged exit **finalises** after the window and the bond is refunded.

## Key terms defined

- **Exit** — a request to withdraw funds from the child chain back to the root chain.
- **Exit bond** — ETH posted with an exit (default **0.01 ether**). Refunded on finalisation, forfeited to the challenger if the exit is proven fraudulent.
- **Challenge period** — the window for challenging an exit. Default: **7 days**.
- **Exit status** — `None`, `Pending`, `Challenged`, `Finalised`, `Cancelled`.
- **Output id** — the `bytes32` identifier of the child-chain output being exited (see 12 — UTXO).

## Key functions

| Function | What it does |
|---|---|
| `startExit(outputId, amount)` (payable) | Start an exit. Must send at least the exit bond and a non-zero amount. Returns the exit id. |
| `challengeExit(exitId, reason)` | Anyone may challenge a Pending exit before its deadline, with a non-empty reason. Status becomes Challenged. |
| `resolveChallenge(exitId, valid, reason)` | Operator only. Valid = exit was fraudulent: it is cancelled and the bond goes to the challenger. Invalid = exit returns to Pending with its original deadline. |
| `finaliseExit(exitId)` | Anyone may call once a Pending exit is past its challenge deadline. Marks it Finalised and refunds the bond to the requester. |
| `setOperator(newOperator)` / `setParameters(newChallengePeriod, newExitBond)` | Owner only. Changes the ruling operator, and the challenge period / bond. |
| `getExit(exitId)` (view) | Returns the full exit record. |

## Key events

- `ExitStarted(exitId, requester, outputId, amount)`
- `ExitChallenged(exitId, challenger, reason)`
- `ExitFinalised(exitId, requester, amount)`
- `ExitCancelled(exitId, challenger, reason)`
- `OperatorSet(operator)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"not operator"`, `"bond required"`, `"zero amount"`, `"not pending"`, `"window closed"`, `"empty reason"`, `"not challenged"`, `"bond transfer failed"`, `"window open"`, `"bond refund failed"`, `"zero address"`) rather than custom errors.

## Inputs / outputs

- **In:** an output id, an amount, an exit bond in ETH, a challenge reason.
- **Out:** an exit id; the bond refunded to the requester on finalisation, or paid to the challenger on a valid challenge.

## Links to other contracts

- **22 — Exit (`XgoPlasmaExit`)** is the library's version of the same flow (bond + challenge period + finalise), wired to the challenge contract and the vault instead of an operator ruling directly.
- **23 — Challenge (`XgoPlasmaChallenge`)** challenges exits in the library set; here the challenge and ruling live in this one contract.
- **01 — Bond (`XgoPlasmaBond`)** — the same bond idea, generalised: money staked so bad behaviour costs something.
- **15 — Watcher (`XgoPlasmaWatcher`)** — watchers flag exits they believe are invalid, which is how a challenge usually starts.
- **12 — UTXO (`XgoPlasmaUTXO`)** — the `outputId` being exited is a UTXO tracked there.
- **25 — Vault (`XgoPlasmaVault`)** — in a real deployment the vault releases the actual funds for a finalised exit; this contract only runs the game (status + bond).
