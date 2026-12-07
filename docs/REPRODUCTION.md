# EtherShield — Vulnerability Reproduction Guide

## 1. Overview

EtherShield is an educational Ethereum smart contract security laboratory.

This guide explains how to reproduce six smart contract vulnerabilities, verify their corrections, and review the security analysis results.

The project covers:

1. Reentrancy
2. Broken Access Control
3. tx.origin Authentication
4. Signature Replay
5. Front-running / MEV
6. Denial of Service

Each vulnerability has an intentionally vulnerable Solidity contract, a corrected implementation, and automated Forge tests.

**All experiments use local Ethereum environments, test accounts, and simulated ETH. No public blockchain or real funds are involved.**

## 2. Requirements and Installation

### 2.1 Requirements

- Git
- Ubuntu or WSL2
- Foundry: Forge, Anvil and Cast
- Slither for static analysis
- Python 3
- Bash

Check the tools:

```bash
forge --version
anvil --version
cast --version
slither --version
```

### 2.2 Clone the repository

```bash
git clone --recurse-submodules https://github.com/rzmayssa02-droid/EtherShield.git

cd EtherShield
```

If the repository was cloned without its dependencies:

```bash
git submodule update --init --recursive
```

### 2.3 Compile and test

```bash
forge build

forge fmt --check

forge test
```

The last verified full test execution on `main` produced:

| Validation | Result |
|---|---|
| Forge tests | 35 passed |
| Failed tests | 0 |
| Test suites | 14 |
| SecureVault fuzz tests | 2 passed |
| SecureVault invariants | 3 passed |
| Invariant calls | 128,000 |

These are previously observed results. They should be verified again when reproducing the laboratory.

## 3. Vulnerability Test Matrix

The following table identifies the vulnerable and corrected implementations and their main reproduction tests.

| Vulnerability | Vulnerable test | Secure test |
|---|---|---|
| Reentrancy | `VulnerableVault.t.sol` | `SecureVault.t.sol` |
| Access Control | `VulnerableAccessControl.t.sol` | `SecureAccessControl.t.sol` |
| tx.origin | `VulnerableTxOrigin.t.sol` | `SecureTxOrigin.t.sol` |
| Signature Replay | `VulnerableSignatureReplay.t.sol` | `SecureSignatureReplay.t.sol` |
| Front-running / MEV | `VulnerableFrontRunning.t.sol` | `SecureFrontRunning.t.sol` |
| Denial of Service | `VulnerableDoS.t.sol` | `SecureDoS.t.sol` |

Forge executes these tests in isolated local EVM environments.

The Reentrancy scenario additionally includes deployment and exploitation scripts that broadcast transactions to a separate local Anvil network.

## 4. Reentrancy — Anvil Demonstration

### 4.1 Objective

Demonstrate how sending ETH before updating a user's balance allows repeated withdrawals through a malicious contract.

Compare this vulnerable behavior with the Checks-Effects-Interactions protection implemented in `SecureVault`.

### 4.2 Start Anvil

Open terminal 1:

```bash
anvil --host 127.0.0.1 --port 8545 --chain-id 31337
```

Keep this terminal running.

In terminal 2, inside the EtherShield directory:

```bash
cast chain-id --rpc-url http://127.0.0.1:8545
```

Expected Chain ID:

```text
31337
```

Only use the local Anvil accounts for this demonstration.

### 4.3 Deploy the contracts

Run this command on a fresh Anvil network:

```bash
forge script script/DeployReentrancy.s.sol:DeployReentrancy \
  --rpc-url http://127.0.0.1:8545 \
  --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  --unlocked \
  --broadcast \
  -vv
```

The deployment script creates:

- `VulnerableVault`
- `SecureVault`

Record the two contract addresses displayed in the terminal.

### 4.4 Configure contract addresses

In terminal 2:

```bash
read -r -p "VulnerableVault address: " VULNERABLE_VAULT

read -r -p "SecureVault address: " SECURE_VAULT

export VULNERABLE_VAULT SECURE_VAULT
```

Enter the addresses obtained from the deployment command.

### 4.5 Simulate the exploit

Before broadcasting the attack, run:

