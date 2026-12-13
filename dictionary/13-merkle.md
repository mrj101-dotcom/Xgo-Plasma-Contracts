# 13 — Merkle (XgoPlasmaMerkle)

- **Contract:** `XgoPlasmaMerkle`
- **File:** `contracts/13-XgoPlasmaMerkle.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No OMG Network code copied.

## Purpose in plain English

A pure **Merkle proof verification** helper, as used by plasma exits and challenges: prove that a transaction (a **leaf**) belongs to a block whose **root** was committed on-chain. No state is stored — every function is `pure` / `view` — so it costs no gas when called off-chain.

## Key terms defined

- **Merkle tree** — a tree of hashes: leaves at the bottom, each parent the hash of two children, one **root** at the top.
- **Leaf** — the hash of one item, e.g. `keccak256(owner, amount, outputId)` for a UTXO.
- **Proof** — the sibling hashes on the path from a leaf up to the root, in order.
- **Root** — the single hash at the top of the tree; it is what gets committed on-chain.
- **Sorted pair** — the two child hashes are ordered (smaller first) before hashing, so a proof works regardless of left/right order.

## Key functions

| Function | What it does |
|---|---|
| `verify(leaf, proof, root)` (pure) | Returns true when hashing the leaf up through the proof reconstructs the root. |
| `leafHash(ownerAddr, amount, outputId)` (pure) | Hashes a leaf from its parts, matching how leaves are built elsewhere in the suite (owner, amount, output id). |
| `parentHash(left, right)` (pure) | Computes the parent hash of two children (sorted pair). |
| `verifySingle(leaf, sibling, root)` (pure) | Convenience check: does this leaf belong to this root with a single-sibling proof (a 2-leaf tree)? |

## Key events / errors

None — this contract stores no state and emits no events. It has no custom errors.

## Inputs / outputs

- **In:** a leaf hash, a proof (array of sibling hashes), a root hash.
- **Out:** `true` / `false` — the proof is valid or it is not.

## Links to other contracts

- **02 — Checkpoint / 08 — State** — the `root` a proof is checked against is the state root committed there.
- **12 — UTXO (`XgoPlasmaUTXO`)** — `leafHash(owner, amount, outputId)` is built from a UTXO's fields.
- **03 — Fraud Proof / 23 — Challenge** — a Merkle proof is the kind of evidence a fraud proof or a challenge can carry: "this transaction really is in that block".
- **07 — Exit Game / 22 — Exit** — an exit is proven by showing the output's transaction is in a finalised block, using a Merkle proof checked here.
