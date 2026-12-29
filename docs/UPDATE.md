# Apply the Day 011–016 update without changing your permanent folder

Your existing Windows project is F:\overcoat and its GitHub remote is sannx4/overcoat. The archive has the project files directly at its root; there is no parent day-numbered directory.

For the existing Day 010 Git checkout, use the patch series instead of unpacking over tracked files. Confirm git status is clean and that the new professional README has been committed first. If it is not clean, stop and preserve your work before applying.

Windows CMD (replace the downloaded ZIP filename if necessary):

```cmd
cd /d F:\overcoat
git status
tar -xf "%USERPROFILE%\Downloads\OVERCOAT_Update.zip" history/overcoat-011-016.mbox
git am history\overcoat-011-016.mbox
git log --oneline -12
git status
cd website
npm ci
npm test
npm run test:components
npm run build
cd ..
git push origin main
```

The mbox preserves six named daily commits plus integration/testing/documentation commits. It does not replace the existing .git directory or use a force push; Git creates new commit hashes in your already configured SHA-256 repository. If git am reports a conflict, stop and inspect the error rather than forcing it; git am --abort returns to the start of the attempted patch series.

A fresh installation can extract the whole ZIP into an empty directory, open game/project.godot or use npm ci in website/. The archive includes website/dist for serving through HTTP but generated output and history mbox are ignored by Git. For a fresh Git checkout, clone GitHub after the owner pushes the patch series. Do not initialize a new repo over an existing clone. Keep the original SHA-1 backup if it was created earlier.

No remote has been changed by preparing this archive. See the milestone verification report and rerun tests before pushing.
