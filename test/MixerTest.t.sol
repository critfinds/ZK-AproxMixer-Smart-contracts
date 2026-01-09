// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {Mixer} from "../src/Mixer.sol";
import {Verifier} from "../src/Verifier.sol"; // Using the actual Verifier for deployment, but will mock its behavior.
import "../src/interfaces/IGroth16Verifier.sol";
import {Groth16Verifier} from "../src/Groth16Verifier.sol";
import {MockPoseidon} from "./mocks/MockPoseidon.sol";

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
        uint256[2] calldata pA,
        uint256[2][2] calldata pB,
        uint256[2] calldata pC,
        uint256[2] calldata pubSignals
    ) public view override returns (bool r) {
        return shouldVerify;
    }
}

contract MockVerifier is Verifier {
    constructor(IGroth16Verifier _groth16Verifier) Verifier(_groth16Verifier) {}

    function verifyProof(
        bytes calldata _proof,
        bytes32 _root,
        bytes32 _nullifierHash,
        address _recipient,
        address _relayer,
        uint256 _fee
    ) public pure override returns (bool) {
        return true; // Always return true for testing purposes
    }
}

contract MixerTest is Test {
    Mixer public mixer;
    MockVerifier public mockVerifier;
    MockPoseidon public mockPoseidon;
    uint256 public constant DENOMINATION = 1 ether;
    uint32 public constant TREE_DEPTH = 20;

    function setUp() public {
        // Deploy MockPoseidon
        mockPoseidon = new MockPoseidon();
        // First deploy our MockGroth16Verifier
        MockGroth16Verifier mockGroth16Verifier = new MockGroth16Verifier();
        // Then deploy our MockVerifier, passing in the address of the mock Groth16Verifier
        mockVerifier = new MockVerifier(IGroth16Verifier(address(mockGroth16Verifier)));
        // Finally deploy the Mixer with the mockVerifier and mockPoseidon
        mixer = new Mixer(address(mockVerifier), DENOMINATION, TREE_DEPTH, address(mockPoseidon));
    }

    function test_Deployment() public {
        assertEq(address(mixer.verifier()), address(mockVerifier), "Verifier address mismatch");
        assertEq(mixer.denomination(), DENOMINATION, "Denomination mismatch");
        assertEq(mixer.owner(), address(this), "Owner mismatch");
    }

    function test_Deposit() public {
        bytes32 commitment = bytes32(uint256(123)); // Example commitment
        
        vm.expectEmit(true, true, true, true);
        emit Mixer.Deposit(commitment, 0, block.timestamp);

        mixer.deposit{value: DENOMINATION}(commitment);

        // Check if the commitment is inserted into the Merkle tree (requires internal access or a public getter)
        // For now, we rely on the event emission. More thorough testing would involve checking tree state if possible.
        // We can add a function to MerkleTreeWithHistory.sol to check for inclusion if needed.
    }

    function testRevert_Deposit_InvalidAmount() public {
        bytes32 commitment = bytes32(uint256(456));
        vm.expectRevert(Mixer.InvalidDepositAmount.selector);
        mixer.deposit{value: DENOMINATION - 1}(commitment);
    }

    function test_Withdraw() public {
        // First, deposit some funds
        bytes32 commitment = bytes32(uint256(789));
        mixer.deposit{value: DENOMINATION}(commitment);

        // Prepare withdrawal parameters
        bytes memory proof = new bytes(256); // Dummy proof
        bytes32 root = mixer.getRoot(); // Current root
        bytes32 nullifierHash = keccak256(abi.encodePacked("nullifier"));
        address payable recipient = payable(makeAddr("recipient"));
        address payable relayer = payable(makeAddr("relayer"));
        uint256 fee = 0.1 ether;

        // Ensure mock verifier will return true
        MockGroth16Verifier(address(mockVerifier.groth16Verifier())).setShouldVerify(true);

        // Record initial balances
        uint256 initialRecipientBalance = recipient.balance;
        uint256 initialRelayerBalance = relayer.balance;

        vm.expectEmit(true, true, true, true);
        emit Mixer.Withdraw(recipient, nullifierHash, relayer, fee);

        mixer.withdraw(proof, root, nullifierHash, recipient, relayer, fee);

        // Check balances
        assertEq(recipient.balance, initialRecipientBalance + DENOMINATION - fee, "Recipient balance incorrect");
        assertEq(relayer.balance, initialRelayerBalance + fee, "Relayer balance incorrect");

        // Check nullifier hash
        assertTrue(mixer.nullifierHashes(nullifierHash), "Nullifier hash not marked as spent");
    }

    function testRevert_Withdraw_AlreadySpent() public {
        // First, deposit some funds
        bytes32 commitment = bytes32(uint256(111));
        mixer.deposit{value: DENOMINATION}(commitment);

        // Prepare withdrawal parameters
        bytes memory proof = new bytes(256); // Dummy proof
        bytes32 root = mixer.getRoot(); // Current root
        bytes32 nullifierHash = keccak256(abi.encodePacked("nullifier2"));
        address payable recipient = payable(makeAddr("recipient2"));
        address payable relayer = payable(makeAddr("relayer2"));
        uint256 fee = 0.1 ether;

        // Perform first withdrawal
        MockGroth16Verifier(address(mockVerifier.groth16Verifier())).setShouldVerify(true);
        mixer.withdraw(proof, root, nullifierHash, recipient, relayer, fee);

        // Try to withdraw again with the same nullifier hash
        vm.expectRevert(Mixer.NullifierAlreadySpent.selector);
        mixer.withdraw(proof, root, nullifierHash, recipient, relayer, fee);
    }

    function testRevert_Withdraw_InvalidRoot() public {
        bytes32 commitment = bytes32(uint256(222));
        mixer.deposit{value: DENOMINATION}(commitment);

        bytes memory proof = new bytes(256);
        bytes32 invalidRoot = keccak256(abi.encodePacked("invalidRoot"));
        bytes32 nullifierHash = keccak256(abi.encodePacked("nullifier3"));
        address payable recipient = payable(makeAddr("recipient3"));
        address payable relayer = payable(makeAddr("relayer3"));
        uint256 fee = 0.1 ether;

        vm.expectRevert(Mixer.InvalidMerkleRoot.selector);
        mixer.withdraw(proof, invalidRoot, nullifierHash, recipient, relayer, fee);
    }

    function testRevert_Withdraw_FeeExceedsDeposit() public {
        bytes32 commitment = bytes32(uint256(333));
        mixer.deposit{value: DENOMINATION}(commitment);

        bytes memory proof = new bytes(256);
        bytes32 root = mixer.getRoot();
        bytes32 nullifierHash = keccak256(abi.encodePacked("nullifier4"));
        address payable recipient = payable(makeAddr("recipient4"));
        address payable relayer = payable(makeAddr("relayer4"));
        uint256 fee = DENOMINATION + 1; // Fee greater than denomination

        vm.expectRevert(Mixer.FeeExceedsDenomination.selector);
        mixer.withdraw(proof, root, nullifierHash, recipient, relayer, fee);
    }

    function test_Pause() public {
        // Pause the contract
        mixer.pause();
        assertTrue(mixer.paused(), "Contract should be paused");

        // Try to deposit while paused
        bytes32 commitment = bytes32(uint256(999));
        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));
        mixer.deposit{value: DENOMINATION}(commitment);
    }

    function test_Unpause() public {
        // Pause and then unpause
        mixer.pause();
        mixer.unpause();
        assertFalse(mixer.paused(), "Contract should be unpaused");

        // Deposit should work after unpause
        bytes32 commitment = bytes32(uint256(888));
        mixer.deposit{value: DENOMINATION}(commitment);
    }

    function testRevert_Pause_OnlyOwner() public {
        // Try to pause from non-owner account
        vm.prank(makeAddr("attacker"));
        vm.expectRevert(abi.encodeWithSignature("OwnableUnauthorizedAccount(address)", makeAddr("attacker")));
        mixer.pause();
    }

    function test_IsNullifierSpent() public {
        bytes32 commitment = bytes32(uint256(555));
        mixer.deposit{value: DENOMINATION}(commitment);

        bytes memory proof = new bytes(256);
        bytes32 root = mixer.getRoot();
        bytes32 nullifierHash = keccak256(abi.encodePacked("test_nullifier"));
        address payable recipient = payable(makeAddr("test_recipient"));
        address payable relayer = payable(makeAddr("test_relayer"));
        uint256 fee = 0.1 ether;

        // Nullifier should not be spent initially
        assertFalse(mixer.isNullifierSpent(nullifierHash), "Nullifier should not be spent");

        // Withdraw
        mixer.withdraw(proof, root, nullifierHash, recipient, relayer, fee);

        // Nullifier should be spent after withdrawal
        assertTrue(mixer.isNullifierSpent(nullifierHash), "Nullifier should be spent");
    }

    function testRevert_Withdraw_ZeroRecipient() public {
        bytes32 commitment = bytes32(uint256(777));
        mixer.deposit{value: DENOMINATION}(commitment);

        bytes memory proof = new bytes(256);
        bytes32 root = mixer.getRoot();
        bytes32 nullifierHash = keccak256(abi.encodePacked("test_zero_recipient"));
        address payable relayer = payable(makeAddr("test_relayer"));
        uint256 fee = 0.1 ether;

        // Try to withdraw to zero address
        vm.expectRevert(Mixer.ZeroAddress.selector);
        mixer.withdraw(proof, root, nullifierHash, payable(address(0)), relayer, fee);
    }

    function testRevert_Withdraw_WithPaused() public {
        bytes32 commitment = bytes32(uint256(666));
        mixer.deposit{value: DENOMINATION}(commitment);

        bytes memory proof = new bytes(256);
        bytes32 root = mixer.getRoot();
        bytes32 nullifierHash = keccak256(abi.encodePacked("paused_test"));
        address payable recipient = payable(makeAddr("paused_recipient"));
        address payable relayer = payable(makeAddr("paused_relayer"));
        uint256 fee = 0.1 ether;

        // Pause the contract
        mixer.pause();

        // Try to withdraw while paused
        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));
        mixer.withdraw(proof, root, nullifierHash, recipient, relayer, fee);
    }

    function test_Withdraw_ZeroFee() public {
        bytes32 commitment = bytes32(uint256(444));
        mixer.deposit{value: DENOMINATION}(commitment);

        bytes memory proof = new bytes(256);
        bytes32 root = mixer.getRoot();
        bytes32 nullifierHash = keccak256(abi.encodePacked("zero_fee"));
        address payable recipient = payable(makeAddr("zero_fee_recipient"));
        address payable relayer = payable(address(0));
        uint256 fee = 0;

        uint256 initialBalance = recipient.balance;

        mixer.withdraw(proof, root, nullifierHash, recipient, relayer, fee);

        // Recipient should receive full denomination
        assertEq(recipient.balance, initialBalance + DENOMINATION, "Recipient should receive full amount");
    }
}
