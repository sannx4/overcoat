# Install / update safely

Option A: Extract to a fresh folder and run PLAY_OVERCOAT.cmd. This is a complete source snapshot — no need to apply older ZIPs manually.

Option B: To merge the tracked history into your existing repository, first commit or stash any local edits. From your repository:
```cmd
git fetch "C:\path\to\extracted\history\overcoat-through-028.bundle" main:overcoat-028
git log --oneline --graph --all
git merge --ff-only overcoat-028
```
If fast-forward fails because your history diverged, stop and inspect rather than overwriting. The bundle is self-contained, and can also be cloned. Push to your own configured remote only after your local verification.

Use `tools\verify.ps1` (Godot installed/on PATH and website dependencies installed; PowerShell) or `bash tools/verify.sh` on Linux.
