#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/infrastructure/terraform"
USER_DATA_DIR="${ROOT_DIR}/infrastructure/ec2/user-data"

echo "Running repository validation from ${ROOT_DIR}"

if command -v shellcheck >/dev/null 2>&1; then
  echo "Running shellcheck"
  shellcheck "${USER_DATA_DIR}"/*.tftpl
else
  echo "shellcheck not installed; skipping shell lint"
fi

if command -v terraform >/dev/null 2>&1; then
  echo "Running terraform fmt"
  terraform -chdir="${TF_DIR}" fmt -check -recursive

  echo "Running terraform init"
  terraform -chdir="${TF_DIR}" init -backend=false -input=false

  echo "Running terraform validate"
  terraform -chdir="${TF_DIR}" validate
else
  echo "terraform not installed; skipping terraform validation"
fi

echo "Validation complete"
