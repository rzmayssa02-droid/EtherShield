# EtherShield

**Ethereum Smart Contract Security & Exploitation Lab**

Blockchain & Cybersecurity Project

## 1. Project Overview

EtherShield is an educational cybersecurity project focused on identifying, exploiting and fixing vulnerabilities in Ethereum smart contracts.

The project uses Solidity, Foundry and Slither to study six common smart contract vulnerabilities. For each vulnerability, we developed an intentionally vulnerable contract, reproduced the attack using Forge tests and implemented a corrected version.

All experiments are performed on a local Ethereum network using test accounts and simulated ETH.

## 2. Team Members

- Mayssa Rzouga
- Ahmed Ben Rhouma

### Task Distribution

| Vulnerability | Responsible Student |
|---|---|
| Reentrancy | Mayssa Rzouga |
| Access Control | Ahmed Ben Rhouma |
| tx.origin | Ahmed Ben Rhouma |
| Signature Replay | Mayssa Rzouga |
| Front-running / MEV | Ahmed Ben Rhouma |
| Denial of Service | Mayssa Rzouga |

## 3. Technologies

| Technology | Purpose |
|---|---|
| Solidity | Smart contract development |
| Foundry / Forge | Compilation, testing and fuzzing |
| Anvil | Local Ethereum blockchain |
| Cast | Interacting with deployed contracts |
| Slither | Static security analysis |
| Git / GitHub | Version control and collaboration |
| GitHub Actions | Automated build and testing |
| Ubuntu / WSL2 | Development environment |

## 4. Vulnerabilities Studied

The project covers the six vulnerabilities required in the project specifications.

| Vulnerability | Vulnerable Contract | Secure Contract | Mitigation |
|---|---|---|---|
| Reentrancy | `VulnerableVault.sol` | `SecureVault.sol` | Checks-Effects-Interactions |
| Access Control | `VulnerableAccessControl.sol` | `SecureAccessControl.sol` | `onlyOwner` and input validation |
| tx.origin | `VulnerableTxOrigin.sol` | `SecureTxOrigin.sol` | Authorization using `msg.sender` |
| Signature Replay | `VulnerableSignatureReplay.sol` | `SecureSignatureReplay.sol` | Nonce, expiration and domain separation |
| Front-running / MEV | `VulnerableFrontRunning.sol` | `SecureFrontRunning.sol` | Commit-Reveal |
| Denial of Service | `VulnerableDoS.sol` | `SecureDoS.sol` | Pull Payment |

### Reentrancy

The vulnerable vault transfers ETH before updating the user's balance, allowing a malicious contract to perform repeated withdrawals.

The secure version updates the balance before the external call, following the Checks-Effects-Interactions pattern.

### Access Control

The vulnerable contract allows an unauthorized user to take ownership and modify critical parameters.

The secure version restricts these operations to the owner and validates sensitive values.

### tx.origin

The vulnerable contract uses `tx.origin` to authorize sensitive operations. An attacker can exploit this behavior through an intermediary contract.

The corrected contract verifies the direct caller using `msg.sender`.

### Signature Replay

The vulnerable contract allows a valid signature to be reused to claim ETH multiple times.

The corrected contract includes a nonce, an expiration deadline, the contract address and the Chain ID in the signed message.

### Front-running / MEV

The vulnerable contract demonstrates how transaction ordering affects the winner of a reward.

The secure implementation uses Commit-Reveal to hide the answer during the commitment phase and binds each commitment to the participant's address.

### Denial of Service

The vulnerable contract sends ETH to multiple recipients in a loop. A recipient that rejects the transfer can prevent the entire distribution.

The secure version records pending withdrawals and allows each recipient to withdraw separately.

## 5. Ethereum Fundamentals

The project also demonstrates Ethereum concepts through the contracts and their tests, including:

- Smart contract execution on the EVM
- `msg.sender`, `tx.origin` and transaction authorization
- `payable` functions and ETH transfers
- Storage mappings and contract state
- Gas consumption and external calls
- Cryptographic hashing and ECDSA signatures
- Transaction ordering and timestamps

## 6. Project Structure

