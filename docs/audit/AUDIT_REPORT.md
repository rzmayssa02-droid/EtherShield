# EtherShield — Security Audit Report

**Project:** Ethereum Smart Contract Security & Exploitation Lab
**Prepared by:** Mayssa Rzouga and Ahmed Ben Rhouma
**Class:** ING-4-J-SSIRF-F
**Environment:** Local Ethereum — Foundry / Anvil

## 1. Project Overview

EtherShield is an educational laboratory focused on studying vulnerabilities in Ethereum smart contracts.

The project involves developing intentionally vulnerable Solidity contracts, reproducing their vulnerabilities, implementing fixes, and verifying their effectiveness.

Six categories are studied: Reentrancy, Access Control, `tx.origin`, Signature Replay, Front-running/MEV, and Denial of Service.

All experiments are restricted to local Ethereum environments using test accounts and simulated ETH.

### 1.1 Audit Objectives

The objectives of the audit are to:

- Identify the root causes of the vulnerabilities.
- Demonstrate their impact using Forge tests.
- Examine the results of Slither static analysis.
- Verify the implemented security protections.
- Present the limitations that remain after remediation.

## 2. Scope and Methodology

### 2.1 Audited Contracts

| Vulnerability | Vulnerable Contract | Corrected Contract |
| --- | --- | --- |
| Reentrancy | `VulnerableVault.sol` | `SecureVault.sol` |
| Access Control | `VulnerableAccessControl.sol` | `SecureAccessControl.sol` |
| `tx.origin` | `VulnerableTxOrigin.sol` | `SecureTxOrigin.sol` |
| Signature Replay | `VulnerableSignatureReplay.sol` | `SecureSignatureReplay.sol` |
| Front-running / MEV | `VulnerableFrontRunning.sol` | `SecureFrontRunning.sol` |
| Denial of Service | `VulnerableDoS.sol` | `SecureDoS.sol` |

All twelve contracts are located in the `src/` directory.

### 2.2 Technical Environment

| Tool | Purpose |
| --- | --- |
| Solidity | Smart contract development |
| Foundry / Forge | Compilation and security testing |
| Anvil | Local Ethereum blockchain |
| Cast | Verification of deployed contracts |
| Slither | Static analysis |
| OpenZeppelin Contracts v5.4.0 | Secure ECDSA signature verification |
| Git / GitHub | Version control and collaboration |

The latest verified compilations used Solidity 0.8.39. Slither analyses were performed using 102 detectors.

### 2.3 Audit Methodology

For each vulnerability, we examined the vulnerable contract, identified its root cause, and then used Forge tests to reproduce the unsafe behavior.

We subsequently reviewed the corrected contract and its tests to verify that the attack scenario was blocked.

The Slither findings were classified in `docs/audit/TRIAGE.md`.

The severity levels presented in this report are qualitative assessments based on the laboratory scenarios. They are not calculated using CVSS.

## 3. Vulnerability Summary

| ID | Vulnerability | Estimated Severity | Status of Tested Scenario |
| --- | --- | --- | --- |
| ES-01 | Reentrancy | Critical | Remediated |
| ES-02 | Broken Access Control | High | Remediated |
| ES-03 | `tx.origin` Authentication | Medium | Remediated |
| ES-04 | Signature Replay | High | Remediated |
| ES-05 | Front-running / MEV | Medium | Direct attack mitigated |
| ES-06 | Denial of Service | Medium | Recipient-induced blocking remediated |

All six vulnerable scenarios were reproduced using Forge tests.

The corrected versions block the behaviors studied. This validation does not guarantee the absence of other vulnerabilities.

## 4. Detailed Vulnerability Analysis

### 4.1 ES-01 — Reentrancy

**Estimated severity:** Critical

**Contracts:** `VulnerableVault.sol` / `SecureVault.sol`

**Description and Root Cause**

In `VulnerableVault.withdraw()`, the contract performs an external transfer before resetting the caller's recorded balance to zero.

A malicious contract can call `withdraw()` again from its `receive()` function before the balance is updated.

This sequence violates the Checks-Effects-Interactions pattern.

**Impact**

Reentrancy allows multiple withdrawals against the same recorded balance. In the tested scenario, the attacker drains the vault, which also contains a victim's funds.

**Proof of Exploitation**

**Test:** `test_ReentrancyDrainsVault()`

Observed results:

