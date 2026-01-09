// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./libs/IPoseidon.sol";

/**
 * @title MerkleTreeWithHistory
 * @dev Sparse Merkle tree implementation using Poseidon hash
 * @notice CRITICAL: Uses Poseidon hash to match the zkSNARK circuit exactly
 *
 * The hash function MUST be identical to the one used in circuits/mixer.circom
 * Otherwise, proofs will always fail verification.
 */
contract MerkleTreeWithHistory {
    uint32 public constant MAX_DEPTH = 32;
    uint32 public constant ROOT_HISTORY_SIZE = 30;

    // Poseidon hash contract address
    IPoseidon public immutable poseidon;

    uint32 public treeDepth;
    uint32 public _nextIndex; // @notice Next leaf index
    uint256[] public filledSubtrees; // Changed from bytes32[] to uint256[] for Poseidon
    uint256 public root; // Changed from bytes32 to uint256
    uint256 public zeroValue; // Zero leaf value (typically 0)

    mapping(uint32 => uint256) public roots; // @notice Keep last N roots for verify
    uint32 public currentRootIndex;

    event LeafInserted(uint256 indexed leaf, uint32 leafIndex);

    /**
     * @param _treeDepth Depth of the Merkle tree (20 for 1M leaves)
     * @param _poseidon Address of deployed Poseidon hash contract
     */
    constructor(uint32 _treeDepth, address _poseidon) {
        require(_treeDepth > 0 && _treeDepth <= MAX_DEPTH, "Invalid tree depth");
        require(_poseidon != address(0), "Invalid Poseidon address");

        treeDepth = _treeDepth;
        poseidon = IPoseidon(_poseidon);
        zeroValue = 0;

        // Pre-compute zero values for each level
        filledSubtrees = new uint256[](_treeDepth);
        uint256 currentZero = zeroValue;
        for (uint32 i = 0; i < _treeDepth; i++) {
            filledSubtrees[i] = currentZero;
            currentZero = hashLeftRight(currentZero, currentZero);
        }

        root = currentZero;
        roots[0] = root;
        _nextIndex = 0;
        currentRootIndex = 0;
    }

    /**
     * @dev Hash two values using Poseidon
     * @notice This MUST match the Poseidon hash in the circuit
     */
    function hashLeftRight(uint256 left, uint256 right) public view returns (uint256) {
        uint256[2] memory inputs;
        inputs[0] = left;
        inputs[1] = right;
        return poseidon.poseidon(inputs);
    }

    /**
     * @dev Insert a new leaf into the tree
     * @param _leaf The leaf value (commitment)
     */
    function _insert(bytes32 _leaf) internal {
        uint256 leaf = uint256(_leaf);
        require(_nextIndex < uint32(2)**treeDepth, "Tree is full");

        uint32 currentIndex = _nextIndex;
        uint256 currentHash = leaf;
        uint256 left;
        uint256 right;

        for (uint32 i = 0; i < treeDepth; i++) {
            if (currentIndex % 2 == 0) {
                // Current hash is on the left, sibling is zero or filled
                left = currentHash;
                right = filledSubtrees[i];
                filledSubtrees[i] = currentHash;
            } else {
                // Current hash is on the right, sibling is filled
                left = filledSubtrees[i];
                right = currentHash;
            }

            currentHash = hashLeftRight(left, right);
            currentIndex /= 2;
        }

        root = currentHash;
        roots[currentRootIndex] = root;
        currentRootIndex = (currentRootIndex + 1) % ROOT_HISTORY_SIZE;

        emit LeafInserted(leaf, _nextIndex);
        _nextIndex++;
    }

    /**
     * @dev Check if a root is in the history
     * @param _root Root to check (can be current or historical)
     * @return true if root is known, false otherwise
     */
    function isKnownRoot(bytes32 _root) public view returns (bool) {
        uint256 rootUint = uint256(_root);
        if (rootUint == root) return true;

        for (uint32 i = 0; i < ROOT_HISTORY_SIZE; i++) {
            if (roots[i] == rootUint) return true;
        }
        return false;
    }

    /**
     * @dev Get the current Merkle root
     * @return Current root as bytes32 for compatibility
     */
    function getRoot() public view returns (bytes32) {
        return bytes32(root);
    }
}
