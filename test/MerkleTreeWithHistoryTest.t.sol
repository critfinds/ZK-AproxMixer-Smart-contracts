// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {MerkleTreeWithHistory} from "../src/MerkleTreeWithHistory.sol";
import {MockPoseidon} from "./mocks/MockPoseidon.sol";

contract TestMerkleTreeWithHistory is MerkleTreeWithHistory {
    constructor(uint32 _treeDepth, address _poseidon)
        MerkleTreeWithHistory(_treeDepth, _poseidon) {}

    function public_insert(bytes32 _leaf) public {
        _insert(_leaf);
    }
}

contract MerkleTreeWithHistoryTest is Test {
    TestMerkleTreeWithHistory public tree;
    MockPoseidon public mockPoseidon;
    uint32 public constant TEST_TREE_DEPTH = 2; // For easier testing, a small depth

    function setUp() public {
        mockPoseidon = new MockPoseidon();
        tree = new TestMerkleTreeWithHistory(TEST_TREE_DEPTH, address(mockPoseidon));
    }

    function test_Deployment() public {
        assertEq(tree.treeDepth(), TEST_TREE_DEPTH, "Tree depth mismatch");
        assertEq(tree._nextIndex(), 0, "Next index should be 0 on deployment");
        // Root is no longer 0 - it's computed from zero values
    }

    function test_InsertLeaf() public {
        bytes32 leaf1 = keccak256(abi.encodePacked("leaf1"));
        bytes32 leaf2 = keccak256(abi.encodePacked("leaf2"));

        bytes32 initialRoot = tree.getRoot();
        tree.public_insert(leaf1); // Call internal function directly for testing
        assertNotEq(tree.getRoot(), initialRoot, "Root should change after insertion");
        assertEq(tree._nextIndex(), 1, "Next index should increment");
        assertTrue(tree.isKnownRoot(tree.getRoot()), "Newly inserted root should be known");

        initialRoot = tree.getRoot();
        tree.public_insert(leaf2);
        assertNotEq(tree.getRoot(), initialRoot, "Root should change after second insertion");
        assertEq(tree._nextIndex(), 2, "Next index should increment");
        assertTrue(tree.isKnownRoot(tree.getRoot()), "Newly inserted root should be known");
    }

    function testRevert_InsertIntoFullTree() public {
        // Fill the tree (2^TEST_TREE_DEPTH = 2^2 = 4 leaves)
        for (uint32 i = 0; i < (1 << TEST_TREE_DEPTH); i++) {
            tree.public_insert(keccak256(abi.encodePacked("leaf", i)));
        }

        assertEq(tree._nextIndex(), (1 << TEST_TREE_DEPTH), "Tree should be full");

        vm.expectRevert("Tree is full");
        tree.public_insert(keccak256(abi.encodePacked("overflow")));
    }

    function test_IsKnownRoot() public {
        bytes32 leaf1 = keccak256(abi.encodePacked("leaf1"));
        tree.public_insert(leaf1);
        bytes32 root1 = tree.getRoot();
        assertTrue(tree.isKnownRoot(root1), "Root1 should be known");

        bytes32 leaf2 = keccak256(abi.encodePacked("leaf2"));
        tree.public_insert(leaf2);
        bytes32 root2 = tree.getRoot();
        assertTrue(tree.isKnownRoot(root2), "Root2 should be known");

        // Assuming root1 is still in the history (max 30 roots)
        assertTrue(tree.isKnownRoot(root1), "Root1 should still be known");

        bytes32 unknownRoot = keccak256(abi.encodePacked("unknown"));
        assertFalse(tree.isKnownRoot(unknownRoot), "Unknown root should not be known");
    }
}
