#!/usr/bin/env bash
# Builds ansible/inventory.ini from the Terraform output
set -euo pipefail
cd "$(dirname "$0")/.."

ips=$(terraform -chdir=terraform output -json server_public_ips |
  python3 -c 'import json,sys; print("\n".join(json.load(sys.stdin)))')

{
  echo "[web]"
  n=1
  for ip in $ips; do
    echo "web$n ansible_host=$ip"
    n=$((n + 1))
  done
  echo
  echo "[web:vars]"
  echo "ansible_user=ubuntu"
  echo "ansible_ssh_private_key_file=~/.ssh/techfest_key"
} > ansible/inventory.ini

cat ansible/inventory.ini
