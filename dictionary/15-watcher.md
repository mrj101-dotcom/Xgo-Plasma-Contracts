# 15 — Watcher (XgoPlasmaWatcher)

- **Contract:** `XgoPlasmaWatcher`
- **File:** `contracts/15-XgoPlasmaWatcher.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

A **watchtower** registry. Watchers sign up (with a small bond), watch exits on behalf of users, and **flag** exits they believe are invalid. A flagged exit is recorded on-chain so the exit game or challenge contract can act on it. Watchers can be removed by the owner, and their bond is returned when they are removed.

## Key terms defined

- **Watcher / watchtower** — someone who monitors the chain (especially exits) on behalf of users who are offline.
- **Watcher bond** — ETH a watcher stakes when registering. Default: **0.01 ether**.
- **Flag** — a record that a watcher believes an exit is invalid: `exitId`, watcher, `reason`, when raised, and whether it was `resolved` / `upheld`.
- **Flag** vs **challenge** — a flag is a warning recorded on-chain; a challenge (07 / 23) is the formal action that can cancel an exit.

## Key functions

| Function | What it does |
|---|---|
| `registerWatcher()` (payable) | Register as a watcher. Must send at least the watcher bond, and must not already be registered. |
| `removeWatcher(watcher)` | Owner only. Deactivates a watcher and returns their bond. |
| `flagExit(exitId, reason)` | Active watcher only, with a non-empty reason. Records a flag against an exit and counts it on the watcher. Returns the flag id. |
| `resolveFlag(flagId, upheld)` | Owner only. Marks a flag resolved, and whether it was upheld. |
| `isWatcher(account)` (view) | True if the account is an active watcher. |
| `listWatchers()` (view) | Returns all watcher addresses ever registered. |
| `setWatcherBond(newBond)` | Owner only. Changes the bond required to register. |

## Key events

- `WatcherRegistered(watcher, bond)` · `WatcherRemoved(watcher)`
- `ExitFlagged(flagId, exitId, watcher, reason)`
- `FlagResolved(flagId, upheld)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"bond required"`, `"already registered"`, `"not active"`, `"bond return failed"`, `"not a watcher"`, `"empty reason"`, `"already resolved"`) rather than custom errors.

## Inputs / outputs

- **In:** a watcher bond in ETH; an exit id and a reason to flag.
- **Out:** a flag id; the bond returned to a removed watcher.

## Links to other contracts

- **07 — Exit Game / 22 — Exit** — the exits being watched and flagged live there; a flag is the signal that an exit should be challenged.
- **23 — Challenge (`XgoPlasmaChallenge`)** — a watcher who spots a bad exit can open a formal challenge there (with a proof hash and a bond).
- **03 — Fraud Proof (`XgoPlasmaFraudProof`)** — a watcher who spots a bad checkpoint can submit a fraud proof there.
- **01 — Bond (`XgoPlasmaBond`)** — the same idea as the watcher bond: stake money so that bad behaviour costs something.
