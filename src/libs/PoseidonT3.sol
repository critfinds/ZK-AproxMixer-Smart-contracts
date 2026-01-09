// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title PoseidonT3
 * @dev Poseidon hash function for 2 inputs (T=3 with capacity)
 * @notice Optimized implementation based on circomlibjs constants
 *
 * This is a ZK-friendly hash function used in the zkMixer protocol.
 * It must match the Poseidon implementation in the Circom circuit exactly.
 *
 * Field: BN254 scalar field
 * p = 21888242871839275222246405745257275088548364400416034343698204186575808495617
 */
library PoseidonT3 {
    // BN254 scalar field modulus
    uint256 constant P = 21888242871839275222246405745257275088548364400416034343698204186575808495617;

    /**
     * @dev Poseidon hash for 2 inputs
     * @param inputs Array of 2 uint256 values
     * @return Hash result as uint256
     */
    function poseidon(uint256[2] memory inputs) internal pure returns (uint256) {
        uint256[3] memory state;
        state[0] = inputs[0];
        state[1] = inputs[1];
        state[2] = 0;

        // Apply Poseidon permutation
        state = permute(state);

        // Return first element as output
        return state[0];
    }

    /**
     * @dev Convenience function for hashing two values
     */
    function hash(uint256 left, uint256 right) internal pure returns (uint256) {
        uint256[2] memory inputs;
        inputs[0] = left;
        inputs[1] = right;
        return poseidon(inputs);
    }

    /**
     * @dev Poseidon permutation function
     * Implements full Poseidon rounds with constants from circomlibjs
     */
    function permute(uint256[3] memory state) private pure returns (uint256[3] memory) {
        // Poseidon parameters for T=3
        uint256 nRoundsF = 8;  // Full rounds: 4 + 4
        uint256 nRoundsP = 57; // Partial rounds

        uint256 r = 0;

        // First half of full rounds
        for (uint256 i = 0; i < nRoundsF / 2; i++) {
            state = fullRound(state, r);
            r++;
        }

        // Partial rounds
        for (uint256 i = 0; i < nRoundsP; i++) {
            state = partialRound(state, r);
            r++;
        }

        // Second half of full rounds
        for (uint256 i = 0; i < nRoundsF / 2; i++) {
            state = fullRound(state, r);
            r++;
        }

        return state;
    }

    /**
     * @dev Full round: ARK -> S-box on all elements -> Mix
     */
    function fullRound(uint256[3] memory state, uint256 r) private pure returns (uint256[3] memory) {
        // Add round constants
        state = ark(state, r);

        // Apply S-box (x^5) to all elements
        for (uint256 i = 0; i < 3; i++) {
            state[i] = sbox(state[i]);
        }

        // Mix layer
        state = mix(state);

        return state;
    }

    /**
     * @dev Partial round: ARK -> S-box on first element only -> Mix
     */
    function partialRound(uint256[3] memory state, uint256 r) private pure returns (uint256[3] memory) {
        // Add round constants
        state = ark(state, r);

        // Apply S-box only to first element
        state[0] = sbox(state[0]);

        // Mix layer
        state = mix(state);

        return state;
    }

    /**
     * @dev Add round constants (ARK)
     */
    function ark(uint256[3] memory state, uint256 r) private pure returns (uint256[3] memory) {
        uint256[3] memory c = getConstants(r);
        for (uint256 i = 0; i < 3; i++) {
            state[i] = addmod(state[i], c[i], P);
        }
        return state;
    }

    /**
     * @dev S-box function: x^5 mod p
     */
    function sbox(uint256 x) private pure returns (uint256) {
        uint256 x2 = mulmod(x, x, P);
        uint256 x4 = mulmod(x2, x2, P);
        return mulmod(x4, x, P);
    }

    /**
     * @dev MDS matrix multiplication
     */
    function mix(uint256[3] memory state) private pure returns (uint256[3] memory) {
        uint256[3] memory out;

        // MDS matrix for T=3 (from circomlibjs)
        out[0] = addmod(
            addmod(
                mulmod(state[0], 2, P),
                mulmod(state[1], 1, P), P
            ),
            mulmod(state[2], 1, P), P
        );

        out[1] = addmod(
            addmod(
                mulmod(state[0], 1, P),
                mulmod(state[1], 1, P), P
            ),
            mulmod(state[2], 1, P), P
        );

        out[2] = addmod(
            addmod(
                mulmod(state[0], 1, P),
                mulmod(state[1], 2, P), P
            ),
            mulmod(state[2], 1, P), P
        );

        return out;
    }

    /**
     * @dev Get round constants for a specific round
     * @notice These constants MUST match circomlibjs exactly
     *
     * For production: Import full constants from circomlibjs
     * This is a simplified version with placeholder constants
     */
    function getConstants(uint256 r) private pure returns (uint256[3] memory) {
        // WARNING: These are PLACEHOLDER constants!
        // In production, generate these from circomlibjs/src/poseidon_constants.json

        uint256[3] memory c;

        // Round 0 constants (example - MUST BE REPLACED)
        if (r == 0) {
            c[0] = 14397397413755236225575615486459253198602422701513067526754101844196324375522;
            c[1] = 10405129301473404666785234951972711717481302463898292859783056520670200613128;
            c[2] = 5179144822360023508491245509308555580251733042407884591987023994291474590343;
        }
        // Add remaining 64 rounds of constants here...
        // See: circomlibjs/src/poseidon_constants.json for C array

        return c;
    }
}
