# 25 — Vault (XgoPlasmaVault)

- **Contract:** `XgoPlasmaVault`
- **File:** `contracts/25-XgoPlasmaVault.sol` (in the smart-contracts library, `~/workspace/smart-contracts-for-sale/contracts/`)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

Holds deposited funds (ETH / ERC20) for a plasma system and **releases them only on a valid, finalised exit**. Only the authorised **exit contract** (`XgoPlasmaExit`) can trigger a release, and only the owner can change that address or pause releases. Deposits arrive here from the deposit contract; the vault never releases funds on its own say-so.

## Key terms defined

- **Vault** — the contract that holds the money.
- **Finalised exit** — an exit whose challenge period has passed unchallenged. In `XgoPlasmaExit` the status value **1 = Finalised**, and the vault checks exactly that.
- **Exit released** — `exitReleased[exitId]` stops the same exit being paid out twice.
- **Paused** — when set, no releases happen at all.

## Key functions

| Function | What it does |
|---|---|
| `releaseExit(exitId)` | Only the exit contract, when not paused. Reads the exit from the exit contract (via `IPlasmaExitForVault.getExit`), requires status 1 (Finalised), a non-zero requester and amount, and that it has not already been released. Pays the requester in ETH or ERC20. |
| `receive()` | Accepts ETH (e.g. forwarded from the deposit contract) and logs it. |
| `recoverToDepositContract(token, amount)` | Owner only. Recovers funds **only to the deposit contract address, never to an arbitrary address** — a safety limit for this educational vault. |
| `setExitContract(_exitContract)` / `setDepositContract(_depositContract)` | Owner only. Changes which exit contract may release, and which deposit contract funds return to. |
| `setPaused(_paused)` | Owner only. Pauses / unpauses releases. |
| `ethBalance()` / `tokenBalance(token)` (view) | How much ETH / of one token the vault holds. |

## Key events

- `FundsReceived(from, token, amount)`
- `FundsReleased(exitId, to, token, amount)` (also emitted by `recoverToDepositContract`, with exit id 0)
- `ExitContractSet(exitContract)` · `DepositContractSet(depositContract)` · `Paused(paused)`

## Key errors

This contract uses `require` with text messages (`"Not owner"`, `"Not exit contract"`, `"Paused"`, `"Zero address"`, `"No deposit contract"`, `"Exit already released"`, `"Exit not finalised"`, `"Bad exit"`, `"Insufficient ETH"`, `"ETH release failed"`, `"Insufficient tokens"`, `"Token release failed"`, `"ETH recovery failed"`, `"Token recovery failed"`) rather than custom errors.

## Inputs / outputs

- **In:** ETH / ERC20 deposits; an exit id to release.
- **Out:** the exit amount, paid to the exit requester — once per exit id, only for a finalised exit. `released[token]` tracks total released per token.

## Links to other contracts

- **22 — Exit (`XgoPlasmaExit`)** — the only contract that may call `releaseExit()`, through the `IPlasmaExitForVault` interface (`getExit`). The vault checks the exit's status there.
- **21 — Deposit (`XgoPlasmaDeposit`)** — deposits arrive here from the deposit contract; recovered funds go back to the deposit contract.
- **04 — Token Bridge (`XgoPlasmaTokenBridge`)** — the other place locked funds sit: the bridge releases on *operator confirmation*, the vault releases on a *finalised exit*.
- **14 — Mass Exit (`XgoPlasmaMassExit`)** — its code says funds for a mass-exit claim "are released by the vault in a real deployment" — this is that vault.
- **11 — Emergency (`XgoPlasmaEmergency`)** — also has a pause, but it opens a direct user withdrawal; this vault's pause stops releases entirely.
