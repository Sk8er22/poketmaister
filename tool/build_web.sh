#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
output=${POKETMAISTER_WEB_OUTPUT:-build/web}
fvm_cli=fvm
if [[ "$OSTYPE" == msys* ]]; then
  fvm_cli=fvm.bat
fi
for arg in "$@"; do
  case "$arg" in
    -t*|--target|--target=*|--flavor|--flavor=*|*.dart)
      echo "Web uses lib/main_prod.dart" >&2
      exit 2
      ;;
  esac
done
"$fvm_cli" flutter --version --machine | node tool/verify_sdk.mjs
"$fvm_cli" flutter build web --no-pub --no-web-resources-cdn \
  --output "$output" --target=lib/main_prod.dart "$@"
node tool/web_offline/prepare.mjs "$output"
