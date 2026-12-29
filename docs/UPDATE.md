# Apply Engineering Days 017–021 + Visual Days 006–010

This is cumulative source through engineering day 021, visual day 010. The original project orientation is retained. Requires the earlier engineering Day 016 and visual Day 005 updates in your permanent checkout.

## Recommended: individual commits on Windows CMD

Make sure your email is verified in your GitHub account. The ten daily patches and integration commit have the author identity provided by the project owner.

```cmd
cd /d F:\overcoat
git status
git config --local user.name "sanxx4"
git config --local user.email "weekndbieberfan@gmail.com"
tar -xf "%USERPROFILE%\Downloads\OVERCOAT_Days_017_021_Visual_006_010.zip" history/overcoat-017-021-visual-006-010.mbox
git am history\overcoat-017-021-visual-006-010.mbox
git log -11 --oneline
cd website
npm ci
cd ..
powershell -ExecutionPolicy Bypass -File tools\verify.ps1
git push origin main
```

Only apply on a clean checkout. If the patch fails, run `git am --abort` and inspect the conflicting file; don't force or reset your own changes. The patch applies against source contents rather than earlier commit hashes, so rewritten author history is supported. No force-push needed for normal updates.

## Alternative: manual overlay / fresh installation

Back up local changes. Extract into the existing root (not a new nested repository). Review git diff, stage and commit the changes yourself. Do not apply the mbox after copying the source. For fresh installation, extract to an empty folder and open game/project.godot. The website remains a separate lab. The included website/dist can be served over HTTP; run npm ci and npm run dev if editing.
