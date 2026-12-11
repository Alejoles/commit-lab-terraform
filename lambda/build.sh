#!/usr/bin/env bash
# Builds the Lambda binary expected by infra/main.tf (provided.al2023, arm64).
set -euo pipefail
cd "$(dirname "$0")"
CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -tags lambda.norpc -o bootstrap .
