// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoPlasmaMerkle — Merkle proof verification helper for exits and challenges.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made. No OMG Network code copied.
pragma solidity ^0.8.20;

/// @title XgoPlasmaMerkle
/// @notice Pure Merkle proof verification, as used by plasma exits and
/// challenges: prove that a transaction (leaf) belongs to a block whose
/// root was committed on-chain. No state is stored; everything is a
/// view/pure function, so it costs no gas when called off-chain.
contract XgoPlasmaMerkle {
    /// @notice Verify a Merkle proof for a leaf against a root.
    /// @param leaf The leaf hash (e.g. keccak256 of the transaction).
    /// @param proof The sibling hashes from leaf to root, in order.
    /// @param root The committed Merkle root.
    /// @return True when the proof reconstructs the root.
    function verify(bytes32 leaf, bytes32[] memory proof, bytes32 root) external pure returns (bool) {
        return _verify(leaf, proof, root);
    }

    function _verify(bytes32 leaf, bytes32[] memory proof, bytes32 root) internal pure returns (bool) {
        bytes32 computed = leaf;
        for (uint256 i = 0; i < proof.length; i++) {
            bytes32 sibling = proof[i];
            // Sort the pair so the proof works regardless of left/right order.
            if (computed <= sibling) {
                computed = keccak256(abi.encodePacked(computed, sibling));
            } else {
                computed = keccak256(abi.encodePacked(sibling, computed));
            }
        }
        return computed == root;
    }

    /// @notice Hash a leaf from its parts, matching how leaves are built
    /// elsewhere in the suite (owner, amount, output id).
    function leafHash(address ownerAddr, uint256 amount, bytes32 outputId) external pure returns (bytes32) {
        return keccak256(abi.encodePacked(ownerAddr, amount, outputId));
    }

    /// @notice Compute a parent hash from two children (sorted pair).
    function parentHash(bytes32 left, bytes32 right) external pure returns (bytes32) {
        if (left <= right) {
            return keccak256(abi.encodePacked(left, right));
        }
        return keccak256(abi.encodePacked(right, left));
    }

    /// @notice Convenience check: does this leaf belong to this root with
    /// this single-sibling proof (a 2-leaf tree)?
    function verifySingle(bytes32 leaf, bytes32 sibling, bytes32 root) external pure returns (bool) {
        bytes32[] memory proof = new bytes32[](1);
        proof[0] = sibling;
        return _verify(leaf, proof, root);
    }
}
