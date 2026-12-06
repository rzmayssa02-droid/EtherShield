# EtherShield — Ethereum Fundamentals

## 1. Ethereum Virtual Machine (EVM)

The Ethereum Virtual Machine (EVM) is responsible for executing smart contracts.

In our project, we use Foundry to compile and test Solidity contracts and Anvil to run a local Ethereum blockchain.

## 2. Gas

Gas measures the computational resources required to execute operations on Ethereum.

In `SecureDoS.sol`, the gas cost of the distribution function increases with the number of recipients.

## 3. Storage

Storage allows smart contracts to maintain persistent data.

Examples from our project:

- `balances`: stores user balances.
- `usedNonces`: records used nonces to prevent signature replay.
- `pendingWithdrawals`: stores amounts owed to recipients.
- `commitments`: stores participant commitments.

## 4. Events

Events record important contract activities in transaction logs.

In `SecureAccessControl.sol`, the `OwnershipTransferred` event records changes to contract ownership.

## 5. msg.sender and tx.origin

- `msg.sender` represents the immediate caller of a function.
- `tx.origin` represents the account that originally initiated the transaction.

In `SecureTxOrigin.sol`, we use `msg.sender` instead of `tx.origin` to prevent unauthorized operations through intermediary contracts.

## 6. Payable Functions

The `payable` modifier allows functions to receive ETH.

Example from `SecureDoS.sol`:

```solidity
function fund() external payable {}
```

The amount of ETH received is accessible through `msg.value`.

## 7. Transactions

Ethereum transactions allow users to transfer ETH, deploy smart contracts and execute contract functions.

In our project, Anvil is used to deploy and interact with the Reentrancy contracts.

The Front-running tests demonstrate how transaction execution order can affect the result of a reward mechanism.

## 8. Digital Signatures

Digital signatures verify that a message was authorized by the holder of a corresponding private key.

In `SecureSignatureReplay.sol`, we use OpenZeppelin ECDSA for signature verification, together with nonces, expiration and domain separation to prevent signature replay.

## 9. Conclusion

These Ethereum fundamentals are applied throughout our smart contracts, vulnerability scenarios and security tests.

All experiments are performed in local Ethereum environments using test accounts and simulated ETH.