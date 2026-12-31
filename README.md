# Current milestone — Engineering 028 / Art 030

Run **PLAY_OVERCOAT.cmd** on Windows or `godot --path game`. Default scene opens the 60-second inspection and offline duel. See [current milestone and QA](docs/DAYS_022_028_ART_021_030.md) and [safe update](docs/APPLY_UPDATE_028.md). Older documentation below is historical.

<div align="center">

# OVERCOAT

**One thumb. A different kind of duel.**

An original, portrait-first 3D FPS set in a retro industrial noir world.

**Pre-alpha · Build 0.21.0 · Days 001–021 / 500 · Art 020**

[![Godot](https://img.shields.io/badge/Godot-4.8-478CBF?style=flat-square&logo=godotengine&logoColor=white)](https://godotengine.org/)
[![React](https://img.shields.io/badge/React-19-20232A?style=flat-square&logo=react)](https://react.dev/)
[![Three.js](https://img.shields.io/badge/Three.js-r180-343B3A?style=flat-square&logo=threedotjs)](https://threejs.org/)
[![Platform](https://img.shields.io/badge/Target-Android-55725E?style=flat-square&logo=android&logoColor=white)](https://www.android.com/)
![Development](https://img.shields.io/badge/Status-Pre--alpha-B68B51?style=flat-square)

[Project vision](#project-vision) · [Current build](#current-build) · [Run locally](#run-locally) · [Engineering roadmap](#engineering-roadmap) · [Verification](#verification)

<img src="website/public/arena-cover.jpg" alt="OVERCOAT's original procedural industrial arena" width="790" />

*Industrial environment study — captured from the project's browser prototype.*

</div>

---

## Project vision

OVERCOAT explores an alternative to conventional twin-stick mobile shooters: an FPS designed around the way people naturally use a phone, **vertically, with one hand and a single active thumb**.

Discover rivals through a vertical swipeable feed, challenge them to a duel, and navigate an arena with quick, controlled acrobatic movement rather than a conventional joystick. The world draws on early twentieth-century industrial noir: long coats, rain-darkened streets, warehouses, brass, soot, and moody lighting.

The intended game combines competitive duels, player-authored arenas and an original narrative campaign.

### The intended gameplay loop

1. **Discover** — swipe vertically through potential rivals or enter matchmaking.
2. **Prepare** — select a weapon and customize headgear, clothing and other equipment.
3. **Inspect** — explore the arena for up to 60 seconds before combat.
4. **Duel** — compete in a neutral arena and a selected player's custom arena across two rounds.
5. **Return** — review the result, request a rematch or swipe to another rival.

Damage is intended to depend on the fictional weapon and hit region: a head hit may end a round, while other hits need not. The game is not designed around a universal one-shot-kill rule.

The design also includes an original noir story campaign and a separate surreal comedy side mode.

> These are product goals. The current native build implements movement, focus, hit-region damage and a local practice round, not the complete duel loop.

## Current build

| Subsystem | Implemented through Day 021 |
|---|---|
| Native foundation | Portrait configuration, 60 Hz physics, bootstrap and collision layers |
| First-person camera | Independent yaw and clamped pitch; separate view-model root |
| Gesture recognition | Single active pointer, displacement tracking, hold-to-aim and safe cancellation |
| Swipe movement | Camera-relative direction, normalized diagonals, speed and travel limits |
| Acrobatic movement | Low ballistic vaults with gravity, damping and landing |
| Air redirects | Two configurable redirects per flight; cooldown and landing restoration |
| Wall kick | One kick per airborne sequence on designated walls; blocked corners rejected |
| Camera comfort | Bounded bank, FOV pulse, landing settle and reduced-motion setting |
| Focus | Hold while moving, bottom-zone cancel, separate aim sensitivities, three selectable fictional weapon profiles |
| Practice shots | One command per valid release, session-local ID and cooldown; local firing signal |
| Raycast | World/target layers, exclusion of the local actor and viewmodel, occlusion and debug impacts |
| Hit regions | Independent head, torso and limb volumes; nearest hit with deterministic overlap priority |
| Practice round | Resource-defined damage, one result per impact, clamped target health and timer with signal-driven HUD |
| Viewmodel and loadout | Three original textured weapon and hand assets, bounded recoil, equip/recovery and persisted selected ID |
| Visual polish | Shape-coded gestures, actual direction guide, low-vault elevation/horizon indicator, charge pips and six group-derived brass edges |
| Web gesture lab | Interactive Three.js arena, handedness, focus controls, guided drills and live telemetry; separate simplified collision model |

**Art 020:** The native practice targets now use an original rigged, textured low-poly hero with tailored striped satin clothing. The three loadouts use original imported weapon/hand art. See [art progress and visual sign-off](docs/visual/ART_011_020_PROGRESS.md).

The separate legacy browser prototype explores rival discovery and local duel concepts. It is not a native Godot export or a connected multiplayer service.

### One-thumb input

| Gesture | Current behavior |
|---|---|
| Quick directional swipe | Launch a low, camera-relative vault/dash |
| New swipe while airborne | Redirect horizontal movement; two charges per flight |
| Swipe, then pause without lifting | Enter aim state after the hold threshold |
| Drag while aiming | Adjust the first-person camera |
| Release while aiming | Emit one valid practice shot command; cooldown applies |
| Slide into bottom 10% while aiming or cancel pointer | Exit aim without firing |
| Contact a designated wall during a vault | Trigger one controlled wall kick when eligible |

The default hold threshold is **200 ms**, with a **24 px** dead zone at the 540 px logical input width. Press `R` to reset or `Esc` to cancel in the development build. Use `M` to toggle reduced motion, `H` to switch the thumb guide, and `F` (or tap the loadout label) to cycle the weapon in the native editor build. Native sensitivity and comfort values are also editable in the CameraRig Inspector. The browser lab exposes corresponding settings and simulations.

**Practice shots now resolve region-based damage to a single local 100-health target round.** There are no native opponents, ranked matches, networked combat, custom arena editor or published mobile application in this build.

## Architecture

The native game and browser lab are intentionally separate implementations. Godot is the primary collision and movement simulation; the browser uses its own fixed-step approximation to make the input design easy to explore and test.

```text
Touch / mouse
     |
     v
Pointer recorder
     |
     v
Gesture state machine
     |
     +---- Move intent ----> Dash / leap / redirect / wall kick
     |                                |
     |                                v
     |                       Fixed-step simulation
     |                                |
     +---- Aim / release ----------> Camera + shot command
                                      |
                                      v
                      Raycast + HUD / live telemetry
```

### Technology stack

| Area | Current implementation |
|---|---|
| Native game | Godot 4.8, GDScript, CharacterBody3D, Compatibility renderer |
| Web application | React 19, Vite 7, JavaScript / TypeScript components |
| Browser graphics | Three.js r180, procedural 3D arena |
| Interface | Tailwind CSS, React Bits, Watermelon UI, Kokonut UI, Lucide |
| Motion and data visualization | Anime.js, Apache ECharts |
| Tests | Godot headless scripts, Node.js test runner, Playwright / Chromium |
| Version control | Git, GitHub; daily engineering checkpoints |

**Planned, not yet implemented:** Go services, authoritative headless Godot game servers, ENet/UDP transport, PostgreSQL, Redis, Docker, Kubernetes/Agones, Terraform, OpenTelemetry, Prometheus/Grafana and Python/PyTorch AI systems.

## Run locally

### Prerequisites

- Git with SHA-256 repository support
- Godot 4.8 standard edition
- Node.js 24 and npm (verified toolchain)
- A WebGL-capable browser

Blender is used for future art workflows; Android SDK and export templates will be required for native Android packaging. See [toolchain and setup](docs/TOOLS.md).

```bash
git clone https://github.com/sannx4/overcoat.git
cd overcoat
```

If you already downloaded the project into your permanent development directory, use that existing folder instead of cloning again.

### Native Godot prototype

1. Open the Godot Project Manager.
2. Import `game/project.godot`.
3. Select **Import & Edit**, then press **F5**.
4. Wait for the player to land. Swipe to vault and use additional swipes to redirect in the air.

Swipe toward the designated brass practice wall to exercise the wall-kick logic. Hold your thumb after a swipe to enter focus, drag to aim, then release to fire a practice ray. Slide into the bottom zone while focused to cancel. Native desktop debugging supports `I/J/K/L` for camera movement, `M` for reduced motion, `H` for the hand guide and `F` for the next sight profile.

### Interactive web lab

From the repository root:

```bash
cd website
npm ci
npm run dev
```

Open the URL shown in the terminal, usually **http://127.0.0.1:5173**.

Try Quick swipe, Hold & aim, Cancel test, Redirect drill, Wall kick drill, Clear ray and Blocked ray. The lab displays movement, pointer traces, shot command IDs and impact results. The browser uses a simplified 3D box ray model, not the native Godot collision engine. The earlier feed experiment is available via **Legacy demo**.

### Production website build

From `website/`:

```bash
npm run build
npm run preview
```

Vercel configuration is included. Set the project root to `website`, install command to `npm ci`, build command to `npm run build`, and output directory to `dist`. A public deployment is not claimed in this README.

## Verification

Results recorded for the **Day 021 / Visual Day 010** milestone:

| Check | Recorded result |
|---|---|
| Native scene import / launch | Headless Godot import and smoke |
| Native fixtures | 32 suites covering foundations, movement, aim, region damage, loadout and gesture visuals |
| Browser unit tests | 35 Node tests; separate browser prototype |
| Browser component-tree render | Component smoke |
| Production Vite build | Production build |
| Physical-device and rendered review | Pending; headless checks are not screenshots or mobile performance |

### Movement measurements

Measured in headless Godot on the level test floor:

| Physics rate | Air time | Peak above origin | Horizontal travel |
|---:|---:|---:|---:|
| 30 Hz | 0.433 s | 0.488 m | 4.559 m |
| 60 Hz | 0.467 s | 0.523 m | 4.619 m |
| 120 Hz | 0.483 s | 0.541 m | 4.648 m |

With physics fixed at 60 Hz, the tested vault duration remained 0.467 s across the 30, 60 and 120 FPS render caps. These are controlled simulation measurements, **not mobile-device frame-rate benchmarks**.

### Reproduce the tests

Install the website dependencies with `npm ci` in `website/` first. From the repository root, with Godot on PATH:

**Windows CMD**

```cmd
powershell -ExecutionPolicy Bypass -File tools\verify.ps1
```

**Linux / macOS**

```bash
GODOT_BIN=godot bash tools/verify.sh
```

If Godot is not on PATH, set `GODOT_BIN` to the actual executable location.

For browser integration testing, from `website/`:

```bash
npm run build
npx playwright install chromium
npm run test:browser
```

See the [Day 021 verification report](docs/DAYS_017_021.md) and [Day 016 verification report](docs/DAYS_011_016.md) and [historical Day 010 report](docs/TEST_REPORT.md).

## Repository layout

```text
overcoat/
├── game/
│   ├── scenes/           # Main arena and player
│   ├── scripts/          # Input, camera, movement and practice rays
│   ├── resources/        # Focus profile data
│   ├── tests/            # Native regression tests and fixtures
│   └── project.godot
├── website/
│   ├── src/              # React interface, Three.js lab, input logic
│   ├── public/           # Original imagery, legacy demo, notices
│   ├── tests/            # Gesture and movement contract tests
│   ├── scripts/          # Browser smoke tests
│   └── vercel.json
├── docs/                 # Milestone notes and verification
├── tools/                # Cross-platform verification scripts
├── .gitignore
└── README.md
```

Build outputs, caches and archive-only Git history files are excluded from the tracked repository. See [safe update instructions](docs/UPDATE.md) when applying the Day 017–021 / Visual Day 006–010 archive to an existing checkout.

## Engineering roadmap

**16 / 500 planned development days recorded.** This is the schedule checkpoint, not a percentage estimate of total game completion.

| Days | Planned milestone | Status |
|---:|---|---|
| 001–045 | Native gameplay and one-thumb combat | In progress (001–021 implemented) |
| 046–110 | Graphics, procedural environments and arena builder | Planned |
| 111–155 | Original characters, rigging, animation and audio | Planned |
| 156–185 | Mobile profiling and Android production foundation | Planned |
| 186–235 | Backend services and player platform | Planned |
| 236–290 | Distributed multiplayer and authoritative simulation | Planned |
| 291–330 | Cloud infrastructure, CI/CD and reliability | Planned |
| 331–395 | AI agents and evaluated machine learning systems | Planned |
| 396–440 | Original noir campaign and surreal side mode | Planned |
| 441–500 | Integration, performance, release and portfolio evidence | Planned |

### Rendering direction

The target is an original low-poly industrial world enhanced with procedural GPU instancing, physically based materials, selective planar reflections, emissive bloom, volumetric lighting or mobile-friendly approximations, and cinematic color grading.

Visual features will be introduced according to device-tier profiling rather than assuming desktop effects will run well on phones. The native graybox now has a modest visual-only instancing pass and material tuning; final PBR textures, planar reflections, emissive bloom, volumetric effects and cinematic grading are still future work.

The [500-day visual polish companion](docs/VISUAL_POLISH_500_DAYS.md) adds one focused visual task per engineering day, with a before/after evidence rule and performance checks.

### Multiplayer and systems direction

- Authoritative game simulation in headless Godot, so clients do not decide match outcomes.
- Go control-plane services for authentication, player profiles, arena publishing, matchmaking and game-server allocation.
- PostgreSQL for persistent records and Redis for short-lived queue, presence and lease data.
- Versioned networking contracts, reconciliation, replay, observability and load testing.
- Containerized services, CI/CD, infrastructure-as-code and staged deployment.
- Evaluated AI opponents and optional narrative systems with deterministic fallbacks.

The goal is to demonstrate real engineering depth through reproducible workloads, not unsupported claims about scale or performance.

## Development notes

- [Days 001–006 — foundation](docs/DAYS_001_006.md)
- [Days 007–010 — movement systems](docs/DAYS_007_010.md)
- [Days 011–016 — camera, focus and practice rays](docs/DAYS_011_016.md)
- [Days 017–021 — hit regions, practice round and loadout](docs/DAYS_017_021.md)
- [Visual days 006–010 — gesture legibility](docs/visual/IMPLEMENTATION_006_010.md)
- [500-day visual polish companion](docs/VISUAL_POLISH_500_DAYS.md)
- [Historical Day 010 verification report](docs/TEST_REPORT.md)
- [Toolchain and setup](docs/TOOLS.md)
- [Third-party code and asset notices](website/THIRD_PARTY.md)

Each checkpoint is intended to include a concrete implementation, acceptance criteria, regression checks and a meaningful Git commit.

## Licensing

OVERCOAT is an original project. Third-party components and dependencies retain their applicable licenses and notices. See [third-party notices](website/THIRD_PARTY.md) and `website/public/licenses/`.

No project-wide license has been declared in this milestone; repository visibility alone does not establish permission to redistribute the project.

---

<div align="center">

**OVERCOAT**

*Built one verified checkpoint at a time.*

[Repository](https://github.com/sannx4/overcoat) · [Commit history](https://github.com/sannx4/overcoat/commits/main/)

</div>
