# OVERCOAT — Days 001–010
Original one-handed, portrait FPS foundation set in a noir industrial world. This bundle contains the native **Godot** project, a separate **React/Vite** website and gesture simulator, automated tests, a production website build and local Git history. The legacy reels prototype is linked inside the new website; it is not part of the native implementation.

## Permanent project folder (Windows CMD)
Use one root folder, e.g. `F:\overcoat`, throughout development. The archive contains the project files directly, not a day-numbered parent folder. Back up any local changes before applying an update: archive extraction replaces files with matching paths; it does not merge edits.

From CMD in the permanent project folder:

```cmd
cd /d F:\overcoat
tar -xf "%USERPROFILE%\Downloads\OVERCOAT.zip"
code .
```

If migrating the old nested Days 001–006 directory, move that entire old directory outside the permanent root as a backup before extracting. Do not delete it until you confirm that the new build works. The archive is cumulative.

1. Keep the root structure (`game/`, `website/`, `docs/`, `tools/`, `history/`) intact.
2. Install Godot 4.8 stable (standard edition), Blender, Git and Node.js using the official links in [TOOLS.md](docs/TOOLS.md). Android tooling is needed for later Android deployment, not for running these ten days in the Godot editor.
3. Open Godot Project Manager → **Import** → select `game/project.godot` → Import & Edit.
4. Press **F5**. The player falls onto the floor. Swipe past the threshold to launch a low vault; new swipes midair redirect up to twice. Swipe strongly left into the brass practice wall to see a kick. Stop ≥200 ms after a swipe to aim; move while held to rotate the camera and release for a shot intent. Escape cancels and R resets. I/J/K/L debug camera. Mobile touch follows the same logic; this build has no APK.
5. Open a terminal in the extracted root, then:

```powershell
cd website
npm ci
npm run dev
```

Open the localhost URL printed in your terminal (usually http://127.0.0.1:5173). The website includes an actual 3D input lab, left/right hand preference, three gesture controls and two movement drills, live ECharts displacement trace, movement charges, speed, state flow and threshold tuning.

## Run the production website without Node dependencies
If Python 3 is installed, from the extracted folder:

```powershell
python -m http.server 8080 --directory website/dist
```

Open http://localhost:8080. Do not double-click the Vite build's HTML; the browser needs an HTTP server for ES modules. The earlier standalone prototype `website/public/legacy-demo.html` can also open directly in a browser.

For Vercel, use the root directory **website**, framework Vite, install `npm ci`, build `npm run build`, output `dist`. The included `website/vercel.json` matches those settings. No live deployment has been made by this deliverable.

## Project structure
```text
game/
  project.godot                portrait project and input map
  scenes/Main.tscn             floor, light, graybox environment, router, HUD
  scenes/Player.tscn           capsule and independent camera/view model
  scripts/                     native bootstrap, player, camera, pointer, gestures
  tests/                       Godot tests and the shared gesture contract
website/
  src/                         React implementation and procedural Three.js arena
  tests/                       JavaScript contract tests
  scripts/browser-smoke.mjs     browser integration smoke test
  public/                      original visual assets, legacy prototype, third-party licenses
  dist/                        built production website in the delivered ZIP
  package.json                 pinned dependencies
  package-lock.json
  vercel.json
docs/
  TOOLS.md
  DAYS_001_006.md           historical foundation notes
  DAYS_007_010.md           current movement implementation
  TEST_REPORT.md
tools/
  verify.ps1
  verify.sh
history/
  overcoat-movement.bundle   local Git commits; included in the ZIP only
```

## Test everything
Install website dependencies first (`cd website; npm ci; cd ..`). Configure Godot on PATH or set `GODOT_BIN` to its executable (Windows: e.g. `$env:GODOT_BIN = "C:\Tools\Godot\Godot_v4.8-stable_win64_console.exe"`). From the extracted root:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify.ps1
```

On Bash: `GODOT_BIN=godot ./tools/verify.sh`.

For Chromium browser integration tests:

```powershell
cd website
npm run build
npx playwright install chromium
npm run test:browser
```

If using a compatible preinstalled Chromium, set `PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH`. Test screenshots go to `website/test-results/`.

## Restore daily Git commits without a new project directory
The offline Git bundle contains all ten checkpoints, web integrations and the packaging update. If the permanent project root **does not already have a Git repository**, run these commands once in that folder:

```cmd
git init -b main
git fetch history/overcoat-movement.bundle refs/heads/main
git reset --mixed FETCH_HEAD
git log --oneline
git status
```

The mixed reset sets the local commit/index without changing working-tree files. Do not run this initialization/reset sequence in an existing repository with your own commits; use its existing history and review changes instead. The project ZIP includes the production build, but Git ignores generated outputs and the offline bundle.

After creating your own empty GitHub repository, set its remote:
```cmd
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
git push -u origin main
```

No remote push has been performed.
## Scope boundary
Days 001–010 implement actual camera-relative movement, low vault arcs, two midair redirects and a single designated wall kick per airborne sequence. **Shot remains an intent, not a weapon or combat system.** The Godot arena is still a graybox collision test; the more detailed browser scene uses a separate fixed-step movement approximation. There is no opponent AI, multiplayer service, map builder, completed story, Android APK, device performance validation or final cinematic rendering yet. Local Git commits have been verified; remote pushing needs your own repository URL.

For technical details and tunables see [DAYS_007_010.md](docs/DAYS_007_010.md). The earlier notes describe their historical checkpoint, not the current movement limit.