- Victim's deposit: 5 ETH.
- Attacker's deposit: 1 ETH.
- Final attacker contract balance: 6 ETH.
- Final vulnerable vault balance: 0 ETH.
- Victim's recorded balance remains: 5 ETH.

The vulnerability was also reproduced on Anvil using the DeployReentrancy.`s.sol` and ExploitReentrancy.`s.sol` scripts.

**Slither Result**

The `reentrancy-eth` detector reports a finding in the analysis of VulnerableVault.

**Remediation**

SecureVault applies the Checks-Effects-Interactions pattern: the balance is updated before the external transfer.

**Validation**

The `test_ReentrancyIsBlocked()` and `test_NormalWithdrawalWorks()` tests pass.

The SecureVault fuzz tests and invariants provide additional validation of the vault's behavior.

The `reentrancy-eth` finding no longer appears in the analysis of the corrected contract.

**Residual Limitation**

External calls still require careful review as the contract evolves. The result of the external call is checked, but the protection must be reassessed if new functions are added.

### 4.2 ES-02 — Broken Access Control

**Estimated severity:** High

**Contracts:** `VulnerableAccessControl.sol` / `SecureAccessControl.sol`

**Description and Root Cause**

In the vulnerable contract, the `changeOwner()` function does not verify the caller's identity.

Consequently, any user can change the contract owner.

**Impact**

An attacker can take over the owner role and use functions restricted to that role.

In the studied scenario, the attacker can subsequently modify `withdrawalFeeBps` to 1,000 basis points, equivalent to 10%.

**Proof of Exploitation**

**Test:** `test_UnauthorizedOwnershipTakeover()`

The test verifies that an unauthorized account can:

1. Become the contract owner.
2. Call `setWithdrawalFee()`.
3. Set `withdrawalFeeBps` to 1,000.

**Slither Result**

Slither reports `missing-zero-check`, but it does not directly detect the missing access restriction on `changeOwner()`.

This vulnerability is confirmed through code review and the Forge test.

**Remediation**

SecureAccessControl uses the onlyOwner modifier to protect sensitive operations.

The contract also rejects the zero address during ownership transfers and emits the OwnershipTransferred event.

**Validation**

The following tests pass:

- `test_UnauthorizedOwnershipBlocked()`
- `test_UnauthorizedFeeChangeBlocked()`
- `test_AuthorizedOwnerCanUpdate()`
- `test_ZeroAddressRejected()`

**Residual Limitation**

The security of administrative operations still depends on protecting the owner's account. The laboratory does not implement a multisignature system or a recovery mechanism for a compromised administrator account.

### 4.3 ES-03 — `tx.origin` Authentication

**Estimated severity:** Medium

**Contracts:** `VulnerableTxOrigin.sol` / `SecureTxOrigin.sol`

**Description and Root Cause**

VulnerableTxOrigin uses `tx.origin` to verify authorization for a sensitive operation.

However, `tx.origin` represents the externally owned account that initiated the transaction, rather than the immediate caller of the function.

An intermediary contract can exploit this difference.

**Impact**

If the owner executes a transaction through a malicious contract, that contract can call `setWithdrawalFee()` while satisfying the authorization check based on `tx.origin`.

**Proof of Exploitation**

**Test:** `test_TxOriginAuthorizationBypass()`

An attacker contract calls `setWithdrawalFee(1000)` after being invoked during a transaction initiated by the owner.

The test confirms that the parameter is set to 1,000.

**Slither Result**

The `tx-origin` detector reports a finding in the vulnerable contract.

**Remediation**

SecureTxOrigin uses `msg.sender` in the onlyOwner modifier to verify the immediate caller.

**Validation**

- `test_TxOriginAttackBlocked()`
- `test_UnauthorizedUserBlocked()`
- `test_OwnerCanUpdateFee()`

The tests pass, and Slither no longer reports `tx-origin` in the corrected contract.

**Residual Limitation**

Authorization based on `msg.sender` does not prevent operations performed using an owner account that has actually been compromised.

### 4.4 ES-04 — Signature Replay

**Estimated severity:** High

**Contracts:** `VulnerableSignatureReplay.sol` / `SecureSignatureReplay.sol`

**Description and Root Cause**

The vulnerable contract accepts a cryptographic signature authorizing a payment without recording whether that authorization has already been used.

There is neither a single-use nonce nor an expiration deadline.

