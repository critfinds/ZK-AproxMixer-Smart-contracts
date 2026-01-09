# Aprox Protocol

A privacy-preserving Ethereum mixer protocol using zero-knowledge proofs (zkSNARKs) to enable confidential transactions.

## Overview

Aprox Protocol allows users to deposit ETH and later withdraw it to a different address, breaking the on-chain link between depositor and recipient. The protocol uses Groth16 zkSNARKs with Poseidon hashing to ensure privacy while preventing double-spending.

### Key Features

- **Fixed Denomination Deposits**: Users deposit a fixed amount of ETH (e.g., 0.1 ETH, 1 ETH, 10 ETH)
- **Zero-Knowledge Withdrawals**: Withdrawals use zkSNARK proofs to prove ownership without revealing which deposit is being withdrawn
- **Merkle Tree Commitments**: Efficient on-chain storage using sparse Merkle trees with Poseidon hash
- **Relayer Support**: Optional relayer system allows withdrawals without requiring ETH in the recipient address
- **Root History**: Supports withdrawals against recent Merkle roots for flexibility

## Architecture

### Core Contracts

- **Mixer.sol**: Main contract handling deposits and withdrawals
- **MerkleTreeWithHistory.sol**: Sparse Merkle tree implementation with Poseidon hashing
- **Verifier.sol**: Groth16 proof verification (auto-generated from circuit)
- **Groth16Verifier.sol**: Low-level verifier implementation

### How It Works

1. **Deposit Phase**:
   - User generates a random secret and nullifier off-chain
   - Computes commitment = Poseidon(secret, nullifier)
   - Deposits fixed denomination + commitment to contract
   - Commitment is added to Merkle tree

2. **Withdrawal Phase**:
   - User generates zkSNARK proof off-chain proving:
     - They know secret and nullifier for a commitment in the tree
     - The nullifier hash hasn't been used before
   - Submits proof + recipient address + optional relayer fee
   - Contract verifies proof and transfers funds
   - Nullifier hash is marked as spent to prevent double-spending

## Development Setup

### Prerequisites

- [Foundry](https://getfoundry.sh/)
- Solidity ^0.8.20

### Installation

```bash
# Clone the repository
git clone https://github.com/critfinds/ZK-AproxMixer-Smart-contracts.git
cd foundry

# Install dependencies
forge install

# Build contracts
forge build
```

### Running Tests

```bash
# Run all tests
forge test

# Run tests with verbosity
forge test -vvv

# Run specific test
forge test --match-test testDeposit
```

### Deployment

```bash
# Deploy to local network
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast

# Deploy to testnet (e.g., Sepolia)
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
```

## Security Considerations

### Critical Requirements

1. **Hash Function Consistency**: The Poseidon hash implementation MUST match exactly between:
   - Solidity contracts (IPoseidon interface)
   - zkSNARK circuits (Circom)
   - Proof generation (snarkjs)

2. **Nullifier Uniqueness**: Each nullifier can only be used once to prevent double-spending

3. **Root History**: The contract maintains a history of recent Merkle roots to allow withdrawals even as new deposits are made

### Security Features

- **Reentrancy Protection**: Uses OpenZeppelin's ReentrancyGuard
- **CEI Pattern**: Follows Checks-Effects-Interactions pattern
- **Pausable**: Emergency pause functionality
- **Fee Validation**: Ensures relayer fees don't exceed denomination
- **Transfer Validation**: Explicit checks on ETH transfers

### Known Limitations

- **Anonymity Set**: Privacy depends on the number of deposits in the same denomination pool
- **Timing Analysis**: Deposit/withdrawal timing patterns may leak information
- **Relayer Trust**: Relayers can potentially track users (use with caution)
- **Regulatory Risk**: Privacy protocols may face regulatory scrutiny

## Audit Status

This codebase has undergone security review. See `findings_notes/` directory for:
- `comprehensive-security-audit.md`: Full security analysis
- `mainnet-deployment-readiness.md`: Deployment checklist and considerations
- `slither-findings.md`: Static analysis results

**Current Status**: Under active audit and development

## Gas Optimization

- Merkle tree uses sparse tree optimization
- Immutable variables where possible
- Custom errors instead of string reverts
- Efficient nullifier tracking with mapping

## Project Structure

```
.
├── src/
│   ├── Mixer.sol                      # Main mixer contract
│   ├── MerkleTreeWithHistory.sol      # Merkle tree implementation
│   ├── Verifier.sol                   # zkSNARK verifier interface
│   ├── Groth16Verifier.sol           # Generated Groth16 verifier
│   ├── interfaces/                    # Contract interfaces
│   └── libs/                          # Library contracts
├── test/
│   ├── MixerTest.t.sol               # Mixer contract tests
│   ├── MerkleTreeWithHistoryTest.t.sol
│   ├── VerifierTest.t.sol
│   └── mocks/                        # Mock contracts for testing
├── script/
│   └── Deploy.s.sol                  # Deployment script
├── findings_notes/                    # Audit reports and findings
└── foundry.toml                      # Foundry configuration
```

## Contributing

This is an audit collaboration project. When contributing:

1. Follow existing code style and conventions
2. Add tests for new functionality
3. Update documentation as needed
4. Run full test suite before submitting changes
5. Document any security considerations

## License

MIT

## Disclaimer

This software is provided "as is" without warranty of any kind. Use at your own risk. Privacy protocols may be subject to legal restrictions in your jurisdiction.

## Resources

- [Foundry Documentation](https://book.getfoundry.sh/)
- [zkSNARKs](https://z.cash/technology/zksnarks/)
- [Circom](https://docs.circom.io/)
- [Poseidon Hash](https://www.poseidon-hash.info/)
