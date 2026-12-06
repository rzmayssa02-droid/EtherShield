# EtherShield

**Ethereum Smart Contract Security & Exploitation Lab**

Blockchain & Cybersecurity Project

## 1. Project Overview

EtherShield is an educational cybersecurity project focused on identifying, exploiting and fixing vulnerabilities in Ethereum smart contracts.

The project uses Solidity, Foundry and Slither to study six common smart contract vulnerabilities. For each vulnerability, we developed an intentionally vulnerable contract, reproduced the attack using Forge tests and implemented a corrected version.

All experiments are performed in local Ethereum environments using test accounts and simulated ETH.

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
| Foundry / Forge | Compilation, testing, fuzzing and invariant testing |
| Anvil | Local Ethereum blockchain |
| Cast | Interacting with deployed contracts |
| Slither | Static security analysis |
| OpenZeppelin Contracts | Secure ECDSA signature verification |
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
| Signature Replay | `VulnerableSignatureReplay.sol` | `SecureSignatureReplay.sol` | Nonce, expiration, domain separation and OpenZeppelin ECDSA |
| Front-running / MEV | `VulnerableFrontRunning.sol` | `SecureFrontRunning.sol` | Commit-Reveal |
| Denial of Service | `VulnerableDoS.sol` | `SecureDoS.sol` | Pull Payment |

### Reentrancy

The vulnerable vault transfers ETH before updating the user's balance, allowing a malicious contract to perform repeated withdrawals.

The secure version updates the balance before the external call, following the Checks-Effects-Interactions pattern.

The attack and its correction were validated using Forge tests and a local Anvil demonstration.

### Access Control

The vulnerable contract allows an unauthorized user to take ownership and modify critical parameters.

The secure version restricts these operations to the owner using the `onlyOwner` modifier and validates sensitive values, including the new owner's address.

### tx.origin

The vulnerable contract uses `tx.origin` to authorize sensitive operations. An attacker can exploit this behavior through an intermediary contract.

The corrected contract verifies the direct caller using `msg.sender`.

### Signature Replay

The vulnerable contract allows a valid signature to be reused to claim ETH multiple times.

The corrected contract includes a nonce, an expiration deadline, the contract address and the Chain ID in the signed message.

It also uses OpenZeppelin's `ECDSA.tryRecover()` function to verify signatures and reject non-canonical ECDSA signatures.

### Front-running / MEV

The vulnerable contract demonstrates how transaction ordering affects the winner of a reward.

The secure implementation uses Commit-Reveal to hide the answer during the commitment phase and binds each commitment to the participant's address.

This mechanism prevents the demonstrated commitment-copying attack but does not eliminate all transaction-ordering risks.

### Denial of Service

The vulnerable contract sends ETH to multiple recipients in a loop. A recipient that rejects the transfer can prevent the entire distribution.

The secure version uses the Pull Payment pattern. It records pending withdrawals and allows each recipient to withdraw separately.

A recipient that rejects its own payment can no longer prevent other beneficiaries from withdrawing their funds.

## 5. Ethereum Fundamentals

The project demonstrates Ethereum concepts through the contracts and their tests, including:

- Smart contract execution on the EVM.
- `msg.sender`, `tx.origin` and transaction authorization.
- `payable` functions and ETH transfers.
- Storage mappings and contract state.
- Gas consumption and external calls.
- Transaction execution and reverts.
- Events and ownership transfers.
- Cryptographic hashing and ECDSA signatures.
- Nonces and signature expiration.
- Transaction ordering and timestamps.
 For more details, see [Ethereum Fundamentals](docs/ETHEREUM_FUNDAMENTALS.md).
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
│   ├── ETHEREUM_FUNDAMENTALS.md
│   ├── REPRODUCTION.md
│   └── audit/
│       ├── AUDIT_REPORT.md
│       ├── TRIAGE.md
│       └── *-slither.txt
├── lib/
│   ├── forge-std/
│   └── openzeppelin-contracts/
├── .github/
│   └── workflows/
│       └── test.yml
├── foundry.toml
├── foundry.lock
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

