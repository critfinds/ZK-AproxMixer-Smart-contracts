// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../../src/libs/IPoseidon.sol";

/**
 * @title MockPoseidon
 * @dev Mock Poseidon hash for testing
 * @notice Uses keccak256 instead of real Poseidon for easy testing
 *
 * WARNING: This is ONLY for testing! Production must use real Poseidon.
 */
contract MockPoseidon is IPoseidon {
    /**
     * @dev Mock Poseidon hash using keccak256
     * @param inputs Array of 2 uint256 values
     * @return Mock hash using keccak256
     */
    function poseidon(uint256[2] calldata inputs) external pure override returns (uint256) {
        // Use keccak256 for deterministic but simple hashing in tests
        return uint256(keccak256(abi.encodePacked(inputs[0], inputs[1])));
    }
}
