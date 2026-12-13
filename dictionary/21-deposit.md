# 21 — Deposit (XgoPlasmaDeposit)

- **Contract:** `XgoPlasmaDeposit`
- **File:** `contracts/21-XgoPlasmaDeposit.sol` (in the smart-contracts library, `~/workspace/smart-contracts-for-sale/contracts/`)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

The **entry point** to the plasma system on the root chain. Record deposits of ETH or ERC20 tokens. Funds locked here are later spent on the child chain and withdrawn via an exit. Each deposit gets an **id** — the receipt the child chain and the exit use.

## Key terms defined

- **Deposit** — a record: `depositor`, `token` (`address(0)` = ETH), `amount`, `blockNumber`, `timestamp`, `exitStarted`.
- **Deposit id** — the receipt number for a deposit. Ids start at **1** (`nextDepositId = 1`).
- **Exit started** — a flag set when an exit begins for this deposit, so the same deposit cannot be exited twice.

## Key functions

| Function | What it does |
|---|---|
| `depositEth()` (payable) | Deposit ETH. Amount must be non-zero. Returns the deposit id and adds to `totalEthDeposited`. |
| `depositToken(token, amount)` | Deposit an ERC20 token (caller must approve this contract first; `address(0)` is rejected — use `depositEth` for ETH). Returns the deposit id and adds to `totalTokenDeposited[token]`. |
| `markExitStarted(depositId)` | Operator (or owner) only. Marks a known deposit as exit-started. Reverts for an unknown deposit or one already marked. |
| `setOperator(_operator)` | Owner only. Changes the operator. |
| `getDeposit(depositId)` (view) | Returns the full deposit record. Reverts for an unknown deposit. |

## Key events

- `DepositMade(depositId, depositor, token, amount, blockNumber)`
- `OperatorChanged(oldOperator, newOperator)`
- `DepositMarkedExited(depositId)`

## Key errors

This contract uses `require` with text messages (`"Not owner"`, `"Not operator"`, `"Zero address"`, `"Zero amount"`, `"Use depositEth for ETH"`, `"Token transfer failed"`, `"Unknown deposit"`, `"Exit already started"`) rather than custom errors.

## Inputs / outputs

- **In:** ETH, or ERC20 tokens (after approval).
- **Out:** a deposit id; the running totals `totalEthDeposited` and `totalTokenDeposited[token]`.

## Links to other contracts

- **04 — Token Bridge (`XgoPlasmaTokenBridge`)** is the separate suite's version of the same idea: lock tokens on the root chain to move them to the child chain.
- **22 — Exit (`XgoPlasmaExit`)** — an exit names the `depositId` it is withdrawing, and the deposit's `exitStarted` flag stops double exits.
- **25 — Vault (`XgoPlasmaVault`)** — "deposits arrive here from the deposit contract": the vault is where deposited funds are held and released from.
- **24 — Child Chain (`XgoPlasmaChildChain`)** — the chain where deposited funds are spent, after the deposit lands here.