```text
EtherShield/
├── src/
│   ├── Vulnerable*.sol
│   └── Secure*.sol
├── test/
│   ├── Vulnerable*.t.sol
│   ├── Secure*.t.sol
│   ├── SecureVaultFuzz.t.sol
│   └── SecureVaultInvariant.t.sol
├── script/
│   ├── DeployReentrancy.s.sol
│   └── ExploitReentrancy.s.sol
├── docs/
│   ├── REPRODUCTION.md
│   └── audit/
├── lib/
├── .github/workflows/
├── foundry.toml
└── README.md
```

## 7. Installation and Execution

### Requirements

- Git
- Foundry (`forge`, `anvil`, `cast`)
- Slither for static analysis

### Clone the Repository

```bash
git clone --recurse-submodules https://github.com/rzmayssa02-droid/EtherShield.git
cd EtherShield
```

### Compile the Contracts

```bash
forge build
```

### Run the Security Tests

```bash
forge test
```

### Check Formatting

```bash
forge fmt --check
```

### Run the Vault Invariant Tests

```bash
forge test --match-contract SecureVaultInvariantTest -vv
```

### Run Slither

```bash
slither . --filter-paths 'lib/|test/|script/'
```

## 8. Test Results

The most recent local validation, after removing the unused Foundry examples, produced the following results:

| Test Category | Result |
|---|---|
| Forge tests | 34 passed |
| Failed tests | 0 |
| Test suites | 14 |
| SecureVault invariants | 3 passed |
| Invariant calls | 128,000 |
| Fuzz tests | Passed |

The invariant tests verify vault solvency, user balance consistency and protection against reentrancy.

A temporary negative-control test was also performed against `VulnerableVault`. It confirmed that the invariant checks detect successful reentrancy and loss of solvency. This intentionally failing test was removed from the final test suite.

## 9. Local Anvil Demonstration

The Reentrancy vulnerability was reproduced on Anvil using Chain ID `31337`.

The demonstration deployed both `VulnerableVault` and `SecureVault`, executed the same attack scenario and verified the results using Cast.

| Result | VulnerableVault | SecureVault |
|---|---|---|
| Vault balance after attack | 0 ETH | 5 ETH |
| Attacker contract balance | 6 ETH | 1 ETH |
| Successful reentries | 5 | 0 |

The vulnerable contract was drained, while the secure contract preserved the victim's funds.

The deployment and attack scripts are available in the `script/` directory.

Detailed instructions are provided in [Reentrancy Reproduction Guide](docs/REPRODUCTION.md).

The other five vulnerabilities have automated Forge exploitation and regression tests.

## 10. Static Security Analysis

Slither is used to identify potential vulnerabilities and review the implemented corrections.

Existing analysis outputs are stored in [`docs/audit/`](docs/audit/).

The audit work includes reviewing the source code, comparing vulnerable and corrected implementations, and validating findings using Forge tests.

The final audit report and classification of Slither findings are still being completed.

### Known Limitations

- Commit-Reveal protects against the demonstrated answer-copying attack but does not eliminate all transaction-ordering risks.
- `SecureDoS` prevents a reverting recipient from blocking another withdrawal, but its distribution setup still contains a loop whose gas cost grows with the number of recipients.
- `SecureSignatureReplay` uses direct `ecrecover` rather than OpenZeppelin ECDSA.
- Successful automated tests do not guarantee the absence of all vulnerabilities.

## 11. Project Progress

| Module | Status |
|---|---|
| M1 — Ethereum fundamentals | Concepts applied throughout the project; dedicated documentation to complete |
| M2 — Vulnerable smart contracts | Completed |
| M3 — Exploitation tests | Completed for all six vulnerabilities |
| M4 — Slither audit | Partially completed |
| M5 — Remediation and security testing | Six corrections implemented; fuzzing and invariants added for SecureVault |
| M6 — Final report and demonstration | In progress |

### Remaining Work

- Complete the Slither findings classification.
- Consolidate the security audit report with severity, impact, evidence, fixes and validation.
- Review remaining security limitations and the use of OpenZeppelin protections.
- Complete the reproduction documentation and prepare the final demonstration.

## 12. Collaboration

The project is developed by both team members using Git and GitHub.

Contributions are organized through feature branches, commits and Pull Requests.

GitHub Actions automatically checks code formatting, compilation and Forge tests.

## 13. Security Notice

EtherShield is intended exclusively for educational purposes.

The vulnerable contracts must not be used in production. All security experiments are performed on a local blockchain using simulated ETH.

No real cryptocurrency or private keys are required.