```bash
forge script script/ExploitReentrancy.s.sol:ExploitReentrancy \
  --rpc-url http://127.0.0.1:8545 \
  --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  -vv
```

Without `--broadcast`, Forge simulates the script without submitting its transactions to Anvil.

### 4.6 Execute the exploit on Anvil

Run:

```bash
forge script script/ExploitReentrancy.s.sol:ExploitReentrancy \
  --rpc-url http://127.0.0.1:8545 \
  --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  --unlocked \
  --broadcast \
  -vv
```

The script deposits funds, deploys attacker contracts, attempts reentrancy against both vaults, and checks the resulting balances.

The following results were observed during the previous local demonstration:

| Result | VulnerableVault | SecureVault |
|---|---|---|
| Vault balance after attack | 0 ETH | 5 ETH |
| Attacker contract balance | 6 ETH | 1 ETH |
| Successful reentries | 5 | 0 |

The vulnerable vault loses the victim's funds, while the secured vault preserves its balance.

### 4.7 Verify balances with Cast

```bash
RPC=http://127.0.0.1:8545

cast balance "$VULNERABLE_VAULT" \
  --ether --rpc-url "$RPC"

cast balance "$SECURE_VAULT" \
  --ether --rpc-url "$RPC"
```

Verify the recorded balance of the depositor:

```bash
VICTIM=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266

cast call "$VULNERABLE_VAULT" \
  "balances(address)(uint256)" "$VICTIM" \
  --rpc-url "$RPC"

cast call "$SECURE_VAULT" \
  "balances(address)(uint256)" "$VICTIM" \
  --rpc-url "$RPC"
```

In the demonstrated attack, the vulnerable vault still recorded a 5 ETH balance for the depositor while holding 0 ETH.

The secured vault retained the 5 ETH corresponding to the depositor's balance.

### 4.8 Verify the correction using Forge

```bash
forge test --match-path test/VulnerableVault.t.sol -vv

forge test --match-path test/SecureVault.t.sol -vv
```

Expected behavior:

- `test_ReentrancyDrainsVault()` demonstrates the successful exploit.
- `test_ReentrancyIsBlocked()` verifies that the same attack is blocked by the corrected vault.
- `test_NormalWithdrawalWorks()` confirms that legitimate withdrawals continue working.

### 4.9 Security explanation

`VulnerableVault` performs an external ETH transfer before updating the user's stored balance.

The attacker exploits this order by calling `withdraw()` again from its `receive()` function.

`SecureVault` applies Checks-Effects-Interactions:

1. Check the withdrawal conditions.
2. Update the user's stored balance.
3. Perform the ETH transfer.

This prevents the demonstrated reentrant withdrawal.

**Note:** The deployment and exploitation scripts require freshly deployed vaults with zero initial balances. Restart Anvil and redeploy before repeating the broadcast demonstration.

## 5. Broken Access Control

### 5.1 Vulnerable scenario

```bash
forge test --match-path test/VulnerableAccessControl.t.sol -vv
```

Main test:

`test_UnauthorizedOwnershipTakeover()`

The test demonstrates that an unauthorized user can call `changeOwner()`, become the owner, and modify a sensitive contract parameter.

### 5.2 Corrected implementation

```bash
forge test --match-path test/SecureAccessControl.t.sol -vv
```

The corrected contract uses `onlyOwner` to restrict sensitive operations.

The tests verify that:

- Unauthorized ownership changes are rejected.
- Unauthorized fee changes are rejected.
- The legitimate owner can perform authorized operations.
- The zero address cannot become the new owner.

**Correction:** Access restriction and input validation.

## 6. tx.origin Authentication

### 6.1 Vulnerable scenario

```bash
forge test --match-path test/VulnerableTxOrigin.t.sol -vv
```

Main test:

`test_TxOriginAuthorizationBypass()`

The vulnerable contract uses `tx.origin` for authorization.

The test demonstrates how an intermediary contract can exploit this authentication mechanism.

### 6.2 Corrected implementation

```bash
forge test --match-path test/SecureTxOrigin.t.sol -vv
```

The corrected contract verifies the direct caller using `msg.sender`.

