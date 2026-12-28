# Verification report — Days 001–010 (28 December 2026)

## Native implementation
Tested with Godot 4.8.stable.official and GDScript. Headless tests use actual Godot CharacterBody3D, StaticBody3D, the input router, and collision response where noted. The main scene imports and launches headlessly with no script errors.

| Suite | Result |
|---|---|
| Day 002 bootstrap + resizing | PASS, 0 failures |
| Day 003 capsule drop | PASS, 3 drops, 0 failures; floor center y=0.861 m |
| Day 004 camera | PASS, 0 failures |
| Day 005 pointer | PASS, 0 failures |
| Day 006 gesture fixtures | PASS, 15/15 |
| Router integration | PASS, 0 failures |
| Day 007 swipe-to-dash | PASS, 20/20 |
| Day 008 leap arcs | PASS, 24/24 |
| Day 009 redirect charges | PASS, 14/14 |
| Day 010 wall kick + collision response | PASS, 17/17 |

Total new native assertions: **75/75**, in addition to the earlier regression suites.

### Measured normal vault results
| Physics rate (Hz) | Render cap (FPS) | Air time (s) | Peak above origin (m) | Horizontal travel (m) |
|---:|---:|---:|---:|---:|
| 30 | 30 | 0.433 | 0.488 | 4.559 |
| 60 | 60 | 0.467 | 0.523 | 4.619 |
| 120 | 120 | 0.483 | 0.541 | 4.648 |

At fixed 60 Hz physics, independently imposing render caps of 30, 60 and 120 FPS measured the same 0.467 s airborne duration and stable landing. These are simulated headless timings on a level test floor, not physical-device performance measurements.

Default limits: 0.56 m target height, 13 m/s speed cap, 5 m impulse travel budget. Normal tested peak/travel are within those limits. Third redirect is rejected prior to landing; real designated wall produces one kick, repeat contact cannot produce a second, ordinary wall blocks and real blocked corner rejects kick.

## Browser
- `npm test`: 23/23 tests passed (17 previous gesture cases plus six new movement cases covering solver, vault bounds across rates, redirects, wall kick, obstacles, corners and reset).
- Production Vite build succeeded.
- Chromium headless WebGL browser smoke: actual rendered camera movement, both scripted drills, real mouse/touch emulation, hold/aim, cancellation, reset shortcut, threshold slider, navigation. Desktop 1440 px, mobile 390 and 320 px no horizontal overflow. No page errors or failed HTTP requests in the tested lab.
- Existing UI libraries remain integrated: React Bits, Watermelon UI, Kokonut UI, ECharts, Anime.js and Three.js. The prior standalone reels prototype remains linked separately.

## Fresh history restoration
Cloned the Git bundle into a new empty directory, imported and launched the native project headlessly, installed dependencies with a clean lockfile-based npm ci, passed 23/23 web tests and rebuilt the production website successfully.

## Reproduction
`tools/verify.sh` and `tools/verify.ps1` execute all native regressions plus JS unit tests and production build. `npm run test:browser` runs the browser smoke after installing Chromium via Playwright or supplying a compatible executable path. See README.

## Limits
The browser is a separate deterministic planar-collision movement model, not exported Godot. The native arena is graybox and the browser art is original procedural geometry. Shot remains an intent; actual weapons, opponents, ranked multiplayer, arena editing, narrative and final art are later. No physical mobile hardware, Android SDK, APK signing or live Vercel deployment was tested. The exact daily commits are local; no matching accessible OVERCOAT GitHub repository was found, so no remote push was made. Automated tests reduce known defects, not a guarantee of zero bugs in all device/gameplay combinations.
