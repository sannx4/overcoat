# Apply Visual Days 001–005 to the permanent OVERCOAT repository

The ZIP root uses the existing project orientation: `docs/`, `game/`,
`history/`, `tools/`, `website/`, `.gitignore`, `README.md`. The full
source is cumulative through engineering day 016 and visual day 005. The
archive is not a new repository. No .git directory is included.

## Option A — recommended: preserve your individual daily commits

Requires the previous engineering Day 011–016 update already applied and a
clean working tree. Check `git status` and `git log --oneline -8` first.
For Windows CMD (adjust the ZIP name if the download was renamed):

```cmd
cd /d F:\overcoat
git status
tar -xf "%USERPROFILE%\Downloads\OVERCOAT_Visual_Update.zip" history/overcoat-visual-001-005.mbox
git am history\overcoat-visual-001-005.mbox
git log --oneline -8
git status
cd website
npm ci
npm test
npm run test:components
npm run build
cd ..
git push origin main
```

If `git am` reports a conflict, stop and inspect. `git am --abort` returns to
the state before the patch. No reset, force push or SHA conversion is needed.
The mbox has five named daily commits plus integration/verification.
The remote has not been changed by preparing this update.

## Option B — manual overlay

If you prefer to copy files rather than apply commits, first back up your
project and review local changes, then extract the archive directly into
`F:\overcoat`. Do not create a nested folder. Copy only if your project is
at engineering day 016 and has no unpreserved changes. Review `git diff` and
`git status`; commit the visual changes once and push normally. Do not run
`git am` afterwards if you already copied the changes.

For a fresh installation, extract to an empty folder. Godot: open
`game/project.godot`. Website: run `npm ci` then `npm run dev` in website.
The packaged build is in `website/dist` (serve over HTTP).
