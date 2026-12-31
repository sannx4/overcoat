#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT_BIN:-godot}"
run_checked() {
  local log
  log="$(mktemp)"
  if ! "$@" >"$log" 2>&1; then cat "$log"; rm -f "$log"; return 1; fi
  cat "$log"
  if grep -Eq '(^|[[:space:]])(SCRIPT ERROR|ERROR):' "$log"; then rm -f "$log"; return 1; fi
  rm -f "$log"
}
run_checked "$godot_bin" --headless --path game --editor --import --quit
for test in bootstrap physics camera pointer gestures router dash leap redirect wall_kick comfort focus sensitivity scope shot_gate raycast dressing baseline_visual portrait_visual framing_visual frame_diagnostics trace_visual hit_regions round round_hud weapon_view loadout gesture_visuals move_guide vault_visual redirect_pips kick_trim hero_art weapon_art preferences duel foundry; do
  run_checked "$godot_bin" --headless --path game --script "res://tests/test_${test}.gd" -- --isolated-profile
done
run_checked "$godot_bin" --headless --path game --quit-after 30 -- --isolated-profile
(cd website && npm test && npm run test:components && npm run build)
