
# EtherShield

**Ethereum Smart Contract Security & Exploitation Lab**

Blockchain & Cybersecurity Project

## 1. Project Overview

EtherShield is an educational cybersecurity project focused on identifying, exploiting and fixing vulnerabilities in Ethereum smart contracts.

The project uses Solidity, Foundry, Anvil and Slither to study six common smart contract vulnerabilities. For each vulnerability, we developed an intentionally vulnerable contract, reproduced the attack using Forge tests and implemented a corrected version.

The project also includes local smart contract deployment, automated security testing, static analysis, fuzz testing, invariant testing and a laboratory demonstration.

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
| Python 3 | Deployment data processing and verification |
| Bash | Laboratory automation |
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

The access control protection was also checked directly on Anvil, where an unauthorized ownership change was rejected with the message `Not owner`.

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
- Local blockchain deployment.
- Contract addresses, bytecode and balances.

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
│   ├── ExploitReentrancy.s.sol
│   ├── DeployEtherShield.s.sol
│   ├── validate-anvil.sh
│   └── demo.sh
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

The `broadcast/` directory is generated locally by Foundry after smart contract deployment. It contains deployment addresses and transaction information used by the validation scripts.

## 7. Installation and Execution

### Requirements

- Git
- Ubuntu / WSL2
- Foundry (`forge`, `anvil`, `cast`)
- Python 3
- Bash
- Slither for static analysis

### Clone the Repository

```bash
git clone --recurse-submodules https://github.com/rzmayssa02-droid/EtherShield.git
cd EtherShield
```

If the dependencies are missing:

```bash
git submodule update --init --recursive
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

The latest observed local validation produced the following results:

| Test Category | Result |
|---|---|
| Forge tests | 35 passed |
| Failed tests | 0 |
| Skipped tests | 0 |
| Test suites | 14 |
| SecureVault fuzz tests | 2 passed |
| SecureVault invariant properties | 3 passed |
| Invariant runs | 256 |
| Invariant calls per property | 128,000 |
| Invariant reverts | 0 |
| SecureSignatureReplay tests | 7 passed |

The exploitation tests reproduce the expected vulnerable behavior, while the secure contract tests verify that the corresponding attack scenarios are blocked.

The test results can be reproduced using the Forge commands or the automated laboratory demonstration.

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

Anvil provides a local Ethereum blockchain for deploying smart contracts and interacting with them using test accounts and fictional ETH.

### 9.1 Start the Local Blockchain

Open a terminal and start Anvil:

```bash
anvil --host 127.0.0.1 --port 8545 --chain-id 31337
```

Keep this terminal running during the laboratory demonstration.

Anvil provides local test accounts, balances and transaction execution.

### 9.2 Global Smart Contract Deployment

The `DeployEtherShield.s.sol` script deploys all six vulnerable contracts, their six corrected versions and one auxiliary contract used in the Denial of Service scenario.

In a second terminal, from the project directory:

```bash
forge script script/DeployEtherShield.s.sol:DeployEtherShield \
  --rpc-url http://127.0.0.1:8545 \
  --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  --unlocked \
  --broadcast \
  -vv
