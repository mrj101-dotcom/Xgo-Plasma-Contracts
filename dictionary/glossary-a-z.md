# Plasma Glossary A–Z

Plain-English definitions for beginners. Every term here is used in the Xgo plasma contracts (see the per-contract files in this folder). All contracts are original Xgo code, **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds.

## A

- **Active (operator / watcher / contract)** — currently in service. A removed operator or watcher, or a deactivated registry entry, stays readable but is marked inactive.
- **Amount** — how much of a token or ETH a deposit, exit, output or fee payment is for.

## B

- **Basis points** — how shares are measured in the fee contract: 10,000 basis points = 100%. So 2,500 basis points = 25%.
- **Block** — one batch of child-chain transactions, identified by a block number and a block hash.
- **Block hash** — the hash identifying one child-chain block (see 24 — Child Chain).
- **Bond** — money staked as a security deposit so bad behaviour costs something. Bonds appear in 01 — Bond (operator / challenger bonds), 07 — Exit Game and 22 — Exit (exit bonds), 23 — Challenge (challenge bonds) and 15 — Watcher (watcher bonds). A bond is refunded when you behave, forfeited or slashed when you do not.
- **Bridge** — see **Token Bridge**.

## C

- **Challenge** — formally objecting to an exit (07 — Exit Game, 23 — Challenge) or to a checkpoint (03 — Fraud Proof). A challenge says "this is wrong, here is why", and someone rules on it.
- **Challenge period / challenge window** — the time after an exit or a checkpoint is posted during which anyone may challenge it. Default in most contracts: **7 days**. After it passes unchallenged, the exit finalises or the checkpoint finalises.
- **Challenger** — the person who challenges an exit. They post a bond, and win it (plus a reward) if they are right, lose it if they are wrong.
- **Checkpoint** — a state root posted on the root chain covering a range of child-chain blocks (02 — Checkpoint). It finalises if nobody proves it wrong in the challenge window.
- **Child chain** — the plasma chain itself: the faster, smaller chain where everyday transactions happen (24 — Child Chain). It is secured by the root chain, not by itself.
- **Claim** — in a mass exit, a participant collecting their amount after the round finalises (14 — Mass Exit); in the fee contract, an operator collecting their share of a round (09 — Fee). Each claim can only happen once.
- **Claimable** — what an operator is still owed from the current fee round (09 — Fee).

## D

- **Deposit** — putting ETH or tokens into the plasma system on the root chain (21 — Deposit, 04 — Token Bridge). The deposit id is the receipt the exit later uses.
- **Deposit id** — the receipt number for a deposit (21 — Deposit, ids start at 1).
- **Dispute** — flagging a block or a state root as possibly wrong (24 — Child Chain, 08 — State). A disputed item cannot finalise until the dispute is resolved.
- **Double-spend** — spending the same funds twice. The UTXO contract (12) prevents it on-chain: only an `Unspent` output can be spent.

## E

- **Emergency exit / emergency withdrawal** — the shortcut out when the system is paused: a user withdraws their recorded balance directly (11 — Emergency). Different from a normal exit and from a mass exit.
- **Emergency balance** — an ETH amount recorded for a user by the owner, withdrawable only while the system is paused (11 — Emergency).
- **Escape hatch** — the emergency mechanism (11 — Emergency): pause the system and let users withdraw.
- **Event** — a log a contract emits when something happens (e.g. `ExitStarted`, `CheckpointFinalised`). Events are how front-ends and watchers find out what happened.
- **Exit** — withdrawing funds from the child chain back to the root chain (07 — Exit Game, 22 — Exit). An exit posts a bond, waits out a challenge period, then finalises — and only then does the vault release the money.
- **Exit bond** — ETH posted with an exit (default 0.01 ether). Refunded on finalisation, forfeited on a proven-fraudulent exit.
- **Exit game** — the full rules for exits: start, challenge, rule, finalise or cancel (07 — Exit Game).

## F

