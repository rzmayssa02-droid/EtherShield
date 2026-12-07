
#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

RPC_URL="http://127.0.0.1:8545"

echo "========================================"
echo "       ETHERSHIELD - SECURITY LAB"
echo "========================================"

echo
echo "=== 1. Local Ethereum Network ==="

CHAIN_ID=$(cast chain-id --rpc-url "$RPC_URL")

if [ "$CHAIN_ID" != "31337" ]; then
    echo "ERROR: Local Anvil network required"
    exit 1
fi

echo "Chain ID: $CHAIN_ID"
echo "Block number: $(cast block-number --rpc-url "$RPC_URL")"

echo
echo "=== 2. Deployed Smart Contracts ==="

python3 - <<'PY'
import json
import subprocess

rpc = "http://127.0.0.1:8545"
path = "broadcast/DeployEtherShield.s.sol/31337/run-latest.json"

with open(path) as f:
    data = json.load(f)

count = 0

for tx in data["transactions"]:
    if tx["transactionType"] != "CREATE":
        continue

    name = tx["contractName"]
    address = tx["contractAddress"]

    code = subprocess.check_output(
        ["cast", "code", address, "--rpc-url", rpc],
        text=True
    ).strip()

    balance = subprocess.check_output(
        ["cast", "balance", address, "--ether",
         "--rpc-url", rpc],
        text=True
    ).strip()

    if code == "0x":
        raise SystemExit(f"ERROR: {name} not deployed")

    print(f"{name:30} {balance:>5} ETH  [OK]")
    count += 1

if count != 13:
    raise SystemExit("Unexpected contract count")

print(f"\nVerified contracts: {count}/13")
PY

run_scenario() {
    echo
    echo "========================================"
    echo "$1"
    echo "========================================"

    echo
    echo "--- Vulnerable contract tests (Forge) ---"
    forge test --match-contract "^${2}$" -vv

    echo
    echo "--- Corrected contract tests (Forge) ---"
    forge test --match-contract "^${3}$" -vv

    echo
    echo "Scenario validation: PASSED"
}

run_scenario \
    "3. REENTRANCY" \
    "VulnerableVaultTest" \
    "SecureVaultTest"

run_scenario \
    "4. ACCESS CONTROL" \
    "VulnerableAccessControlTest" \
    "SecureAccessControlTest"

run_scenario \
    "5. TX.ORIGIN" \
    "VulnerableTxOriginTest" \
    "SecureTxOriginTest"

run_scenario \
    "6. SIGNATURE REPLAY" \
    "VulnerableSignatureReplayTest" \
    "SecureSignatureReplayTest"

run_scenario \
    "7. FRONT-RUNNING / MEV" \
    "VulnerableFrontRunningTest" \
    "SecureFrontRunningTest"

run_scenario \
    "8. DENIAL OF SERVICE" \
    "VulnerableDoSTest" \
    "SecureDoSTest"

echo
echo "========================================"
echo "9. ADVANCED SECURITY TESTING"
echo "========================================"

forge test --match-contract SecureVaultFuzzTest -vv

forge test --match-contract SecureVaultInvariantTest -vv

echo
echo "========================================"
echo "           FINAL SUMMARY"
echo "========================================"

echo "Local Anvil network:       OK"
echo "Main smart contracts:      12"
echo "Auxiliary contracts:       1"
echo "Vulnerability categories:  6"
echo "Forge security scenarios:  PASSED"
echo "Fuzz testing:              PASSED"
echo "Invariant testing:         PASSED"

echo
echo "EtherShield validation completed."
