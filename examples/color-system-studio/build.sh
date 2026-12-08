#!/usr/bin/env bash
# Build the MoonBit → JS ESM bridge (studio.mjs) for the Color System Studio demo.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

# Resolve opraying/colors from the shared local registry, like scripts/tailwind-build.sh.
if [[ -z "${MOON_HOME:-}" && -d "../../mbt-platforms/local-registry/moon-home" ]]; then
  export MOON_HOME="$(cd "../../mbt-platforms/local-registry/moon-home" && pwd)"
fi

moon build --release --target js examples/color-system-studio
cp _build/js/release/build/examples/color-system-studio/color-system-studio.js \
   examples/color-system-studio/studio.mjs
echo "Built examples/color-system-studio/studio.mjs ($(wc -c < examples/color-system-studio/studio.mjs) bytes)"