```

The deployment script uses local Anvil accounts and fictional ETH.

### 9.3 Deployment Results

The global deployment was successfully executed and verified on the local Anvil network.

| Deployment Metric | Result |
|---|---:|
| Network | Local Anvil |
| Chain ID | 31337 |
| Vulnerable contracts | 6 |
| Corrected contracts | 6 |
| Auxiliary contracts | 1 |
| Total deployed contracts | 13 |
| Initial contract funding | 18 test ETH |
| Verified contract bytecodes | 13/13 |

### Initial Contract Balances

| Smart Contract | Initial Balance |
|---|---:|
| VulnerableVault | 0 ETH |
| SecureVault | 0 ETH |
| VulnerableAccessControl | 0 ETH |
| SecureAccessControl | 0 ETH |
| VulnerableTxOrigin | 0 ETH |
| SecureTxOrigin | 0 ETH |
| VulnerableSignatureReplay | 5 ETH |
| SecureSignatureReplay | 5 ETH |
| VulnerableFrontRunning | 1 ETH |
| SecureFrontRunning | 1 ETH |
| VulnerableDoS | 3 ETH |
| SecureDoS | 3 ETH |
| RejectEtherAnvil | 0 ETH |
| **Total** | **18 ETH** |

The deployed contract addresses are retrieved automatically from the Foundry broadcast file:

```text
broadcast/DeployEtherShield.s.sol/31337/run-latest.json
```

### 9.4 Automated Anvil Validation

The `validate-anvil.sh` script automates the verification of the laboratory environment.

It performs the following operations:

- Checks connectivity to the local Anvil network.
- Verifies Chain ID 31337.
- Retrieves deployed contract addresses automatically.
- Checks the presence of all 13 contract bytecodes.
- Displays the contract balances.
- Executes the complete Forge security test suite.

After starting Anvil and deploying the contracts, run:

```bash
./script/validate-anvil.sh
```

### 9.5 Automated Laboratory Demonstration

The `demo.sh` script provides an organized demonstration of the laboratory.

It first verifies the contracts deployed on Anvil and displays their balances.

It then executes the vulnerable and corrected contract tests separately for each vulnerability:

1. Reentrancy
2. Access Control
3. tx.origin
4. Signature Replay
5. Front-running / MEV
6. Denial of Service

The script also executes the fuzz and invariant tests and displays a final validation summary.

To run the demonstration:

```bash
./script/demo.sh
```

The script requires Anvil to be running and the global deployment to have been completed.

The automated demonstration combines smart contract deployment verification on Anvil with security testing in Forge.

Forge tests execute in an isolated local EVM environment and do not directly modify the contracts already deployed on Anvil.

### 9.6 Reentrancy Demonstration on Anvil

The Reentrancy vulnerability was also reproduced through transactions on the local Anvil blockchain using Chain ID 31337.

The demonstration deployed both `VulnerableVault` and `SecureVault`, executed the same attack scenario and verified the results using Cast.

| Result | VulnerableVault | SecureVault |
|---|---:|---:|
| Vault balance after attack | 0 ETH | 5 ETH |
| Attacker contract balance | 6 ETH | 1 ETH |
| Successful reentries | 5 | 0 |

The vulnerable contract was drained, while the secure contract preserved the victim's funds.

The dedicated deployment and demonstration scripts are available in the `script/` directory:

- `DeployReentrancy.s.sol`
- `ExploitReentrancy.s.sol`

The other five vulnerabilities are reproduced through automated Forge exploitation and regression tests.

### 9.7 Available Scripts

| Script | Purpose |
|---|---|
| `DeployEtherShield.s.sol` | Global deployment of vulnerable and corrected contracts |
| `validate-anvil.sh` | Automated deployment and test validation |
| `demo.sh` | Organized laboratory demonstration |
| `DeployReentrancy.s.sol` | Dedicated Reentrancy deployment |
| `ExploitReentrancy.s.sol` | Transaction-based Reentrancy demonstration on Anvil |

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
- The automated laboratory demonstration verifies the deployed contracts on Anvil and executes the security scenarios in Forge. Reentrancy additionally has a dedicated transaction-based demonstration on Anvil.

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
| M6 - Final report and demonstration | Audit report and demonstration scripts completed; final presentation pending |

### Additional Work Completed

- Global deployment of the 12 vulnerable and corrected smart contracts.
- Deployment of an auxiliary contract for the Denial of Service scenario.
- Verification of the deployed contract bytecodes and balances.
- Automatic retrieval of contract addresses.
- Automated Anvil deployment validation.
- Automated presentation of the six vulnerability scenarios.
- Integration of fuzz testing and invariant testing into the laboratory demonstration.

### Remaining Work

- Final presentation and live demonstration.

## 13. Collaboration

The project is developed by both team members using Git and GitHub.

Contributions are organized through feature branches, commits and Pull Requests.

GitHub Actions automatically checks:

- Solidity code formatting.
- Smart contract compilation.
- Automated Forge tests.

The GitHub repository contains the source code, test files, deployment scripts, automation scripts, audit documentation and reproduction instructions.

## 14. Security Notice

EtherShield is intended exclusively for educational purposes.

The vulnerable contracts must not be used in production.

All security experiments are restricted to local Ethereum environments using test accounts and simulated ETH.

No real cryptocurrency or private keys are required.
