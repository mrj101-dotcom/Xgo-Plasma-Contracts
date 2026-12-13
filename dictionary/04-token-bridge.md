# 04 — Token Bridge (XgoPlasmaTokenBridge)

- **Contract:** `XgoPlasmaTokenBridge`
- **File:** `contracts/04-XgoPlasmaTokenBridge.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

The bridge moves tokens between the **root chain** (the main chain) and the **child chain**. To go in, you **lock** tokens on the root chain — the child chain then credits them there (that child-chain side is the operator's job, off-chain in this design). To come back, the operator confirms a child-chain exit and the bridge **releases** the locked tokens.

## Key terms defined

- **Root chain** — the main blockchain where funds are locked.
- **Child chain** — the plasma chain where locked funds are spent.
- **Lock** — tokens held by this contract so they cannot be spent on both chains at once.
- **Release** — returning locked tokens to a recipient after an exit is confirmed.

## Key functions

| Function | What it does |
|---|---|
| `lockEth()` (payable) | Lock native ETH to move it to the child chain. Returns a deposit id. |
| `lockToken(token, amount)` | Lock ERC20 tokens (caller must approve this contract first). Returns a deposit id. |
| `releaseTokens(depositId, recipient)` | Operator only. Releases the locked tokens of one deposit to `recipient`. Each deposit can be released once only. |
| `setOperator(_operator)` | Owner only. Changes who may confirm releases. |
| `depositCount()` / `getDeposit(depositId)` (view) | Read how many deposits exist, and the details of one. |

## Key events

- `TokensLocked(depositId, token, depositor, amount)`
- `TokensReleased(depositId, token, recipient, amount)`
- `OperatorSet(operator)`

## Key errors

`NotOwner`, `NotOperator`, `ZeroAmount`, `AlreadyReleased`, `TransferFailed`

## Inputs / outputs

- **In:** ETH or ERC20 tokens to lock; a deposit id and recipient to release.
- **Out:** a deposit id; the locked tokens, paid out on release. `lockedByToken[token]` tracks how much of each token is locked.

## Links to other contracts

- **21 — Deposit (`XgoPlasmaDeposit`)** is the library's version of the same idea: it records deposits (ETH / ERC20) with a deposit id that the exit uses.
- **07 — Exit Game / 22 — Exit** — an exit is what proves the right to get locked funds back; the bridge releases them when the operator confirms it.
- **25 — Vault (`XgoPlasmaVault`)** is the other place funds are held: the vault releases on a *finalised exit*, while this bridge releases on *operator confirmation*.
- **05 — Operator (`XgoPlasmaOperator`)** lists the operators; the bridge's `operator` is the one authorised to confirm releases.
