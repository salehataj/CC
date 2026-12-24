#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."

echo "========== CHECK MANAGED INVENTORY =========="

MANAGED_COUNT=$(
  .venv/bin/ansible-inventory \
    -i ansible/inventory/aws_ec2.aws_ec2.yml \
    --list | jq -er '._meta.hostvars | length'
)

echo "Managed instances discovered: $MANAGED_COUNT"

if [[ "$MANAGED_COUNT" -ne 2 ]]; then
  echo "ERROR: Expected exactly 2 managed instances."
  exit 1
fi

echo "========== CHECK DASHBOARD INVENTORY =========="

DASHBOARD_COUNT=$(
  .venv/bin/ansible-inventory \
    -i ansible/inventory/aws_dashboard.aws_ec2.yml \
    --list | jq -er '._meta.hostvars | length'
)

echo "Dashboard instances discovered: $DASHBOARD_COUNT"

if [[ "$DASHBOARD_COUNT" -ne 1 ]]; then
  echo "ERROR: Expected exactly 1 dashboard instance."
  exit 1
fi

echo "========== CONFIGURE MANAGED INSTANCES =========="

ANSIBLE_HOST_KEY_CHECKING=False \
  .venv/bin/ansible-playbook ansible/site.yml

echo "========== CONFIGURE DASHBOARD =========="

ANSIBLE_HOST_KEY_CHECKING=False \
  .venv/bin/ansible-playbook \
    -i ansible/inventory/aws_dashboard.aws_ec2.yml \
    ansible/dashboard.yml

echo "========== DEPLOYMENT COMPLETED SUCCESSFULLY =========="
