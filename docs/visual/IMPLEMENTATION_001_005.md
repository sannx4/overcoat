# OVERCOAT — Visual Days 001–005 implementation

Base: the existing Day 016 foundation (movement, gesture states, aiming, shots
and occlusion). These changes are presentation and verification work, not new
combat systems. No change to movement physics, touch ownership, shot gating,
collision layers or the arena's physical geometry.

| Visual day | Implemented | Evidence / remaining sign-off |
| --- | --- | --- |
| 001 | Fixed neutral floor/light, 64° camera, neutral shadow reference and original noir art direction | Neutral scene structural test; PNG capture pending graphical device |
| 002 | 540×960 layout with logical margins L/R 24, top 32, bottom 40; scaled HUD, exact central reticle, responsive 9:16 web surface | Safe geometry tested at 540×960, 405×720, 360×640 and additional insets; physical notch/hand reach and browser screenshot pending |
| 003 | Standalone non-colliding door opening 2.10×1.05 m, actual player capsule 1.72 m × 0.64 m and eye line 1.48 m | Reads real Player scene, verifies proportions and projected label anchor positions |
| 004 | Toggleable diagnostics: collision orientation vs actual view yaw/pitch, comfort-only bank, plan direction | Automated test rotates camera, verifies unchanged body and gameplay aim with visual roll; view inspection pending |
| 005 | Contrast-aware thin dual-stroke trail, small endpoints, finite/duplicate filtering in native + web; dark/bright test plate | Native geometry and luminance test; web contrast and styling checks; screenshot pending |

## Run the reference scenes

Open `game/project.godot` with Godot 4.8 (version used for verification).
From the FileSystem panel open the desired scene and press F6 (Run Current
Scene). F5 remains the actual practice arena. No new gameplay menu is required.

- `game/scenes/VisualBaseline.tscn` — neutral floor, light, shadow cube.
- `game/scenes/VisualFraming.tscn` — doorway, measured capsule, eye line.
- `game/scenes/TraceContrast.tscn` — same native touch-trace painter on dark
  and bright examples.

In the arena, press **V** to show/hide the frame diagnostics and safe outline,
then I/J/K/L to look. The readout deliberately hides while aiming so it does not
clutter the scope. On touch-only builds the developer may toggle the exported
`show_frame_diagnostics` property on Overlay/GestureHUD. The web lab contains
a collapsible Camera framing diagnostics readout. Handedness changes guide
placement only, never direction.

Additional native safe insets can be set on GestureHUD as logical pixels
(left, top, right, bottom). These are design margins, **not** a certification
of every Android cutout or iPhone safe area. The web uses CSS safe-area
environment values and keeps the underlying touch/cancel geometry unchanged.
Actual devices still need inspection.

## Capture the actual render (Windows CMD)

Run from `F:\overcoat` with a graphical Godot session, not `--headless`:

```cmd
godot --path game --resolution 540x960 --script res://tools/capture_visual.gd -- "%CD%\docs\visual\day-001-neutral.png"
godot --path game --resolution 540x960 --script res://tools/capture_visual.gd -- "%CD%\docs\visual\day-003-framing.png" res://scenes/VisualFraming.tscn
godot --path game --resolution 540x960 --script res://tools/capture_visual.gd -- "%CD%\docs\visual\day-005-contrast.png" res://scenes/TraceContrast.tscn
```

On macOS/Linux substitute absolute paths such as `"$PWD/docs/visual/day-001-neutral.png"`.
If Godot is not on PATH, use the executable's absolute path. Capture fails
clearly for dummy/headless rendering or an unexpected framebuffer size.
Inspect the produced PNGs and save OS, GPU, renderer and revision. Frame checks
are not a substitute for looking at the rendered labels/contrast.

## Verification

- Godot 4.8 headless: existing 17 suites and five visual suites, editor import
  and main-scene smoke.
- Web: 35 Node tests (including two visual trace tests), SSR component check
  and Vite production build.
- Headless screenshot rejection: checked exit 2, no image created.
- End-to-end Playwright browser smoke: attempted, blocked because the Chromium
  executable is unavailable. Run after `npm ci`, `npx playwright install chromium`
  and `npm run build` in website; then `npm run test:browser`.
- Native rendered screenshots, visual sign-off and phone performance are
  intentionally pending: no graphical display/rendering driver here.

No PBR texture set, planar reflection, bloom, volumetric light or final color
grading is claimed in Days 001–005. These are foundation studies; later visual
days should add those effects with measurable mobile performance budgets.