- **Fee** — money paid to operators for running the chain, collected and shared out by share (09 — Fee).
- **Finalise / finalised** — the point where a checkpoint, exit, state root or mass-exit round can no longer be challenged: its challenge window or finality delay has passed and it is accepted.
- **Finality delay** — how long after a state root is committed before it can finalise (08 — State). Default: 7 days.
- **Flag** — a watcher's on-chain warning that an exit looks invalid (15 — Watcher). A flag is a warning, not a challenge — the challenge is the formal action that can cancel the exit.
- **Fraud proof** — evidence that a checkpoint is wrong: a proof hash plus a note (03 — Fraud Proof). If the verifier rules it valid, the checkpoint is rejected.
- **Front-end** — a website or app that talks to the contracts. The registry (06) exists so front-ends can find the current contract addresses in one place.

## G

- **Governance** — how the group decides the plasma system's rules, instead of one owner deciding alone (10 — Governance): members propose a parameter change, vote, and a passed proposal is executed.
- **Guardian** — a second address (besides the owner) allowed to pause the system in an emergency (11 — Emergency). A guardian can pause but cannot unpause.
- **Gas** — the cost of running a transaction. The Merkle contract (13) is pure, so calling it off-chain costs no gas.

## H

- **Hash** — a short fingerprint of some data. Change the data and the hash changes. Block hashes, state roots, leaf hashes and proof hashes are all hashes.

## I

- **Interface** — the list of functions one contract expects another contract to have (for example `ICheckpoint` in 03, `IPlasmaExitMinimal` in 23, `IPlasmaExitForVault` in 25). It is how contracts talk to each other.

## L

- **Leaf** — one item's hash at the bottom of a Merkle tree, e.g. `keccak256(owner, amount, outputId)` for a UTXO (13 — Merkle).
- **Lock / locked** — tokens held by the bridge (04) so they cannot be spent on both chains at once; or a bond held until its lock period passes (01).
- **Lock period** — how long a bond must stay locked before it can be withdrawn (01 — Bond). Default: 7 days.

## M

- **Mass exit** — many users exiting together in one round instead of one exit each (14 — Mass Exit). Used when the operator goes offline.
- **Member** — an address allowed to propose and vote in governance (10 — Governance).
- **Merkle proof** — the sibling hashes on the path from a leaf up to the root, proving the leaf belongs to the block (13 — Merkle).
- **Merkle root** — the single hash at the top of a Merkle tree. It is what gets committed on-chain (02 — Checkpoint, 08 — State).
- **Merkle tree** — a tree of hashes: leaves at the bottom, each parent the hash of two children, one root at the top (13 — Merkle).
- **Minimum bond** — the smallest bond accepted (01 — Bond). Default: 0.01 ether.

## O

- **Off-chain** — happening outside the blockchain (for example, the child chain crediting locked tokens, or a verifier checking a fraud proof). The contracts record the result on-chain.
- **On-chain** — recorded on the blockchain, in a contract.
- **Operator** — the party that runs the child chain: it submits blocks, checkpoints and releases (05 — Operator). Operators are registered with a signing key, can be removed, and stake bonds.
- **Output** — see **UTXO**.
- **Output id** — the `bytes32` identifier of a UTXO (12 — UTXO), made by hashing the owner, amount, token, timestamp and output count.

## P

- **Parent hash** — the hash of two child hashes in a Merkle tree (13 — Merkle).
- **Participant** — one user in a mass-exit round, with their output id, amount and whether they have claimed (14 — Mass Exit).
- **Pause / paused** — the emergency state (11 — Emergency, 25 — Vault). While paused, normal releases stop and emergency withdrawals open (11), or releases stop entirely (25).
- **Pending** — waiting: a checkpoint or exit that is inside its challenge window and has not been decided yet.
- **Plasma** — a scaling design: a child chain does the everyday transactions, and the root chain (the main chain) secures it by holding the funds and settling disputes.
- **Plasma chain** — see **Child chain**.
- **Proof** — evidence. A fraud proof (03) proves a checkpoint is wrong; a Merkle proof (13) proves a transaction is in a block; a challenge carries a proof hash (23).
- **Proof hash** — a hash of the proof itself, posted on-chain so the proof can be referred to without storing all of it (03, 23).
- **Proposal** — a named parameter change put to a governance vote (10 — Governance).
- **Proposer** — the member who created a proposal (10 — Governance).

