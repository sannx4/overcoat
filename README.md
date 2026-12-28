# OVERCOAT — Days 001–006
Original one-handed, portrait FPS foundation set in a noir industrial world. This bundle contains the native **Godot** project, a separate **React/Vite** website and gesture simulator, automated tests, a production website build and local Git history. The legacy reels prototype is linked inside the new website; it is not part of the native implementation.

## Start here (Windows)
1. Extract the ZIP to a normal folder, e.g. `E:\OVERCOAT_Days_001_006`. Keep the folder structure intact.
2. Install Godot 4.8 stable (standard edition), Blender, Git and Node.js using the official links in [TOOLS.md](docs/TOOLS.md). Android tooling is needed for later Android deployment, not for running these six days in the Godot editor.
3. Open Godot Project Manager → **Import** → select `game/project.godot` → Import & Edit.
4. Press **F5**. The player falls onto the floor. Drag/release for a dash intent, drag then stop ≥200 ms for aim, move while held to rotate the first-person camera and release for one shot intent. Escape cancels and R resets. I/J/K/L debug camera. Mobile touch follows the same logic; this build has no APK.
5. Open a terminal in the extracted root, then:

```powershell
cd website
npm ci
npm run dev
```

Open the localhost URL printed in your terminal (usually http://127.0.0.1:5173). The website includes an actual 3D input lab, left/right hand preference, three simulated gesture buttons, live ECharts displacement trace, state flow and threshold tuning.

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
  DAYS_001_006.md
  TEST_REPORT.md
tools/
  verify.ps1
  verify.sh
history/
  overcoat-foundation.bundle   local Git commits; included in the ZIP only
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

## Restore daily Git commits
A Git bundle is included so you have the six daily checkpoints and the web-lab integration commit, not just a snapshot. To start a new Git repository containing that history (run from the extracted folder):

```powershell
git clone history/overcoat-foundation.bundle ../overcoat-repo
cd ../overcoat-repo
git log --oneline
git status
```

After creating your own empty GitHub repository, set the remote yourself:
```
git remote set-url origin https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
git push -u origin main
```
No remote has been configured or pushed. The bundle is offline and carries the local history. The Git clone contains sources, not ignored build or dependency outputs; rebuild the website with npm.

## Scope boundary
These are the first six days, not the final 500-day game. Dash and shot are **intents** only. The native player currently stays in place except gravity; aiming adjusts the camera. Actual ninja dash/jump movement, arena collision expansion, weapons, hit locations, opponent AI, ranked multiplayer, procedural maps, native PBR/postprocessing and story mode are later roadmap items. The browser alley demonstrates the theme, not a claim that native art or effects have been shipped. The right/left hand setting mirrors the guide and simulated swipes in the browser; the actual gesture logic accepts either hand anywhere in the touch surface. The game is in prototype development.
