// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {Mixer} from "../src/Mixer.sol";
import {Verifier} from "../src/Verifier.sol";
import {Groth16Verifier} from "../src/Groth16Verifier.sol";
import "../src/interfaces/IGroth16Verifier.sol";
import "../src/libs/IPoseidon.sol";

/**
 * @title DeployScript
 * @dev UPDATED: Now deploys Poseidon hash contract first (required for Merkle tree)
 *
 * DEPLOYMENT ORDER:
 * 1. Poseidon hash contract (from circomlibjs bytecode)
 * 2. Groth16Verifier (generated from circuit)
 * 3. Verifier (wrapper)
 * 4. Mixer (uses all above)
 *
 * CRITICAL: You must deploy a Poseidon contract before running this script.
 * See: scripts/deploy-poseidon.js or use pre-deployed address.
 */
contract DeployScript is Script {
    function run() public returns (Mixer) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // STEP 1: Get or deploy Poseidon contract
        // Option A: Use pre-deployed Poseidon (recommended for mainnet)
        address poseidonAddress = vm.envOr("POSEIDON_ADDRESS", address(0));

        if (poseidonAddress == address(0)) {
            console2.log("WARNING: POSEIDON_ADDRESS not set!");
            console2.log("You must deploy Poseidon contract separately using circomlibjs");
            console2.log("See: scripts/deploy-poseidon.js");
            revert("POSEIDON_ADDRESS required");
        }

        console2.log("Using Poseidon at:", poseidonAddress);

        // STEP 2: Deploy Groth16Verifier (from circuit compilation)
        Groth16Verifier groth16Verifier = new Groth16Verifier();
        console2.log("Groth16Verifier deployed at:", address(groth16Verifier));

        // STEP 3: Deploy Verifier wrapper
        Verifier verifier = new Verifier(IGroth16Verifier(address(groth16Verifier)));
        console2.log("Verifier deployed at:", address(verifier));

        // STEP 4: Get deployment parameters
        uint256 denomination = vm.envOr("DENOMINATION", uint256(0.1 ether)); // Default: 0.1 ETH
        uint32 treeDepth = uint32(vm.envOr("TREE_DEPTH", uint256(20))); // Default: 20 (1M leaves)

        console2.log("Denomination:", denomination);
        console2.log("Tree depth:", treeDepth);

        // STEP 5: Deploy Mixer (the main contract)
        Mixer mixer = new Mixer(address(verifier), denomination, treeDepth, poseidonAddress);

        console2.log("\n=== DEPLOYMENT SUCCESSFUL ===");
        console2.log("Mixer deployed at:", address(mixer));

        vm.stopBroadcast();

        // Save deployment data to JSON file
        string memory deploymentData = string(
            abi.encodePacked(
                "{\n",
                '  "network": "',
                vm.toString(block.chainid),
                '",\n',
                '  "Mixer": "',
                vm.toString(address(mixer)),
                '",\n',
                '  "Verifier": "',
                vm.toString(address(verifier)),
                '",\n',
                '  "Groth16Verifier": "',
                vm.toString(address(groth16Verifier)),
                '",\n',
                '  "Poseidon": "',
                vm.toString(poseidonAddress),
                '",\n',
                '  "denomination": "',
                vm.toString(denomination),
                '",\n',
                '  "treeDepth": ',
                vm.toString(treeDepth),
                "\n",
                "}"
            )
        );

        string memory filename = string(abi.encodePacked("deployments/", vm.toString(block.chainid), ".json"));
        vm.writeJson(deploymentData, filename);
        console2.log("\nDeployment data saved to:", filename);

        return mixer;
    }
}