The tests confirm that unauthorized operations and the demonstrated intermediary-contract attack are blocked.

**Correction:** Replace authorization based on `tx.origin` with authorization based on `msg.sender`.

## 7. Signature Replay

### 7.1 Vulnerable scenario

```bash
forge test --match-path test/VulnerableSignatureReplay.t.sol -vv
```

Main test:

`test_SignatureReplayAttack()`

The test demonstrates that the same valid signature can be submitted more than once to receive multiple ETH payments.

### 7.2 Corrected implementation

```bash
forge test --match-path test/SecureSignatureReplay.t.sol -vv
```

The corrected contract uses:

- A nonce to prevent repeated claims.
- A deadline to limit signature validity.
- The contract address and Chain ID in the signed message.
- OpenZeppelin `ECDSA.tryRecover()` for signature verification.

The secure tests verify valid claims, replay rejection, nonce handling, expiration, invalid signatures, deadline integrity and rejection of non-canonical ECDSA signatures.

The last verified execution contained seven passing SecureSignatureReplay tests.

**Correction:** Nonce, expiration, domain separation and ECDSA signature validation.

The domain separation is implemented using a custom signed message, not EIP-712.

## 8. Front-running / MEV

### 8.1 Vulnerable scenario

```bash
forge test --match-path test/VulnerableFrontRunning.t.sol -vv
```

Main tests:

- `test_AliceWinsWhenFirst()`
- `test_AttackerWinsWhenFirst()`

These tests demonstrate that the first participant to submit the correct answer receives the reward.

Changing execution order changes the winner.

The tests simulate execution ordering; they do not reproduce a competitive public mempool.

### 8.2 Corrected implementation

```bash
forge test --match-path test/SecureFrontRunning.t.sol -vv
```

The corrected contract implements Commit-Reveal.

A participant first submits a commitment hash and later reveals the answer and secret.

The tests verify:

- A valid commitment and reveal.
- Rejection of reveals before the deadline.
- Prevention of direct commitment copying.
- Rejection of late commitments.
- Rejection of incorrect secrets.
- Prevention of claiming the reward twice.

**Correction:** Commit-Reveal associated with the participant's address.

This mitigation prevents the demonstrated direct copying behavior but does not eliminate all transaction-ordering risks.

## 9. Denial of Service

### 9.1 Vulnerable scenario

```bash
forge test --match-path test/VulnerableDoS.t.sol -vv
```

Main test:

`test_RevertingRecipientBlocksDistribution()`

The vulnerable contract distributes ETH through external calls inside a loop.

If one recipient rejects the transfer, the complete transaction reverts.

Consequently, the other recipients cannot receive their payments.

### 9.2 Corrected implementation

```bash
forge test --match-path test/SecureDoS.t.sol -vv
```

The corrected contract implements Pull Payment.

Instead of transferring ETH during distribution, it records each recipient's available amount in `pendingWithdrawals`.

Each recipient independently calls `withdraw()`.

The tests verify that:

- A recipient rejecting ETH does not prevent the others from withdrawing.
- A successful withdrawal cannot be repeated.

**Correction:** Pull Payment and state update before ETH transfer.

The `distribute()` function still processes a list of recipients, so its gas consumption increases with the list size.

## 10. Fuzzing and Invariant Testing

EtherShield includes fuzz and invariant tests for `SecureVault`.

### 10.1 Fuzz tests

```bash
forge test --match-path test/SecureVaultFuzz.t.sol -vv
```

These tests check deposits, withdrawals and separation of users' funds across generated input values.

### 10.2 Invariant tests

```bash
forge test --match-contract SecureVaultInvariantTest -vv
```

The invariants cover:

- Consistency of user balances.
- Correspondence between recorded deposits and vault funds.
- Protection against the demonstrated reentrancy behavior.

In the last verified execution, three invariants passed across 128,000 handler calls.

## 11. Slither Static Analysis

Slither is used to analyze both vulnerable and corrected contracts.

For example:

```bash
slither src/VulnerableVault.sol

slither src/SecureVault.sol
```

Slither may return a non-zero exit status when findings are detected.

The recorded analysis outputs are available in:

`docs/audit/`

The classification and justification of the findings are documented in:

