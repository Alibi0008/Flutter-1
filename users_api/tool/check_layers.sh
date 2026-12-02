#!/usr/bin/env bash
set -euo pipefail

bad_http=$(grep -rl "package:http" lib/ | grep -v -e "core/api" -e "_repository.dart" || true)
bad_material=$(grep -rl "package:flutter/material" lib/ | grep -e "_model.dart" -e "_repository.dart" -e "core/api" || true)

if [ -n "$bad_http" ]; then
  echo "Layer violation (package:http outside core/api or *_repository.dart):"
  echo "$bad_http"
  exit 1
fi

if [ -n "$bad_material" ]; then
  echo "Layer violation (package:flutter/material in model, repository, or core/api):"
  echo "$bad_material"
  exit 1
fi
