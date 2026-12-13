# 22 — Exit (XgoPlasmaExit)

- **Contract:** `XgoPlasmaExit`
- **File:** `contracts/22-XgoPlasmaExit.sol` (in the smart-contracts library, `~/workspace/smart-contracts-for-sale/contracts/`)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

Request a **withdrawal (exit)** from the plasma child chain back to the root chain. An exit posts a **bond**, waits out a **challenge period** (default 7 days) so anyone can challenge a fraudulent exit, and can only be **finalised** after the period if it was not challenged. The vault releases the funds only on a finalised exit.

## Key terms defined

- **Exit** — a request: `requester`, `token` (`address(0)` = ETH), `amount`, `depositId`, `bond`, `requestedAt`, `status`.
- **Challenge period** — the window for challenging. Default: **7 days**. `challengePeriodEnds(exitId)` = `requestedAt + challengePeriod`.
- **Exit bond** — ETH posted with the exit. Default: **0.01 ether**. Refunded on finalisation or on cancellation by the requester; paid to the challenger on a successful challenge (handled via the challenge contract).
- **Exit status** — `Pending`, `Finalised`, `Challenged`, `Cancelled`.
- **Challenge contract** — the `XgoPlasmaChallenge` contract (23) that is allowed to mark an exit challenged or clear a challenge.

## Key functions

| Function | What it does |
|---|---|
| `requestExit(token, amount, depositId)` (payable) | Start an exit. Amount must be non-zero, bond at least the exit bond. Returns the exit id (ids start at 1). |
| `finaliseExit(exitId)` | Requester or owner only, after the challenge period, while Pending. Marks it Finalised and refunds the bond to the requester. |
| `cancelExit(exitId)` | Requester only, while Pending. Cancels the exit and refunds the bond. |
| `markChallenged(exitId)` | Only the challenge contract. Marks a Pending exit Challenged. |
| `clearChallenge(exitId)` | Only the challenge contract. Returns a Challenged exit to Pending (challenge failed / resolved in the exit's favour). |
| `challengePeriodEnds(exitId)` / `canFinalise(exitId)` (view) | When the challenge window ends, and whether the exit can be finalised now. |
| `setChallengeContract(_challengeContract)` / `setChallengePeriod(_period)` / `setExitBond(_bond)` | Owner only. Wires up the challenge contract and changes the period / bond. |
| `getExit(exitId)` (view) | Returns the full exit record. Reverts for an unknown exit. |

## Key events

- `ExitRequested(exitId, requester, token, amount, depositId, requestedAt)`
- `ExitFinalised(exitId, requester, amount)`
- `ExitChallenged(exitId, challenger)`
- `ExitCancelled(exitId, reason)`
- `ChallengeContractSet(challengeContract)` · `ChallengePeriodSet(challengePeriod)` · `ExitBondSet(exitBond)`

## Key errors

This contract uses `require` with text messages (`"Not owner"`, `"Not challenge contract"`, `"Zero address"`, `"Zero period"`, `"Zero amount"`, `"Bond too low"`, `"Not pending"`, `"Challenge period not over"`, `"Not requester or owner"`, `"Bond refund failed"`, `"Not requester"`, `"Unknown exit"`) rather than custom errors.

## Inputs / outputs

- **In:** a token, an amount, a deposit id, an exit bond in ETH.
- **Out:** an exit id; the bond refunded on finalisation / cancellation. Note: this contract does **not** release the withdrawn funds itself — "the vault must be told separately (see XgoPlasmaVault) to release funds."

## Links to other contracts

- **07 — Exit Game (`XgoPlasmaExitGame`)** is the separate suite's version: same bond + challenge + finalise flow, but the operator rules on challenges directly instead of a separate challenge contract.
- **23 — Challenge (`XgoPlasmaChallenge`)** — the only contract allowed to mark this exit challenged or clear a challenge.
- **25 — Vault (`XgoPlasmaVault`)** — releases the funds for a finalised exit, and only for a finalised exit (status 1).
- **21 — Deposit (`XgoPlasmaDeposit`)** — the exit names the `depositId` it is withdrawing.
- **12 — UTXO (`XgoPlasmaUTXO`)** — the same "one specific chunk of funds, exited once" idea, tracked as outputs there.
