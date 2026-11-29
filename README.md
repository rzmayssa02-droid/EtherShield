# EtherShield: Project Overview & Task Breakdown

## 1. Project Overview

**EtherShield** is a blockchain cybersecurity project focused on smart contract vulnerabilities in Ethereum.

The project consists of developing vulnerable Solidity contracts, reproducing attacks in a controlled environment, and implementing fixes to prevent them.

The experiments are performed locally using Foundry and simulated ETH.

### Main Objectives

- Develop Solidity smart contracts containing security vulnerabilities.
- Understand and reproduce common Ethereum attacks.
- Test vulnerable contracts using Foundry.
- Implement and validate security fixes.
- Analyze contracts using Slither.
- Document the attacks, results, and mitigations.

---

## 2. Team Organization & Task Distribution

The project is carried out by two students:

- **Mayssa Rzouga**
- **Ahmed Ben Rhouma**

Each student is responsible for three vulnerabilities, including their implementation, testing, and documentation.

| Vulnerability | Student | Status |
|---|---|---|
| Reentrancy | Mayssa | Completed |
| Access Control | Ahmed | Completed |
| tx.origin | Ahmed | Completed |
| Signature Replay | Mayssa | Completed |
| Front-running / MEV | Ahmed | Pending |
| Denial of Service | Mayssa | Pending |

### Development Process

Each vulnerability follows the same process:

**Build:** Develop a contract containing the vulnerability.

**Exploit:** Write automated tests to demonstrate the attack.

**Fix:** Implement a corrected version of the contract.

**Verify:** Test the correction and confirm that normal operations still work.

**Audit:** Analyze the contracts with Slither and review the results.

**Document:** Explain the vulnerability, exploitation steps, impact, and mitigation in the final report.

The project targets two attack scenarios per vulnerability. The additional scenarios will be implemented during the remaining development.

---

## 3. Core Vulnerabilities & Attack Scenarios

### 3.1 Reentrancy

**Description:**

Reentrancy occurs when a contract transfers ETH before updating its internal state. A malicious contract can repeatedly call the withdrawal function before the balance is updated.

**Attack 1: Reentrant Withdrawal — Completed**

- Create an attacker contract with a recursive callback.
- Exploit the vulnerable withdrawal function.
- Demonstrate repeated withdrawals.

**Attack 2: Vault Drain Scenario — Planned**

- Test the attack against a vault containing additional funds.
- Analyze the impact on the remaining balance.

**Mitigation:**

- Apply the Checks-Effects-Interactions pattern.
- Update balances before transferring ETH.
- Consider ReentrancyGuard for additional protection.

### 3.2 Access Control

**Description:**

Missing access control checks allow unauthorized users to modify critical contract settings or take ownership of a contract.

**Attack 1: Unauthorized Ownership Takeover — Completed**

- An attacker calls an unprotected ownership function.
- The attacker becomes the new contract owner.
- The attacker changes the withdrawal fee.

**Attack 2: Invalid Ownership Transfer — Planned**

- Transfer ownership to the zero address.
- Demonstrate how this can prevent further administration.

**Mitigation:**

- Restrict sensitive functions using `onlyOwner`.
- Validate ownership permissions.
- Reject invalid owner addresses.

### 3.3 tx.origin

**Description:**

Using `tx.origin` for authorization can allow malicious intermediary contracts to execute protected functions when the legitimate owner initiates a transaction.

**Attack 1: Intermediary Contract Attack — Completed**

- Deploy an intermediary attacker contract.
- Simulate an interaction initiated by the owner.
- Demonstrate that the vulnerable contract accepts the indirect call.

**Attack 2: Fake Airdrop Scenario — Planned**

- Simulate a malicious airdrop contract.
- Trigger a protected operation through an indirect call.

**Mitigation:**

- Use `msg.sender` instead of `tx.origin` for authorization.
- Verify the direct caller of sensitive functions.

### 3.4 Signature Replay

**Description:**

A signature replay vulnerability occurs when a valid signature can be reused to execute an operation multiple times without a new authorization.

**Attack 1: Duplicate ETH Claim — Completed**

- Generate a valid signature for an ETH payment.
- Use the signature to claim the payment.
- Reuse the same signature to claim the payment again.

**Attack 2: Repeated Claim After Refunding — Planned**

- Reuse an old signature after additional ETH is deposited.
- Demonstrate the impact of an authorization that remains reusable.

**Mitigation:**

