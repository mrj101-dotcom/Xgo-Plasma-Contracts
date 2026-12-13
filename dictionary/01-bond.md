# 01 — Bond (XgoPlasmaBond)

- **Contract:** `XgoPlasmaBond`
- **File:** `contracts/01-XgoPlasmaBond.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

Operators and challengers stake money (a **bond**) as a promise to behave. If they misbehave, an authorised contract can **slash** (take) the bond. If they behave, they can withdraw it after a lock period.

## Key terms defined

- **Bond** — money staked as a security deposit. In this contract it is ETH.
- **Slasher** — the one authorised contract (for example the challenge contract) allowed to slash bonds.
- **Lock period** — how long a bond must stay locked before it can be withdrawn. Default: **7 days**.
- **Minimum bond** — the smallest bond accepted. Default: **0.01 ether**.

## Key functions

| Function | What it does |
|---|---|
| `depositBond()` (payable) | Deposit or top up a bond. Must send at least the minimum bond. Sets `lockedUntil` to now + lock period and marks the bond active. |
| `slash(staker, recipient)` | Only the slasher may call this. Takes the staker's whole bond and sends it to `recipient`. |
| `withdrawBond()` | Withdraw your bond after the lock period has passed. Reverts if still locked or no active bond. |
| `setSlasher(_slasher)` | Owner only. Sets the authorised slasher contract. |
| `setOperator(_operator, _isOperator)` | Owner only. Marks an address as an operator (display / gating only). |
| `setParameters(_lockPeriod, _minimumBond)` | Owner only. Changes the lock period and minimum bond. |
| `bondOf(staker)` (view) | Returns `(amount, lockedUntil, active)` for a staker. |

## Key events

- `BondDeposited(staker, amount, lockedUntil)`
- `BondSlashed(staker, amount, recipient)`
- `BondWithdrawn(staker, amount)`
- `SlasherSet(slasher)`
- `OperatorSet(operator, isOperator)`

## Key errors

`NotOwner`, `NotSlasher`, `BondTooSmall`, `NoActiveBond`, `StillLocked`, `AlreadyOperator`

## Inputs / outputs

- **In:** ETH sent with `depositBond()`; staker address, recipient address.
- **Out:** ETH returned on `withdrawBond()`; ETH sent to the recipient on `slash()`.

## Links to other contracts

- **23 — Challenge (`XgoPlasmaChallenge`)** and **07 — Exit Game (`XgoPlasmaExitGame`)** are the natural slashers: a proven-bad challenger or operator loses their bond.
- **15 — Watcher (`XgoPlasmaWatcher`)** also uses bonds (its own watcher bond) for the same reason — skin in the game.
- **05 — Operator (`XgoPlasmaOperator`)** lists who the operators are; this contract holds their money.
