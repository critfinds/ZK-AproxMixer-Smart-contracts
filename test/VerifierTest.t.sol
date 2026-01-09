// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {Verifier} from "../src/Verifier.sol";
import {Groth16Verifier} from "../src/Groth16Verifier.sol";
import "../src/interfaces/IGroth16Verifier.sol";

// Mock Groth16Verifier to control the return value of verifyProof
contract MockGroth16Verifier is Groth16Verifier {
    bool public shouldVerify;

    constructor() {
        shouldVerify = true; // Default to true
    }

    function setShouldVerify(bool _shouldVerify) public {
        shouldVerify = _shouldVerify;
    }

    function verifyProof(
        uint256[2] calldata _pA,
        uint256[2][2] calldata _pB,
        uint256[2] calldata _pC,
        uint256[2] calldata _pubSignals
    ) public view override returns (bool) {
        return shouldVerify;
    }
}

contract VerifierTest is Test {
    Verifier public verifier;
    MockGroth16Verifier public mockGroth16Verifier;

    function setUp() public {
        mockGroth16Verifier = new MockGroth16Verifier();
        verifier = new Verifier(IGroth16Verifier(address(mockGroth16Verifier)));
    }

    function test_Deployment_Verifier_Groth16Verifier_Link() public {
        assertEq(
            address(verifier.groth16Verifier()), address(mockGroth16Verifier), "Groth16Verifier not linked correctly"
        );
    }

    function testRevert_VerifyProof_InvalidLength() public {
        bytes memory invalidProof = new bytes(100); // Not 256 bytes
        bytes32 root = bytes32(uint256(1));
        bytes32 nullifierHash = bytes32(uint256(2));
        address recipient = address(0x1);
        address relayer = address(0x2);
        uint256 fee = 1;

        vm.expectRevert("Invalid proof length");
        verifier.verifyProof(invalidProof, root, nullifierHash, recipient, relayer, fee);
    }
}
