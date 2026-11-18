#!/usr/bin/env bash
# Local mirror of the Actions build job (minus Pages deploy).
# With Docker: deploy-gate runs in the same Playwright noble image as CI.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$ROOT_DIR"

SECONDS=0

export PW_SKIP_EXTREME_ZOOM_VISUAL=0
export ALL_SH_CLEAN="${ALL_SH_CLEAN:-0}"
export PW_WORKERS="${PW_WORKERS:-4}"
export LIGHTHOUSE_SKIP_BUILD=1

echo "=== Semgrep (contact worker) ==="
bash "$ROOT_DIR/scripts/contact_worker/semgrep.sh"

echo ""
echo "=== npm audit ==="
npm audit --audit-level=high

if command -v docker >/dev/null 2>&1; then
  echo ""
  echo "=== Deploy gate (Playwright CI image) ==="
  bash "$SCRIPT_DIR/run-in-playwright-image.sh" -- bash ./scripts/ci/deploy-gate.sh
else
  echo ""
  echo "=== Deploy gate on host (no docker) ==="
  bash "$SCRIPT_DIR/deploy-gate.sh"
fi

echo ""
echo "=== Pages build ==="
bash "$ROOT_DIR/scripts/web/build-pages.sh"

echo ""
echo "=== Sitemap verify ==="
bash "$ROOT_DIR/scripts/web/verify-sitemap.sh"

elapsed="$SECONDS"
elapsed_min=$((elapsed / 60))
elapsed_sec=$((elapsed % 60))

echo ""
echo "CI-local gate passed (deploy excluded)."
printf 'Total time: %dm %02ds (%ds)\n' "$elapsed_min" "$elapsed_sec" "$elapsed"