The same signature can therefore be submitted multiple times.

**Impact**

Each reuse of the signature can trigger an additional payment, subject to the funds available in the contract.

**Proof of Exploitation**

**Test:** `test_SignatureReplayAttack()`

In the test:

- The contract is initially funded with 5 ETH.
- A valid signature authorizes a payment of 1 ETH.
- The same signature is used twice.
- The recipient receives 2 ETH.
- The contract retains 3 ETH.

**Slither Result**

Slither does not directly report the replay vulnerability. Its identification relies on manual analysis and the exploitation test.

**Remediation**

SecureSignatureReplay uses:

- A nonce recorded in `usedNonces`.
- An expiration deadline (deadline).
- The contract address and Chain ID in the signed message.
- The OpenZeppelin `ECDSA.tryRecover()` function.

The message uses the Ethereum Signed Message prefix and a custom hashing format. The contract does not implement EIP-712.

**Validation**

Seven SecureSignatureReplay tests passed, including:

- `test_SignatureReplayBlocked()`
- `test_NewNonceWorks()`
- `test_InvalidSignatureRejected()`
- `test_ExpiredSignatureRejected()`
- `test_DeadlineCannotBeModified()`
- `test_MalleableSignatureRejected()`

The last test also verifies that non-canonical ECDSA signatures are rejected.

**Residual Limitation**

Cross-contract and cross-chain domain separation is included in the message calculation, but the current tests do not include an explicit replay scenario across two contracts or two chains.

### 4.5 ES-05 — Front-running / MEV

**Estimated severity:** Medium

**Contracts:** `VulnerableFrontRunning.sol` / `SecureFrontRunning.sol`

**Description and Root Cause**

In VulnerableFrontRunning, the `submitAnswer()` function allows a participant to claim a reward by submitting the correct answer.

The first valid call receives the reward. The contract does not provide a prior commitment phase.

The execution order therefore determines the winner.

**Impact**

An attacker who knows the correct answer can claim the reward before the legitimate user if the attacker's transaction is executed first.

**Proof of Exploitation**

The following tests were executed:

- `test_AliceWinsWhenFirst()`
- `test_AttackerWinsWhenFirst()`

They demonstrate that either Alice or the attacker receives the 1 ETH reward, depending on the order of the calls.

These tests simulate execution ordering. They do not directly reproduce the monitoring of a public mempool.

**Slither Result**

Slither does not directly detect this business logic vulnerability.

**Remediation**

SecureFrontRunning uses a Commit-Reveal mechanism.

During the first phase, each participant records a cryptographic commitment bound to their address, answer, and secret.

The answer and secret are then disclosed during the second phase.

**Validation**

The secure contract tests verify, among other things:

- Successful execution of a valid reveal.
- Rejection of a premature reveal.
- Rejection of a reveal based on a copied commitment.
- Rejection of an incorrect secret.
- Rejection of late commitments.
- Prevention of double reward claims.

All six tests of the secure contract pass.

**Residual Limitation**

The first participant to correctly reveal their answer still receives the reward.

Commit-Reveal blocks the direct commitment-copying attack in the tested scenario, but it does not eliminate all censorship or reveal-ordering risks.

### 4.6 ES-06 — Denial of Service

**Estimated severity:** Medium

**Contracts:** `VulnerableDoS.sol` / `SecureDoS.sol`

**Description and Root Cause**

The `distribute()` function in VulnerableDoS performs multiple ETH transfers within a loop.

Each transfer must succeed for the transaction to complete successfully.

If a recipient is a contract that rejects incoming ETH, the entire transaction reverts.

**Impact**

A single recipient can prevent other beneficiaries from receiving their funds.

**Proof of Exploitation**

**Test:** `test_RevertingRecipientBlocksDistribution()`

The scenario involves three recipients, including a contract that rejects ETH transfers.

Observed results:

- `distribute()` reverts.
- Both legitimate beneficiaries receive 0 ETH.
- All 3 ETH remain in the contract.
- The distributed state remains false.

**Slither Result**

The `calls-loop` detector identifies external calls performed within the loop.

**Remediation**

SecureDoS applies the Pull Payment pattern.

The distribution function records the amounts owed, and each beneficiary can subsequently withdraw their funds independently.

**Validation**

- `test_RevertingRecipientDoesNotBlockOthers()`
- `test_DoubleWithdrawalBlocked()`