### Run Tests with Detailed Output

```bash
forge test -vvv
```

### Check Formatting

```bash
forge fmt --check
```

### Run the Vault Fuzz Tests

```bash
forge test --match-contract SecureVaultFuzzTest -vv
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

The latest local validation produced the following results:

| Test Category | Result |
|---|---|
| Forge tests | 35 passed |
| Failed tests | 0 |
| Skipped tests | 0 |
| Test suites | 14 |
| SecureVault fuzz tests | 2 passed |
| SecureVault invariant properties | 3 passed |
| Invariant runs | 256 |
| Invariant calls | 128,000 |
| Invariant reverts | 0 |
| SecureSignatureReplay tests | 7 passed |

### Test Distribution

| Vulnerability | Exploitation Tests | Secure Contract Tests |
|---|---:|---:|
| Reentrancy | 1 | 2 |
| Access Control | 1 | 4 |
| tx.origin | 1 | 3 |
| Signature Replay | 1 | 7 |
| Front-running / MEV | 2 | 6 |
| Denial of Service | 1 | 2 |
| SecureVault fuzzing | - | 2 |
| SecureVault invariant suite | - | 2 |
| **Total** | **7** | **28** |

The exploitation tests reproduce the expected vulnerable behavior, while the secure contract tests verify that the corresponding attack scenarios are blocked.

### Fuzz Testing

Two fuzz tests were implemented for `SecureVault`:

- `testFuzz_DepositAndWithdraw()`
- `testFuzz_UsersFundsStaySeparate()`

The tests use different deposit amounts to verify correct withdrawals and ensure that user balances remain independent.

### Invariant Testing

The SecureVault invariant suite verifies three security properties:

- `invariant_VaultBalanceMatchesDeposits()`
- `invariant_UserBalancesStayCorrect()`
- `invariant_ReentrancyNeverSucceeds()`

These properties verify vault solvency, user balance consistency and protection against reentrancy.

The suite also includes `test_ReentryCallbackExecuted()`, which confirms that a reentrancy attempt actually occurs and that the corrected vault blocks it.

A temporary negative-control test was performed against `VulnerableVault`. It confirmed that the invariant checks detect successful reentrancy and loss of solvency. This intentionally failing test was removed from the final test suite.

## 9. Local Anvil Demonstration

The Reentrancy vulnerability was reproduced on Anvil using Chain ID `31337`.

The demonstration deployed both `VulnerableVault` and `SecureVault`, executed the same attack scenario and verified the results using Cast.

| Result | VulnerableVault | SecureVault |
|---|---|---|
| Vault balance after attack | 0 ETH | 5 ETH |
| Attacker contract balance | 6 ETH | 1 ETH |
| Successful reentries | 5 | 0 |

The vulnerable contract was drained, while the secure contract preserved the victim's funds.

The deployment and attack scripts are available in the `script/` directory:

- `DeployReentrancy.s.sol`
- `ExploitReentrancy.s.sol`

The other five vulnerabilities are demonstrated through automated Forge exploitation and regression tests.

Detailed reproduction instructions for all six vulnerabilities are available in the [Vulnerability Reproduction Guide](docs/REPRODUCTION.md).

## 10. Static Security Analysis

Slither was used to identify potential vulnerabilities and review the implemented corrections.

The analysis covers all six vulnerable contracts and their six corrected versions.

The audit combines:

- Static analysis using Slither.
- Manual source code review.
- Automated exploitation tests.
- Review of the implemented security protections.
- Regression testing.
- Classification of findings and residual risks.

### Slither Results

| Vulnerability | Vulnerable Contract Findings | Secure Contract Findings |
|---|---:|---:|
| Reentrancy | 3 | 2 |
| Access Control | 2 | 1 |
| tx.origin | 3 | 2 |
| Signature Replay | 4 | 6 |
| Front-running / MEV | 3 | 4 |
| Denial of Service | 5 | 3 |
| **Total** | **20** | **18** |

The analyses were performed using 102 Slither detectors.

The 38 reported findings do not represent 38 confirmed vulnerabilities. Each finding was reviewed according to its context, impact and available evidence.

Some vulnerabilities were directly identified by Slither, while others required manual code review and Forge tests.

The classification includes:

- Confirmed vulnerabilities.
- Contextual false positives.
- Residual security risks.
- Informational findings and optimization opportunities.

The detailed classification is available in [TRIAGE.md](docs/audit/TRIAGE.md).

The original Slither outputs are stored in the [`docs/audit/`](docs/audit/) directory.

### Known Limitations

- Commit-Reveal protects against the demonstrated commitment-copying attack but does not eliminate all transaction-ordering and MEV risks.
- `SecureDoS` prevents a reverting recipient from blocking other withdrawals, but its distribution function still contains a loop whose gas cost increases with the number of recipients.
- `SecureSignatureReplay` uses OpenZeppelin ECDSA and implements cross-contract and cross-chain domain separation, but these protections have not been covered by dedicated replay tests.
- Administrative security depends on protecting the owner's account.
- Slither does not automatically detect all business logic vulnerabilities.
- Successful automated tests do not guarantee the absence of all vulnerabilities.

## 11. Security Audit Report

The final security audit report documents all six vulnerabilities studied in EtherShield.

For each vulnerability, the report includes:

- Vulnerability description.
- Estimated severity.
- Root cause.
- Security impact.
- Proof of exploitation.
- Slither analysis results.
- Implemented remediation.
- Validation and regression test results.
- Residual security limitations.

The report also presents the overall static analysis results, fuzz testing, invariant testing and general audit limitations.

The severity levels are qualitative assessments based on the laboratory scenarios rather than formal CVSS scores.

The complete report is available in [AUDIT_REPORT.md](docs/audit/AUDIT_REPORT.md).

### Project Documentation

| Document | Description |
|---|---|
| [REPRODUCTION.md](docs/REPRODUCTION.md) | Instructions for reproducing the six vulnerabilities and validating their corrections |
| [TRIAGE.md](docs/audit/TRIAGE.md) | Classification and analysis of Slither findings |
| [AUDIT_REPORT.md](docs/audit/AUDIT_REPORT.md) | Final security audit report |
| [Slither Reports](docs/audit/) | Static analysis outputs for vulnerable and corrected contracts |
| [ETHEREUM_FUNDAMENTALS.md](docs/ETHEREUM_FUNDAMENTALS.md) | Ethereum fundamentals applied in the project |
## 12. Project Progress

| Module | Status |
|---|---|
| M1 - Ethereum fundamentals | Completed |
| M2 - Vulnerable smart contracts | Completed |
| M3 - Exploitation tests | Completed for all six vulnerabilities |
| M4 - Slither audit | Completed |
| M5 - Remediation and security testing | Completed |
| M6 - Final report and demonstration | Audit report completed; final presentation pending |

### Remaining Work


- Prepare the final presentation.
- Prepare the live demonstration on the local Ethereum network.

## 13. Collaboration

The project is developed by both team members using Git and GitHub.

Contributions are organized through feature branches, commits and Pull Requests.

GitHub Actions automatically checks:

- Solidity code formatting.
- Smart contract compilation.
- Automated Forge tests.

The GitHub repository contains the source code, test files, audit documentation and reproduction instructions.

## 14. Security Notice

EtherShield is intended exclusively for educational purposes.

The vulnerable contracts must not be used in production.

All security experiments are restricted to local Ethereum environments using test accounts and simulated ETH.

No real cryptocurrency or private keys are required.