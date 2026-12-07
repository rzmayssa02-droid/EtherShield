#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

RPC_URL="http://127.0.0.1:8545"

echo "=== EtherShield - Anvil Validation ==="

if [ "$(cast chain-id --rpc-url "$RPC_URL")" != "31337" ]; then
    echo "ERROR: Local Anvil required"
    exit 1
fi

echo "Local Anvil: OK"

python3 - <<'PY'
import json
import subprocess

rpc = "http://127.0.0.1:8545"
path = "broadcast/DeployEtherShield.s.sol/31337/run-latest.json"

with open(path) as f:
    data = json.load(f)

count = 0

print("\n=== Deployed Contracts ===")

for tx in data["transactions"]:
    if tx["transactionType"] != "CREATE":
        continue

    name = tx["contractName"]
    address = tx["contractAddress"]

    code = subprocess.check_output(
        ["cast", "code", address, "--rpc-url", rpc],
        text=True
    ).strip()

    if code == "0x":
        raise SystemExit(f"{name}: NOT DEPLOYED")

    balance = subprocess.check_output(
        ["cast", "balance", address, "--ether",
         "--rpc-url", rpc],
        text=True
    ).strip()

    print(f"{name:30} OK  {balance} ETH")
    count += 1

if count != 13:
    raise SystemExit(f"Expected 13 contracts, found {count}")

print(f"\nDeployment validation: {count}/13")
PY

echo
echo "=== Security Tests ==="

forge test

echo
echo "=== Validation Completed ==="
