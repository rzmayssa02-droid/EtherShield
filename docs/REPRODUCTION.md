# EtherShield - Reentrancy Reproduction Guide

This guide explains how to deploy and test the
Reentrancy vulnerability on a local Anvil network.

All experiments use fictional ETH and test accounts.

## 1. Requirements

- Git
- Foundry: Forge, Cast and Anvil
- Ubuntu or WSL2

Clone the project:

```bash
git clone --recurse-submodules https://github.com/rzmayssa02-droid/EtherShield.git
cd EtherShield
```

Check the project:

```bash
forge build
forge fmt --check
forge test
```

## 2. Start the local network

In terminal 1:

```bash
anvil --host 127.0.0.1 --port 8545 --chain-id 31337
```

Keep Anvil running.

In terminal 2:

```bash
cast chain-id --rpc-url http://127.0.0.1:8545
```

Expected result: 31337.

## 3. Deploy the contracts

Run on a fresh Anvil network:

```bash
forge script script/DeployReentrancy.s.sol:DeployReentrancy \
  --rpc-url http://127.0.0.1:8545 \
  --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  --unlocked \
  --broadcast \
  -vv
```

The script deploys VulnerableVault and SecureVault.

Save both addresses displayed in the output.

## 4. Configure contract addresses

In terminal 2, run:

```bash
read -r -p "VulnerableVault address: " VULNERABLE_VAULT
read -r -p "SecureVault address: " SECURE_VAULT

export VULNERABLE_VAULT SECURE_VAULT
```

Paste the addresses obtained during deployment.

## 5. Reproduce the attack

First, simulate the attack without broadcasting:

```bash
forge script script/ExploitReentrancy.s.sol:ExploitReentrancy \
  --rpc-url http://127.0.0.1:8545 \
  --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  -vv
```

Then execute it on Anvil:

```bash
forge script script/ExploitReentrancy.s.sol:ExploitReentrancy \
  --rpc-url http://127.0.0.1:8545 \
  --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  --unlocked \
  --broadcast \
  -vv
```

Expected results:

| Result | VulnerableVault | SecureVault |
|---|---|---|
| Vault balance | 0 ETH | 5 ETH |
| Attacker contract balance | 6 ETH | 1 ETH |
| Successful reentries | 5 | 0 |

These are the results observed during our local
demonstration.

## 6. Verify on-chain balances

```bash
RPC=http://127.0.0.1:8545

cast balance "$VULNERABLE_VAULT" --ether --rpc-url "$RPC"
cast balance "$SECURE_VAULT" --ether --rpc-url "$RPC"
```

Check the recorded balance owed to the depositor:

```bash
VICTIM=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266

cast call "$VULNERABLE_VAULT" \
  "balances(address)(uint256)" "$VICTIM" \
  --rpc-url "$RPC"

cast call "$SECURE_VAULT" \
  "balances(address)(uint256)" "$VICTIM" \
  --rpc-url "$RPC"
```

The vulnerable vault owes 5 ETH but holds 0 ETH.

The secure vault still holds the 5 ETH owed to
the depositor.

## 7. Security explanation

VulnerableVault sends ETH before updating the
user's recorded balance. The attacker uses a
receive callback to call withdraw repeatedly.

SecureVault updates the recorded balance before
the external call, following the
Checks-Effects-Interactions pattern.

## 8. Limitations

- The demo runs only on a local test network.
- The attack script requires freshly deployed,
  empty vaults.
- For another run, restart Anvil and redeploy.
- No real private keys or funds are used.
- Successful tests do not guarantee that every
  possible vulnerability has been eliminated.

The remaining EtherShield vulnerabilities are
covered by their own tests and will be added
to the complete reproduction documentation.
