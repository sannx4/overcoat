# OVERCOAT — Visual Days 006–010

| Day | Implemented | Automated evidence |
|---|---|---|
| 006 | Focus ring, cancel cross, movement arrow with separate text labels and high-luminance palette | test_gesture_visuals: distinct shape/labels and contrast on dark background |
| 007 | Actual accepted world velocity projected into camera yaw as an arrow, no raw input-vector guessing; clears on reset | test_move_guide: accepted movement direction and projection; rejected dash cannot change guide |
| 008 | Low-vault clearance arc and elevation indicator driven by actual flight; bank limited to 2° airborne | test_vault_visual: elevation, horizon bound and gameplay aim unchanged |
| 009 | Filled or crossed outlined pips and numerical count for redirect charges; empty, partial and full states | test_redirect_pips: all states and bounds; existing redirect regression checks |
| 010 | Brass edges derived from each eligible wall_kick group's box collision geometry, with a rebuild method | test_kick_trim and test_dressing: tags determine 6 edges; removal refresh; no new collision |

The source remains portrait-first and uses the existing slate/brass/ivory noir palette. These are functional art-system changes with quantitative/structural automated evidence, not a rendered art sign-off. Check real rendered screenshots, contrast in context, thumb reach, screen cutouts and performance on device before closing the original visual checkboxes. The previous reference scenes still work and the browser lab is unchanged.

On graphical Godot, use F5 and capture baseline, aim, canceled, airborne, pip-empty and kick-surface frames. Record OS, renderer, revision and device. No invented image captures are provided.