The tests confirm that both legitimate beneficiaries can withdraw 1 ETH each, even if the malicious recipient rejects its own payment.

**Residual Limitation**

The corrected contract's `distribute()` function still contains a loop over all recipients.

Its gas cost increases with the size of the recipient list. A sufficiently large list could make distribution impossible within the network's gas limits.

## 5. Slither Analysis Summary

The analyses were performed separately on the vulnerable and corrected contracts.

| Vulnerability | Vulnerable Contract Findings | Corrected Contract Findings |
| --- | --- | --- |
| Reentrancy | 3 | 2 |
| Access Control | 2 | 1 |
| `tx.origin` | 3 | 2 |
| Signature Replay | 4 | 6 |
| Front-running / MEV | 3 | 4 |
| Denial of Service | 5 | 3 |
| Total | 20 | 18 |

These 38 results represent occurrences reported by Slither, not 38 confirmed vulnerabilities.

The `reentrancy-eth` and `tx-origin` detectors directly correspond to vulnerabilities demonstrated by the tests.

The `calls-loop` detector highlights the pattern of external calls within a loop involved in the DoS scenario.

Other findings include:

- `low-level-calls`: low-level calls requiring contextual analysis.
- `arbitrary-send-eth`: transfers to variable recipients.
- timestamp: reliance on block timestamps.
- `solc-version`: warnings regarding permitted Solidity versions.
- `immutable-states` and `cache-array-length`: possible optimizations.
- assembly and `unused-return`: elements detected during the analysis of ECDSA verification with OpenZeppelin.

The detailed classification and justification of these findings are provided in `docs/audit/TRIAGE.md`.

## 6. Test Results and Validation

The latest complete execution of `forge test` observed on the main branch produced the following results:

| Verification | Result |
| --- | --- |
| Test suites | 14 |
| Passed tests | 35 |
| Failed tests | 0 |
| SecureVault fuzz tests | 2 passed |
| SecureVault invariants | 3 passed |
| Invariant calls | 128,000 |
| SecureSignatureReplay tests | 7 passed |

The tests cover the six attacks, their corresponding fixes, and the normal operation of several secure contracts.

Fuzzing and invariant testing were developed primarily for SecureVault.

Validation is performed in Forge's local EVM. An additional Reentrancy demonstration was conducted on Anvil using broadcast transactions and balances verified with Cast.

The `docs/REPRODUCTION.md` guide provides the commands required to reproduce the scenarios.

## 7. General Audit Limitations

The results of this audit are limited to the laboratory contracts and the scenarios studied.

The main limitations identified are:

- The tests do not represent every possible condition of a public Ethereum network.
- Slither does not automatically detect all business logic vulnerabilities.
- The Commit-Reveal mechanism does not eliminate all MEV opportunities.
- The Pull Payment pattern used in SecureDoS retains a distribution cost that depends on the number of recipients.
- The cross-contract and cross-chain protections against Signature Replay have not been covered by dedicated tests.
- The security of administrative functions depends on protecting the owner's keys.
- Compiler version warnings should be considered as the project evolves.

The vulnerable contracts are retained for educational purposes only and must not be deployed in production.

## 8. Conclusion

The EtherShield project allowed us to reproduce six categories of Ethereum smart contract vulnerabilities and study their remediation mechanisms.

Slither static analysis identified several unsafe patterns. Forge tests confirmed the vulnerabilities, including those not directly detected by the tool.

The corrected versions block the scenarios studied through different security protections: Checks-Effects-Interactions, access control, `msg.sender`, nonces and ECDSA signatures, Commit-Reveal, and Pull Payment.

The results demonstrate the effectiveness of the fixes within the scope of the laboratory while highlighting the remaining limitations.

All contracts, tests, Slither analyses, and reproduction instructions are stored in the project's GitHub repository.

**Repository:** https://github.com/rzmayssa02-droid/EtherShield

## 9. Internal Project References

- `src/`: vulnerable and corrected contracts.
- `test/`: exploitation and regression tests.
- `script/`: Reentrancy deployment and exploitation scripts on Anvil.
- `docs/REPRODUCTION.md`: reproduction guide.
- `docs/audit/TRIAGE.md`: classification of Slither findings.
- `docs/audit/*-slither.txt`: static analysis results.

This report applies exclusively to the EtherShield educational scope and the validations performed in the project's local environments.
