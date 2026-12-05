#!/usr/bin/env bash
set -euo pipefail

# R10: package:http may only be imported in lib/core/api/* and *_repository.dart
HTTP_VIOLATIONS=$(grep -rl "package:http" lib/ 2>/dev/null | grep -vE '^lib/core/api/|_repository\.dart$' || true)
if [ -n "$HTTP_VIOLATIONS" ]; then
  echo "ERROR: Disallowed package:http import in:"
  echo "$HTTP_VIOLATIONS"
  exit 1
fi

# R38 / F13: No print() calls anywhere in lib/
PRINT_VIOLATIONS=$(grep -rnE '\bprint\s*\(' lib/ 2>/dev/null || true)
if [ -n "$PRINT_VIOLATIONS" ]; then
  echo "ERROR: Disallowed print() call in:"
  echo "$PRINT_VIOLATIONS"
  exit 1
fi

# R6 / F13: No empty catch (e) {} anywhere in lib/
EMPTY_CATCH=$(grep -rnE 'catch\s*\([^)]*\)\s*\{\s*\}' lib/ 2>/dev/null || true)
if [ -n "$EMPTY_CATCH" ]; then
  echo "ERROR: Empty catch block in:"
  echo "$EMPTY_CATCH"
  exit 1
fi

# R41: fromEnvironment may only appear in lib/core/env.dart
ENV_VIOLATIONS=$(grep -rl "fromEnvironment" lib/ 2>/dev/null | grep -vE '^lib/core/env\.dart$' || true)
if [ -n "$ENV_VIOLATIONS" ]; then
  echo "ERROR: Disallowed fromEnvironment usage in:"
  echo "$ENV_VIOLATIONS"
  exit 1
fi
