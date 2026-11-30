#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
output=${POKETMAISTER_WEB_OUTPUT:-build/web}
fvm flutter build web --no-web-resources-cdn --output "$output" "$@"
node tool/web_offline/prepare.mjs "$output"