## Q

- **Quorum** — the minimum total votes needed for a governance decision (10 — Governance). Default: 3.

## R

- **Registry** — the suite-wide address book: contract names, versions and addresses in one place (06 — Registry). Not to be confused with the operator registry (05), which lists people.
- **Reject / rejected** — a checkpoint proven wrong (02, 03) or a governance proposal that failed to pass (10).
- **Release** — paying locked or vaulted funds back out: the bridge releases on operator confirmation (04); the vault releases only on a finalised exit (25).
- **Resolve** — ruling on a challenge, dispute, fraud proof or flag: deciding whether it was valid (03, 07, 23, 24, 15).
- **Root chain** — the main blockchain where funds are locked and disputes are settled. The child chain reports to it.
- **Round** — one fee distribution (09 — Fee) or one mass exit (14 — Mass Exit). A round opens, people join or claim, and it finalises.
- **Royalties** — not used in this suite. (If you see the word elsewhere, it belongs to the NFT contracts, not plasma.)

## S

- **Share** — an operator's cut of the fees, in basis points out of 10,000 (09 — Fee).
- **Signing key** — a `bytes32` hash / identifier of an operator's signing key (05 — Operator). It can be rotated if compromised.
- **Slash / slashed** — taking a bond as a penalty for bad behaviour (01 — Bond; a challenger's bond is slashed to the exit requester if their challenge is invalid, 23 — Challenge).
- **Slasher** — the one authorised contract allowed to slash bonds (01 — Bond).
- **Spent** — a UTXO that has already been spent, and so cannot be spent again (12 — UTXO).
- **State root** — a single hash summarising the whole child-chain state for a block or a range of blocks (02 — Checkpoint, 08 — State).
- **Status** — where something stands: a checkpoint is Pending / Finalised / Rejected (02); an exit is Pending / Finalised / Challenged / Cancelled (07, 22); a UTXO is None / Unspent / Spent / Exited (12); a proposal is Active / Passed / Rejected / Executed (10).

## T

- **Token** — in the bridge and deposit contracts, `address(0)` means ETH and any other address is an ERC20 token; in the UTXO contract, `bytes32(0)` means ETH and any other value is a token identifier.
- **Token bridge** — the contract that locks tokens on the root chain and releases them back after an exit (04 — Token Bridge).
- **Total shares** — the sum of all operators' fee shares, which must not exceed 10,000 basis points (09 — Fee).

## U

- **Unspent** — a UTXO that has not been spent yet, and so can be spent or exited (12 — UTXO).
- **UTXO (unspent transaction output)** — a chunk of funds owned by one address. You spend it whole, and spending creates a new UTXO for the recipient (12 — UTXO).

## V

- **Validator** — in plasma generally, someone who checks the child chain's work. In this suite that job is split between watchers (15), fraud-proof submitters (03) and challengers (23).
- **Vault** — the contract that holds deposited funds and releases them only on a finalised exit (25 — Vault).
- **Verifier** — the address allowed to rule on fraud proofs (03 — Fraud Proof). Defaults to the owner.
- **Vote** — one member's for / against on a governance proposal (10 — Governance). One vote per member per proposal.
- **Voting period** — how long governance voting stays open (10 — Governance). Default: 3 days.

## W

- **Watcher / watchtower** — someone who monitors the chain (especially exits) on behalf of users who are offline, and flags exits that look invalid (15 — Watcher).
- **Withdraw** — taking money out: withdrawing a bond after its lock period (01), or an emergency withdrawal while paused (11).
