#!/usr/bin/env bash
# Plan one stack against live Okta. Used by plan.yml and drift.yml.
# Exits 0 when nothing differs and 2 when something does (terraform's own codes).
# Any other code means the stack could not be checked.
set -euo pipefail

stack="${1:?usage: plan_stack.sh env/stack}"
: "${TF_STATE_BUCKET:?set the TF_STATE_BUCKET repository variable}"
: "${AWS_DEFAULT_REGION:?set the AWS_REGION repository secret}"
: "${TF_VAR_okta_client_id:?add the OKTA_API_CLIENT_ID repository secret}"
: "${TF_VAR_okta_private_key:?add the OKTA_API_PRIVATE_KEY repository secret}"

# Staging and prod stacks read the identity stack's state from the same bucket.
export TF_VAR_identity_state_bucket="${TF_VAR_identity_state_bucket:-$TF_STATE_BUCKET}"

cd "$(dirname "${BASH_SOURCE[0]}")/../../live/$stack"

# backend.hcl is never committed, so CI passes the same settings here.
terraform init -input=false -no-color \
  -backend-config="bucket=$TF_STATE_BUCKET" \
  -backend-config="key=okta/$stack/terraform.tfstate" \
  -backend-config="region=$AWS_DEFAULT_REGION" \
  -backend-config="encrypt=true"

terraform plan -input=false -no-color -detailed-exitcode