- Use unique nonces for signed operations.
- Track previously used nonces.
- Include the contract address and chain ID in the signed message.
- Consider signature expiration and EIP-712 for additional protection.

### 3.5 Front-running / MEV

**Description:**

Front-running occurs when an attacker observes a pending transaction and attempts to execute a competing transaction first.

**Attack 1: Copying a Pending Answer — Planned**

- Observe a pending reward submission.
- Copy the submitted answer.
- Simulate the attacker receiving the reward first.

**Attack 2: Transaction Ordering — Planned**

- Simulate competing transactions.
- Compare the results when transaction execution order changes.

**Mitigation:**

- Commit-reveal mechanisms.
- Avoid revealing sensitive information before execution.
- Reduce dependence on transaction ordering.

### 3.6 Denial of Service (DoS)

**Description:**

Denial of Service occurs when a contract operation becomes unavailable because of failing external calls or excessive gas consumption.

**Attack 1: Reverting Recipient — Planned**

- Create a contract that rejects incoming ETH.
- Demonstrate how a failed payment can block the distribution process.

**Attack 2: Unbounded Loop — Planned**

- Increase the number of recipients processed in one transaction.
- Demonstrate how gas usage can prevent the transaction from completing.

**Mitigation:**

- Use pull payments instead of sending funds to all recipients in one transaction.
- Avoid unbounded loops.
- Handle external call failures appropriately.

---

## 4. Project Technologies

| Technology | Purpose |
|---|---|
| Solidity | Smart contract development |
| Ethereum / EVM | Smart contract execution |
| Foundry / Forge | Compilation and automated tests |
| Anvil | Local Ethereum network for testing |
| Slither | Static security analysis |
| Ubuntu WSL2 | Development environment |
| Git & GitHub | Version control and collaboration |
| GitHub Actions | Automated build, format, and test checks |

---

## 5. Project Structure

```text
EtherShield/
├── src/                 # Vulnerable and secure contracts
├── test/                # Exploitation and security tests
├── script/              # Foundry scripts
├── docs/audit/          # Security analysis results
├── lib/                 # Dependencies
├── .github/workflows/   # GitHub Actions
├── foundry.toml
└── README.md
```

The `src` folder contains the vulnerable and corrected contracts.

The `test` folder contains automated tests used to reproduce vulnerabilities and verify their fixes.

---

## 6. Current Progress

| Vulnerability | Vulnerable Contract | Secure Contract | Tests | Slither |
|---|---|---|---|---|
| Reentrancy | Done | Done | Passed | Analyzed |
| Access Control | Done | Done | Passed | Analyzed |
| tx.origin | Done | Done | Passed | Analyzed |
| Signature Replay | Done | Done | Passed | Analyzed |
| Front-running / MEV | Pending | Pending | Pending | Pending |
| Denial of Service | Pending | Pending | Pending | Pending |

**Last verified test results:**

- 19 tests passed
- 0 tests failed
- 9 test suites executed

The completed implementations have also passed the GitHub Actions checks.

---

## 7. Build, Tests & Security Analysis

### Compile the Contracts

```bash
forge build
```

### Run All Tests

```bash
forge test
```

### Check Code Formatting

```bash
forge fmt --check
```

### Run Slither

```bash
slither . --filter-paths 'lib/|test/|script/'
```

The exploitation tests demonstrate the vulnerable behavior, while the security tests verify that the implemented fixes prevent the demonstrated attacks.

Slither is used to identify additional issues and review the contracts.

---

## 8. GitHub Collaboration

The project uses a shared GitHub repository.

Each student works on dedicated branches and commits their changes using their own Git identity.

Completed features are submitted through Pull Requests before being merged into `main`.

### Merged Pull Requests

| PR | Feature | Contributor |
|---|---|---|
| #1 | Access Control | Ahmed |
| #2 | tx.origin | Ahmed |
| #3 | Signature Replay | Mayssa |

The initial Reentrancy work was committed directly to `main`.

GitHub Actions verifies the code formatting, compilation, and tests.

---

## 9. Expected Deliverables

The final project aims to include:

1. Six vulnerable Solidity smart contracts.
2. Two attack scenarios for each vulnerability.
3. Six corrected smart contract implementations.
4. Automated tests demonstrating attacks and fixes.
5. Slither security analysis results.
6. A final technical report.
7. A demonstration of the vulnerabilities and mitigations.

---

## 10. Security Notice

All attacks are tested in a local, authorized environment using simulated ETH.

The vulnerable contracts are developed for educational and security research purposes and are not intended for production use.
