# Art Days 011–020 · character / weapon vertical slice

This replaces the visible practice mannequin and cube weapon viewmodels without replacing the underlying validated round, gesture, aim, or hit-resolution architecture.

| Day | Delivered |
|---|---|
| 011 | Original poster reference, slate / amber / ivory palette and silhouette rules in ART_011_BIBLE.md. |
| 012 | Editable anatomical base: muscular upper body, forearms, individually modelled fingers, trousers and boots. |
| 013 | Angular head, jaw, nose, brow, eyes, ear recess, swept hair; portrait and face preview. Refined head proportions and narrowed the eyes in the final polish pass. |
| 014 | Striped satin collar, rolled sleeves, cuff, folds, placket and buttons as independent geometry. |
| 015 | Packed atlas charts with separate cap charts, UV bounds validation and actual checker render; checker indicates compressed charts on thin cuffs and belt; further seam and texel-density tuning is planned. |
| 016 | Original albedo and roughness maps; optional restrained stain material in Blender, not used by default. |
| 017 | Original 18-bone skeleton, normalized weights, idle and empty-handed aim study actions. |
| 018 | Imported skinned GLB in both arena target nodes, feet at ground level. Six independent region volumes and hit resolution kept; leg bounds extend to the grounded model. |
| 019 | Three original fictional, textured weapon viewmodels and sculpted hand / satin cuff geometry; no collision bodies. Existing profile-specific recoil and camera-independent shot logic unchanged. |
| 020 | Warm/cool arena accent lighting, standalone Godot portrait scene, actual Blender renders and capture script for graphical Godot. |

## View the art

- `art/previews/hero_three_quarter.png`, `hero_front.png`, `hero_face.png`, `hero_aim_pose.png`, `hero_uv_checker.png` are actual Blender asset renders.
- `art/previews/brass_heavy.png`, `iron_sight.png`, `long_glass.png` show the actual three in-game prop meshes and hands.
- Open `art/source/OVERCOAT_Hero.blend` in Blender 4.3 or later: packed textures, source mesh pieces, rig and actions. Separate editable .blend files are provided for all three weapons.
- Godot: open `game/scenes/HeroPreview.tscn` and press F6 for the standalone character studio; F5 plays the practice arena.
- To capture actual idle and aim shots, run graphical Godot from the repo root:
  `godot --path game --script res://tools/capture_art020.gd -- --isolated-profile`.
  The printed user-data folder contains hero_studio.png, arena_idle.png and arena_aim.png. The script must not be run with --headless.

## Rebuild the assets

From repo root, with Blender 4.3+:
```sh
blender -b --factory-startup --python art/source/build_hero.py -- --render
blender -b --factory-startup --python art/source/build_weapons.py
blender -b --factory-startup --python art/source/render_uv_check.py
godot --headless --path game --editor --import --quit
```

All geometry, materials, textures and rigging are original; no imported third-party game meshes.

## Remaining quality gate

This is a first original low-poly character/prop slice, not final promotional-quality rendering. The source renders do not represent actual gameplay screenshots. The headless environment allowed scene-loading and automated tests but had no graphical display, so verify actual idle/aim framing and clipping on your device using the capture tool. The arena still uses graybox level geometry and its established collision/layout fixtures; environment dressing, atmospheric fog, filmic lighting, mobile texture/draw-call optimization, improved deformation, and further face polish remain scheduled. The web version remains its separate interaction lab, not an exact Godot export. Art 020 is implementation complete but the device visual sign-off remains open.