`docs/audit/TRIAGE.md`

The audit distinguishes confirmed vulnerabilities, contextual alerts, technical recommendations and residual limitations.

Not every vulnerability is detected directly by Slither. The review of the source code and the Forge tests provide complementary evidence.

## 12. Complete Project Validation

### 12.1 Global Anvil Deployment

Start Anvil in the first terminal:

```bash
anvil --host 127.0.0.1 --port 8545 --chain-id 31337
```

Keep Anvil running.

In the second terminal, from the repository root:

```bash
forge script script/DeployEtherShield.s.sol:DeployEtherShield --rpc-url http://127.0.0.1:8545 --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --unlocked --broadcast -vv
```

The script deploys six vulnerable contracts, six corrected contracts
and one auxiliary contract for the Denial of Service scenario.

### 12.2 Deployment Results

| Metric | Result |
|---|---:|
| Chain ID | 31337 |
| Vulnerable contracts | 6 |
| Corrected contracts | 6 |
| Auxiliary contracts | 1 |
| Total deployed contracts | 13 |
| Initial contract funding | 18 test ETH |
| Verified contract bytecodes | 13/13 |

Deployment addresses are retrieved from:

`broadcast/DeployEtherShield.s.sol/31337/run-latest.json`

### 12.3 Automated Deployment Validation

```bash
./script/validate-anvil.sh
```

This script verifies the local network, retrieves deployed addresses,
checks contract bytecode, displays balances and runs the complete
Forge test suite.

### 12.4 Automated Laboratory Demonstration

```bash
./script/demo.sh
```

The demonstration presents the six vulnerability categories separately:

- Reentrancy
- Access Control
- tx.origin
- Signature Replay
- Front-running / MEV
- Denial of Service

For each category, the vulnerable and corrected contract tests
are executed separately using Forge.

Fuzz and invariant tests are also executed.

### 12.5 Validation Results

| Metric | Observed Result |
|---|---:|
| Forge tests passed | 35 |
| Failed tests | 0 |
| Skipped tests | 0 |
| Test suites | 14 |
| Fuzz tests passed | 2 |
| Invariant properties passed | 3 |
| Invariant runs | 256 |
| Invariant calls per property | 128,000 |
| Invariant reverts | 0 |

These results were observed during local validation and should
be checked again after future code changes.

## 13. Reproduction Scope and Limitations

The current implementation combines global deployment on Anvil,
automated security testing in Forge and a dedicated transaction-based
Reentrancy demonstration.

The global deployment and automation scripts verify the presence
of all 13 deployed contracts and display their balances.

The Forge tests run in an isolated EVM environment and do not
directly modify contracts deployed on the persistent Anvil network.

**Anvil demonstration:** Reentrancy is deployed and exploited through transactions broadcast on the local Anvil network, with balances verified using Cast.

**Forge tests:** All six vulnerability categories are reproduced using automated tests in Forge's isolated local EVM.

The five additional categories are not currently accompanied by dedicated Anvil broadcast scripts. Their execution is demonstrated by their Forge tests.

Other limitations include:

- The scenarios are educational and do not represent every possible attack variant.
- Commit-Reveal does not eliminate all forms of MEV.
- The corrected DoS contract still contains a loop with a gas cost proportional to the number of recipients.
- The Signature Replay tests do not explicitly exercise cross-chain or cross-contract replay, even though the signed message includes the relevant domain identifiers.
- Successful tests do not prove the absence of every potential vulnerability.

## 14. Final Demonstration

The laboratory presentation follows these steps:

1. Present the project architecture and the six contract pairs.
2. Start the local Anvil blockchain.
3. Deploy all 13 contracts using DeployEtherShield.s.sol.
4. Verify deployed contracts and balances using validate-anvil.sh.
5. Run demo.sh to present the six security scenarios.
6. Present the dedicated Reentrancy demonstration described in Section 4.
7. Explain the vulnerabilities and their corrections.
8. Present the Slither findings and their classification.
9. Explain the remaining security limitations.

All operations must remain within the local laboratory environment.

Only local Anvil test accounts and fictional ETH are used.

This guide supports the EtherShield security audit and final
technical presentation.
