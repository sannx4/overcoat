# Verification report — 28 December 2026

## Native Godot 4.8 stable
All of the following were run in the build environment.

| Check | Result |
|---|---|
| Editor import and launch of Main scene, headless | PASS, no script errors |
| Bootstrap test | PASS, 0 failures; portrait viewport remains 540 × 960 across 800 × 600 and 360 × 640 window resize; input map and 60 Hz tick |
| Capsule physics test | PASS, 3 repeated drops, 0 failures; final floor-contact center y = 0.861 m (expected ≈ 0.86 m) |
| Camera test | PASS, 0 failures; yaw wrapping, pitch ±80°, horizontal unit direction, separate view model |
| Pointer test | PASS, 0 failures; pointer ownership, cancellation, monotonic timestamp, trace limit, mouse ID |
| Gesture fixture suite | PASS, 15/15 |
| Router integration | PASS, 0 failures; real Godot synthetic screen-touch, drag, mouse and focus notifications reach recorder, state machine and camera |

Fixture cases: quick swipe; swipe/hold/aim/release; cancel aiming; ignore secondary finger; long press without swipe; dead-zone edge; just before threshold; duplicate release; jitter tolerance; accumulated drift resets hold; cancel tracking; mouse pointer; release crosses swipe zone; reuse pointer after cancel; out-of-order timestamp.

## React website
- `npm test`: 17/17 cases passed (same shared 15 fixtures + custom threshold/camera and bounded trace/secondary ownership cases).
- `npm run build`: Vite production build succeeded; source and built website included.
- `npm run test:browser`: Chromium headless with WebGL software rendering succeeded. Verified desktop 1440 px, mobile 390 px and 320 px responsive widths (no horizontal overflow), three simulations, keyboard R reset and Escape cancellation, actual mouse drag/hold, emulated touch drag/hold, handedness control, threshold slider, menu navigation. No page errors or failed HTTP responses in the tested new lab.
- Screenshots inspected at desktop and mobile sizes. Reduced motion test on mobile; normal animated desktop tested too.

## Fresh checkout test
Restored the local Git bundle into a new empty directory. Godot imported and launched without script errors. A clean `npm ci` using the committed lockfile succeeded, followed by 17/17 JS tests and a successful production build.

## Reproduce
Run tools/verify.sh or tools/verify.ps1 after npm ci, and the browser smoke test as described in README.md.

## Limits
No physical Android/iOS hardware or Android SDK available; no device performance/FPS benchmark, APK signing or store submission. The Godot tests are headless, not a visual hardware validation. The browser preview uses an independently implemented Three.js scene and matching gesture logic; it is not an exported Godot build. Dash and shot intents are deliberately not physics movement or combat. The legacy prototype is included as a separate, unchanged prior artifact and was not covered by this new lab's browser smoke tests. Local Git history is bundled, not pushed remotely. The tests reduce known defects; no guarantee of zero bugs.
