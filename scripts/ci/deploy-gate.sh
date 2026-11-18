#!/usr/bin/env bash
# Shared post-install gate: Playwright ensure → all.sh → Lighthouse.
# Pages build / sitemap stay with the caller so ASTRO_SITE (Actions) does not
# affect test builds. Used by Actions and local.sh (host or Playwright image).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$ROOT_DIR"

export PLAYWRIGHT_SKIP_OS_DEPS="${PLAYWRIGHT_SKIP_OS_DEPS:-1}"
export PW_SKIP_EXTREME_ZOOM_VISUAL="${PW_SKIP_EXTREME_ZOOM_VISUAL:-0}"

echo "=== Playwright (lockfile + browsers) ==="
bash "$SCRIPT_DIR/ensure-playwright.sh"

echo ""
echo "=== Quality gate (all.sh, full Playwright) ==="
PW_SKIP_EXTREME_ZOOM_VISUAL=0 bash "$ROOT_DIR/scripts/all.sh"

echo ""
echo "=== Lighthouse ==="
bash "$ROOT_DIR/scripts/web/lighthouse.sh"
