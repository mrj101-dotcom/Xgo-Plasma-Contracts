# 06 — Registry (XgoPlasmaRegistry)

- **Contract:** `XgoPlasmaRegistry`
- **File:** `contracts/06-XgoPlasmaRegistry.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

One place to look up every contract in the plasma suite — its **name, version and address** — so other contracts and front-ends can find the current deposit, exit, vault, checkpoint and bridge contracts without hard-coding addresses.

## Key terms defined

- **Entry** — one registry record: `name`, `version`, `contractAddress`, `active`, `registeredAt`.
- **Active** — whether the entry is the current live contract for that name. Deactivated entries stay listed but are marked inactive.

## Key functions

| Function | What it does |
|---|---|
| `registerContract(name, version, contractAddress)` | Owner only. Adds a new contract (name must be non-empty, address non-zero). If the name is new it is added to the names list. |
| `updateContract(name, version, contractAddress)` | Owner only. Updates an already-registered contract's version/address and re-activates it. |
| `deactivateContract(name)` | Owner only. Marks a registered contract inactive. |
| `getContract(name)` (view) | Returns the full `Entry` for a name. |
| `lookup(name)` (view) | Returns `(contractAddress, version, active)` for a name. |
| `listNames()` (view) | Returns all registered names. |
| `transferOwnership(newOwner)` | Owner only. Transfers ownership of the registry. |

## Key events

- `ContractRegistered(name, version, contractAddress)`
- `ContractUpdated(name, version, contractAddress)`
- `ContractDeactivated(name)`
- `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

This contract uses `require` with text messages (`"not owner"`, `"zero address"`, `"empty name"`, `"not registered"`) rather than custom errors.

## Inputs / outputs

- **In:** a contract name, a version string, and a contract address.
- **Out:** the address (and version / active flag) for a name.

## Links to other contracts

- Every other contract in this suite (01–15 and 21–25) can be registered here by name, so front-ends and other contracts look them up in one place instead of hard-coding addresses.
- **05 — Operator (`XgoPlasmaOperator`)** is the registry of *people* (operators); this is the registry of *contracts*.
