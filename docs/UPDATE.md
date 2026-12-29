# Apply OVERCOAT Art Days 011–020

This cumulative update builds on Engineering Day 021 / Visual Day 010, and adds Art Days 011–020. It preserves the existing code and browser lab. The ten authored commits contain source changes and binary assets.

## Recommended Windows CMD commands

Make sure your email is verified in your GitHub account. Start on a clean checkout; do not extract the whole update over your repo before applying the patches.

```cmd
cd /d F:\overcoat
git status
git config --local user.name "sanxx4"
git config --local user.email "weekndbieberfan@gmail.com"
tar -xf "%USERPROFILE%\Downloads\OVERCOAT_Art_Days_011_020.zip" history/overcoat-art-011-020.mbox
git am history\overcoat-art-011-020.mbox
git log -10 --oneline
git push origin main
```

If patch application fails, run `git am --abort` and inspect your local changes; do not force push or reset your work. Alternatively, back up the repository, manually overlay the extracted source, review and commit it. Do not use both methods.

## Run the game on your Windows computer

```cmd
cd /d F:\overcoat
"%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64.exe" --path game --editor
```

Press F5 after import. For the portrait studio, open `game/scenes/HeroPreview.tscn` and press F6. See `docs/visual/ART_011_020_PROGRESS.md` for previews, editable art source and the graphical capture command.

The included website/dist is the existing separate web lab. In a fresh installation, extract the full ZIP into an empty folder. Install web dependencies with `cd website && npm ci` if developing the web lab. Godot can import the GLB assets without Blender.
