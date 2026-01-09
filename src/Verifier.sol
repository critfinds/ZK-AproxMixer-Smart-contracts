// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./Groth16Verifier.sol";
import "./interfaces/IGroth16Verifier.sol";

/**
 * @title Verifier
 * @dev Wrapper around Groth16Verifier to provide a clean interface for the Mixer contract
 */
contract Verifier {
    IGroth16Verifier public groth16Verifier;

    constructor(IGroth16Verifier _groth16Verifier) {
        groth16Verifier = _groth16Verifier;
    }

    /**
     * @dev Verifies a zero-knowledge proof for withdrawal
     * @param _proof The zkSNARK proof (encoded as pA, pB, pC - 256 bytes total)
     * @param _root The Merkle root (public signal 0)
     * @param _nullifierHash The nullifier hash to prevent double spending (public signal 1)
     * @param _recipient The recipient address (not used in proof, for event/relayer purposes)
     * @param _relayer The relayer address (not used in proof, for fee distribution)
     * @param _fee The relayer fee (not used in proof, for fee distribution)
     * @return bool Whether the proof is valid
     */
    function verifyProof(
        bytes calldata _proof,
        bytes32 _root,
        bytes32 _nullifierHash,
        address _recipient,
        address _relayer,
        uint256 _fee
    ) public view virtual returns (bool) {
        require(_proof.length == 256, "Invalid proof length");

        // Decode proof components
        // pA: 2 uint256 (64 bytes)
        // pB: 2x2 uint256 (128 bytes)
        // pC: 2 uint256 (64 bytes)
        uint256[2] memory pA;
        uint256[2][2] memory pB;
        uint256[2] memory pC;

        // Decode pA (bytes 0-63)
        assembly {
            calldatacopy(pA, add(_proof.offset, 0), 64)
        }

        // Decode pB (bytes 64-191)
        assembly {
            calldatacopy(pB, add(_proof.offset, 64), 128)
        }

        // Decode pC (bytes 192-255)
        assembly {
            calldatacopy(pC, add(_proof.offset, 192), 64)
        }

        // Public signals: [root, nullifierHash]
        uint256[2] memory pubSignals;
        pubSignals[0] = uint256(_root);
        pubSignals[1] = uint256(_nullifierHash);

        // Call the Groth16 verifier
        return groth16Verifier.verifyProof(pA, pB, pC, pubSignals);
    }
}
