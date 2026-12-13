# 11 — Emergency (XgoPlasmaEmergency)

- **Contract:** `XgoPlasmaEmergency`
- **File:** `contracts/11-XgoPlasmaEmergency.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

The **escape hatch** for the plasma suite. The owner (or a **guardian**) can **pause** the system in an emergency, and users can then trigger a plain **emergency withdrawal** of their recorded ETH balance. Pausing is time-limited: it auto-expires after the pause duration, so the system cannot be frozen forever by one call.

## Key terms defined

- **Guardian** — a second address (besides the owner) allowed to pause, but not to unpause.
- **Paused** — the emergency state. `isPaused()` is true only while `paused` is set **and** the pause duration has not yet expired.
- **Pause duration** — how long a pause lasts before it auto-expires. Default: **30 days**.
- **Emergency balance** — an ETH amount recorded for a user by the owner, which that user may withdraw while paused.

## Key functions

| Function | What it does |
|---|---|
| `pause(reason)` | Owner or guardian. Pauses the system (reverts if already paused) and records the reason. |
| `unpause()` | Owner only. Unpauses the system. |
| `isPaused()` (view) | True while paused and within the pause duration. |
| `recordEmergencyBalance(user, amount)` | Owner only. Records how much ETH a user may emergency-withdraw. The user must not already have withdrawn. |
| `emergencyWithdraw()` | While paused, a user withdraws their recorded balance — once only. Sets their balance to zero and marks them withdrawn. |
| `setGuardian(newGuardian)` / `setPauseDuration(newDuration)` | Owner only. Changes the guardian and the pause duration. |
| `receive()` | Accepts ETH so the contract holds the funds it may need to pay out. |

## Key events

- `Paused(by, reason)` · `Unpaused(by)`
- `EmergencyBalanceRecorded(user, amount)`
- `EmergencyWithdrawn(user, amount)`
- `GuardianSet(guardian)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"not owner/guardian"`, `"already paused"`, `"not paused"`, `"zero address"`, `"already withdrawn"`, `"no balance"`, `"transfer failed"`) rather than custom errors.

## Inputs / outputs

- **In:** ETH sent to the contract; a pause reason; recorded emergency balances.
- **Out:** ETH paid to users who emergency-withdraw while paused.

## Links to other contracts

- **14 — Mass Exit (`XgoPlasmaMassExit`)** is the *orderly* group escape when the operator goes offline; this is the *emergency* escape when something is actively wrong.
- **07 — Exit Game / 22 — Exit** — the normal way out. Emergency withdrawal is the shortcut used only while paused.
- **25 — Vault (`XgoPlasmaVault`)** also has a pause (`setPaused`), but only the owner can set it and it stops releases; this contract's pause opens a different path (direct user withdrawal).
