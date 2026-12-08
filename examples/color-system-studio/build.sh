#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
moon build --release --target js examples/color-system-studio
cp _build/js/release/build/examples/color-system-studio/color-system-studio.js \
   examples/color-system-studio/studio.mjs
echo "Built examples/color-system-studio/studio.mjs ($(wc -c < examples/color-system-studio/studio.mjs) bytes)"
