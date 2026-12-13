# 09 — Fee (XgoPlasmaFee)

- **Contract:** `XgoPlasmaFee`
- **File:** `contracts/09-XgoPlasmaFee.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

Collects **fees** paid in ETH and lets the owner distribute them to operators **by share**. The owner sets each operator's share, opens a **distribution round** (which freezes the total to be shared), and each operator claims their share of that round. Shares can only be changed before a round opens, so a round is fixed once it starts.

## Key terms defined

- **Share** — an operator's cut, in **basis points** out of 10,000 (so 2,500 = 25%). All shares together must not exceed 10,000.
- **Round** — one distribution: `openRound()` snapshots the contract's balance as `roundTotal`, and operators claim from that round only.
- **Claimable** — what an operator is still owed from the current round: `(roundTotal × share) / 10000 − already claimed`.

## Key functions

| Function | What it does |
|---|---|
| `receive()` | Accepts plain ETH payments and logs them as a fee. |
| `payFee(note)` (payable) | Pay a fee with a text note. The fee must be non-zero. |
| `addOperator(operator, share)` | Owner only. Adds (or updates) an operator's share. Total shares must stay ≤ 10,000. |
| `removeOperator(operator)` | Owner only. Removes an operator from the active set and frees their share. |
| `openRound()` | Owner only. Starts a new round, snapshotting the current balance as `roundTotal`. Requires a non-zero balance. |
| `claimFee(round)` | An operator claims their share of the current round. Only the current round can be claimed, and only once per amount owed. |
| `claimable(round, operator)` (view) | How much an operator can still claim from a round. Returns 0 for other rounds or inactive operators. |
| `listOperators()` (view) | Returns all operator addresses ever added. |

## Key events

- `FeeReceived(payer, amount, note)`
- `OperatorAdded(operator, share)` · `OperatorRemoved(operator)`
- `RoundOpened(round, total)`
- `FeeClaimed(round, operator, amount)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"zero fee"`, `"zero address"`, `"bad share"`, `"not active"`, `"no fees"`, `"not current round"`, `"nothing to claim"`, `"transfer failed"`) rather than custom errors.

## Inputs / outputs

- **In:** ETH fees; operator addresses and shares in basis points.
- **Out:** ETH paid to operators when they claim their round share.

## Links to other contracts

- **05 — Operator (`XgoPlasmaOperator`)** — the operators who earn fees are the ones registered there.
- **01 — Bond (`XgoPlasmaBond`)** — bonds are a separate pot of staked money; fees are the operators' *income*, bonds are their *collateral*.
- **06 — Registry (`XgoPlasmaRegistry`)** — the fee contract's address can be recorded there so front-ends find it.
