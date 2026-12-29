# OVERCOAT — 500-Day Artistry, Rendering & Visual Production Roadmap

**Purpose:** Build a serious original crime-noir, portrait-first 3D action game with the visual identity established in our promotional concept artwork. The game should look substantially more finished early, even while combat, networking and other engineering systems are still being built.

**Status at the start of this roadmap:** Engineering Day 021; separate Visual Day 010. Visual Days 001–010 have implementation and automated evidence in the existing repository, but real-render and device sign-off are still pending. The next work is **Art Day 011**. Do not redo completed code; finish the capture/sign-off if needed. This new standalone schedule replaces the ordering of the old visual polish track from Art Day 011 onward. It does not replace the engineering master plan or overwrite the repository.

**Visual direction:** original adult-proportioned low-poly 3D characters (not cubes, cartoon bobbleheads, or photorealism by default), angular faces and hands, distinctive Italian pinstripe satin and overcoat clothing, original fictional weapon models, restrained brass/sepia highlights, slate-black and olive shadows, weathered industrial architecture, fog, rain and wet materials, high contrast without crushed blacks. Serious main campaign; optional side-mode art stays separate. Design for an intended 16+ audience with restrained non-graphic blood/impact effects; a formal rating depends on the complete game and jurisdiction.

## Early quality gates: do not wait for engineering to finish

| Art day | Target | Evidence required before sign-off |
|---:|---|---|
| 010 | Existing gesture/HUD foundation | Real capture of already implemented gameplay and current limitations. |
| 020 | Hero character + first viewmodel | One actual imported, textured, rigged adult character and readable original weapon/hand art; poster-style portrait screenshot from the build. |
| 030 | Cinematic practice arena | A substantially dressed playable lane, textured cover, lighting, atmospheric depth, wetness and readable movement. |
| 040 | Advanced lighting stack | Desktop supported effects plus mobile-compatible fallback comparison, measured on hardware actually available. |
| 045 | First polished gameplay visual slice | Real idle/dash/aim/hit/reset captures and short gameplay clip; no remaining visible cube mannequin or cube weapon in the designated hero route. |
| 110 | Procedural graphics slice | Modular environment kit, reproducible seed, arena editor presentation and verified performance evidence. |
| 155 | Original character/animation milestone | Hero, rival variants, clothing, three weapon viewmodels, reusable rig and verified movement animation. |
| 185 | Mobile visual gate | Actual Android export and device measurements if devices are available; known unsupported tiers recorded. |
| 235 | Platform art gate | Consistent menus, profiles, cosmetics and arena editor UI. |
| 290 | Multiplayer art gate | Verified duel visual events, network animation/feedback, readability and results. |
| 330 | Operational production art gate | Asset manifests, repeatable build, graphical regression and actual capture evidence. |
| 395 | AI presentation gate | Actual debug/evaluation art and approved character animation responses. |
| 440 | Story and side-mode art gate | Original narrative locations, cast, cinematics and deliberately separate optional mode. |
| 500 | Release candidate visual gate | Asset freeze, measured platform review, actual captures, portfolio and release backlog. |

These are schedule targets, not promises of a commercial-grade finished game or a formal age rating. If a target is not met, preserve the gap and fix it in the next review instead of checking the box.

## Parallel production workflow

- Native Godot is the art source of truth. Existing React/Three.js browser lab remains separate; promotional screenshots and browser derivatives must not be misrepresented as native gameplay.
- Art work can proceed independently in Blender and a dedicated Godot art-preview scene while mechanics are unavailable. Integrate into the playable level only when compatible with its collision, gameplay and performance contracts.
- Use editable original Blender source, Godot scenes/materials/shaders, exported glTF/GLB, Krita/GIMP or other free image tools, and Git. Maintain an asset manifest with source, author, license, export settings and revision. No copied commercial game assets, character designs, levels or recordings.
- Typical art day: **60–120 minutes**, with larger character, modelling, rigging, bake or optimization tasks potentially needing **2–4 hours or more**. Treat the daily item as a focused deliverable, not a rule that craftsmanship must stop at the estimate.
- Every five art days, capture visible progress. For each asset, keep source and export organized; for each effect, record comparison off/on and renderer/preset. Save actual evidence, not generated concept art presented as gameplay.
- No changes to validated hitbox/collision/aim logic merely to make art fit. Align visual meshes and test existing mechanics after import.
- Commit each day with your verified Git identity. Suggested pattern: `art day 011: lock original noir visual bible`. Push reviewed changes to the existing repository; do not rewrite prior history.
- Keep Day 001–010 boxes open until visual evidence is signed off; their functional code already exists. All remaining days are planned.

## Graphics and renderer strategy

The current native game is Godot 4.8 and uses GL Compatibility. Use staged feature experiments rather than switching the entire game renderer blindly. Verify the feature matrix against the exact installed build and devices.

| Visual feature | Cinematic desktop route | Portable / mobile route |
|---|---|---|
| Physically based surfaces | Authored albedo/metallic/roughness/normal/AO with calibrated lights | Shared simplified materials, reduced textures and normal complexity |
| Cinematic global illumination | Compare baked lightmaps, probes, and supported desktop GI methods (VoxelGI/SDFGI/SSIL as experiments) | Baked lightmaps where supported, reflection probes and authored ambient/fill; rendering/baking hardware differ |
| Shadows and ambient occlusion | Dynamic shadows and supported screen-space AO where appropriate | Lower shadow budgets, baked AO/contact textures or supported renderer AO |
| Volumetric lighting | Forward+ volumetric fog and local fog volumes, lit shafts | Distance/height fog, bounded mist cards or light-shaft meshes designed for low overdraw |
| Bloom/glow | Controlled emissive sources plus renderer-supported glow | Restrained glow with renderer-specific settings and emissive/material fallback |
| Reflections | Probes, Forward+ SSR, selective planar reflection experiment if affordable | Local reflection probes and roughness-based wetness; no required SSR |
| Film look | Tone mapping, grading, subtle film grain, optional dither | Lightweight adjustments or baked material grade; HUD remains sharp |
| Camera effects | Restrained vignette, optional cinematic-only DOF/fringing and authored camera work | Reduced-motion mode, static scope, minimal visual pulses; gameplay clarity over effects |
| Weather and particles | High-tier rain, steam, dust, wet surfaces, bounded decals | Sparse culled effects, static wetness, capped particle count and overdraw |
| Sampling and output | Compare AA, render resolution and sharpening | Preserve HUD resolution; lower 3D render scale if supported and measured |
| Geometry/animation | Original low-poly meshes; character/weapon rigs and layered animation | LODs, texture atlases, shared materials, bakeable poses and bounded bone counts |

Forward+ is the advanced desktop route; true volumetric fog and SSR are Forward+-only features in current Godot documentation. Mobile and Compatibility must use appropriate substitutes. Glow, tonemapping and available SSAO behavior vary by renderer/build; verify on target hardware. **Do not use heavy desktop effects as a requirement for the Android build.** Start with a portable look then layer additional effects on supported desktop hardware.

Suggested measurement targets, not verified performance: a 30 FPS minimum tier (33.3 ms/frame) and a 60 FPS preferred tier (16.7 ms/frame), with separate quality presets and actual device profiling. Record GPU/CPU frame times, percentile or worst spikes, draw calls, VRAM/texture estimates, triangle counts, particle counts and animation cost. Lock budgets only after measuring representative devices. Keep hero visual quality, readability and stable frame pacing ahead of expensive effects.

## Daily acceptance / evidence

For every entry below, save the editable source, asset/scene export where applicable, actual render or concrete quantitative/test evidence, build/renderer/preset, relevant regression results, known defects, and Git checkpoint. A concept drawing is useful preproduction evidence, but it does not establish in-engine implementation. Actual mobile device, GPU and rendering tests must be explicitly marked pending when unavailable. Review the result at portrait gameplay scale. Check that no UI is obscured, target silhouette is readable, and authored mesh edges or FX do not alter collision. Use measured acceptance and visual review together.

## Daily artistry checklist — 500 days


### Days 001–010 — Preserve the visual foundation (implemented; rendered sign-off pending)

- [ ] **Art Day 001 — Neutral floor and white key:** Capture the fixed neutral scene with the same camera, exposure and shadow settings.
- [ ] **Art Day 002 — Portrait safe composition:** Record 540×960 and narrow/tall viewport bounds, including top and bottom reserved areas.
- [ ] **Art Day 003 — Doorway and scale reference:** Compare measured player capsule, door and eye-height in the reference scene.
- [ ] **Art Day 004 — Collision vs camera framing:** Capture body/view direction readout and verify that comfort roll does not change aim.
- [ ] **Art Day 005 — Contrast-safe touch trail:** Capture dark and bright trace examples; confirm stroke centers and endpoints remain visible.
- [ ] **Art Day 006 — Gesture states:** Capture focus ring, cancel cross and movement arrow in grayscale as well as color.
- [ ] **Art Day 007 — Actual dash direction:** Record a dash, redirect and kick with arrow aligned to accepted velocity.
- [ ] **Art Day 008 — Low-vault horizon:** Record approach, airborne apex and landing; verify bounded visual bank.
- [ ] **Art Day 009 — Redirect pips:** Capture full, partial and empty charges plus landing refill.
- [ ] **Art Day 010 — Brass kick edges:** Capture tagged and ordinary surfaces side by side; confirm trim remains collision-free.

### Days 011–020 — First hero character and weapon; imported, device sign-off pending

Implementation evidence: [Art 011–020 report](visual/ART_011_020_PROGRESS.md). Art 013 needs device-distance review; Art 020 needs graphical capture and sign-off.

- [x] **Art Day 011 — Lock visual bible:** Use our original OVERCOAT poster as reference; make an adult-proportioned noir character turnaround, slate/amber/ivory palette and three silhouette rules.
- [x] **Art Day 012 — Model hero body:** In Blender, build a low-poly muscular base mesh with readable shoulders, forearm, palms and realistic scale; save editable source.
- [ ] **Art Day 013 — Sculpt low-poly face:** Block angular nose, cheekbones, brows, jaw and hair planes; compare front and three-quarter silhouettes at game distance.
- [x] **Art Day 014 — Model striped satin shirt:** Build collar, rolled sleeves, cuffs and controlled folds as original geometry; retain body mesh separately.
- [x] **Art Day 015 — UV unwrap clothing and skin:** Pack texture islands, assign material slots and check checkerboard stretch around wrists and seams.
- [x] **Art Day 016 — Paint character textures:** Author stylized skin, hair, striped fabric, roughness and subtle wear; reserve restrained stain variant, not default gore.
- [x] **Art Day 017 — Rig and pose hero:** Build a simple skeleton; weight-test elbows, wrists and shoulders in idle and aiming poses.
- [x] **Art Day 018 — Import hero into practice arena:** Export GLB, set scale, align original head/torso/limb regions separately from clothing and replace the visible block mannequin.
- [x] **Art Day 019 — Model first fictional weapon and hands:** Create low-poly receiver, grip, sight, gloves or bare hand mesh with distinctive silhouette; import as visual-only viewmodel.
- [ ] **Art Day 020 — Hero preview milestone:** Light and pose hero/weapon in the existing arena, capture portrait idle and aim comparisons; fix the largest silhouette or clipping issue.

### Days 021–030 — First art-directed playable arena

- [ ] **Art Day 021 — Establish hero arena composition:** Design an original rail-yard/foundry lane with foreground, midground and background; preserve existing navigable and collision geometry.
- [ ] **Art Day 022 — Replace block walls:** Model modular brick, stone plinth and steel panel skins over tested collision shells; no new collision from dressing.
- [ ] **Art Day 023 — Floor material set:** Author tileable paving, grime and subtle wetness textures; compare repetition at normal gameplay speed.
- [ ] **Art Day 024 — Cover props:** Replace cube visuals with shipping crates and industrial cabinets; silhouettes match existing cover extents.
- [ ] **Art Day 025 — Doors and industrial framing:** Build doors, lintels, pipes and beams; retain player clearance and mark only kick-enabled surfaces.
- [ ] **Art Day 026 — Set dressing pass:** Place crates, rail inlays, chains and signs with narrative purpose; leave aim lanes and thumb-safe view clear.
- [ ] **Art Day 027 — Lighting setup:** Set warm key, cool fill and selective lanterns; tune exposure against neutral skin and brass references.
- [ ] **Art Day 028 — Atmospheric depth:** Add distance/height fog, restrained haze cards and three readable depth layers without hiding target contours.
- [ ] **Art Day 029 — Wet ground and reflection probe:** Create puddle patches using roughness variation and localized reflection; compare off/on and keep dry fallback.
- [ ] **Art Day 030 — First cinematic arena milestone:** Capture 540×960 gameplay and three reference camera views; compare against poster palette, remove visual clutter and obvious placeholder silhouettes.

### Days 031–040 — Film-quality lighting and scalable post-processing

- [ ] **Art Day 031 — Renderer capability matrix:** Test Compatibility, Mobile and Forward+ on actually available hardware; record support and GPU timings per effect.
- [ ] **Art Day 032 — Physically based materials:** Create calibrated metal/nonmetal, roughness, normal and AO swatches; avoid glow baked into base color.
- [ ] **Art Day 033 — Baked lighting prototype:** Compare static lightmaps or authored ambient/vertex lighting with dynamic-only baseline; confirm moving targets remain lit.
- [ ] **Art Day 034 — Volumetric fog lab:** On Forward+ create one bounded fog volume and lit shaft; compare with no fog using fixed camera and GPU timing.
- [ ] **Art Day 035 — Mobile light-shaft fallback:** Build low-overdraw geometry or fog cards for Mobile/Compatibility; match desktop composition without volumetric dependence.
- [ ] **Art Day 036 — Bloom and emissive glow:** Tune lantern/sign emissive values and renderer-supported glow; preserve HUD text and prevent washed-out highlights.
- [ ] **Art Day 037 — Ambient occlusion:** Compare available SSAO with baked AO or contact-shadow material; prevent dirty halos or blackened silhouettes.
- [ ] **Art Day 038 — Reflection quality:** Test localized probes, selective planar or SSR experiment on supported desktop renderer; keep rough wet material fallback.
- [ ] **Art Day 039 — Film response and grading:** Tune exposure, tonemap, subtle vignette and color grade; preserve skin, target separation and ivory UI contrast.
- [ ] **Art Day 040 — Post-processing benchmark:** Compare no-effects, mobile-quality and cinematic presets in identical frames; record feature support and measured cost.

### Days 041–050 — First polished vertical slice and modular production rules

- [ ] **Art Day 041 — Recoil and hand placement:** Replace floating weapon impression with bound wrist pose, safe near-plane clearance and readable recoil recovery.
- [ ] **Art Day 042 — Aiming animation polish:** Test scoped and unscoped poses, sight alignment and controlled transition; never alter validated hit direction.
- [ ] **Art Day 043 — Impact feedback pass:** Use stylized spark/dust, brief marks and optional restrained blood feedback; cap particles and decal lifetime.
- [ ] **Art Day 044 — Practice HUD art pass:** Reduce diagnostic clutter; add clear health, time, loadout and gesture shapes with consistent spacing.
- [ ] **Art Day 045 — Day 045 showcase:** Capture real idle, dash, aim, hit and reset frames plus short clip; record render tier and remaining greybox areas.
- [ ] **Art Day 046 — Artist naming and folders:** Standardize source .blend, textures, GLB, Godot scene and material names; record license and ownership.
- [ ] **Art Day 047 — Asset validation script:** Check import scale, texture dimensions, normals, pivots and missing materials; test a deliberately bad asset.
- [ ] **Art Day 048 — Modular kit grid:** Define snapping cells, door and wall dimensions and transform convention; assemble three modules without cracks.
- [ ] **Art Day 049 — Texture atlas prototype:** Pack wall trims and repeatable motifs; compare material count and mip behavior.
- [ ] **Art Day 050 — Art budget baseline:** Measure triangles, textures, draw calls, CPU/GPU frame time and memory in the showcase; publish targets as goals.

### Days 051–060 — Industrial architecture kit I

- [ ] **Art Day 051 — Brick facade A:** Build an original narrow brick facade with clear relief and repeating material; check seams.
- [ ] **Art Day 052 — Brick facade B:** Create alternate window rhythm and lintel detailing using shared dimensions.
- [ ] **Art Day 053 — Stone foundation module:** Model worn masonry and edge variation below walls; test corner alignment.
- [ ] **Art Day 054 — Iron pillar kit:** Create column, base and capitals with shared atlas and unobstructed gameplay paths.
- [ ] **Art Day 055 — Window and shutter kit:** Build opaque, lit and boarded variants; avoid unintended window collisions.
- [ ] **Art Day 056 — Archway module:** Model brick voussoirs and inner shadow surfaces; test capsule and sight line with existing collision.
- [ ] **Art Day 057 — Door set:** Create service, warehouse and locked-door skins; align interaction marker positions.
- [ ] **Art Day 058 — Roof and cornice kit:** Build readable roofline/overhang modules from ground camera; use low-detail distant geometry.
- [ ] **Art Day 059 — Facade variations:** Author color, grime and signage variants with original textures, not asset copies.
- [ ] **Art Day 060 — Industrial kit review:** Assemble a compact street block from the modules; record seam, lighting and instancing checks.

### Days 061–070 — Surfaces, props and procedural dressing

- [ ] **Art Day 061 — Weathered brick textures:** Author albedo, normal, roughness and optional AO using shared texel density.
- [ ] **Art Day 062 — Aged steel materials:** Build brushed, oxidized and painted variants; contrast under neutral and warm keys.
- [ ] **Art Day 063 — Brass calibration:** Set brass edge material values and wear; test readability without making whole walls glow.
- [ ] **Art Day 064 — Wood shipping props:** Model low-poly wood crate, barrel and pallet meshes with fictional markings.
- [ ] **Art Day 065 — Concrete wear:** Paint layered grime and wear transitions; ensure decals do not camouflage gameplay cues.
- [ ] **Art Day 066 — Industrial clutter set:** Create pipes, vents, control boxes and cable brackets with shared materials.
- [ ] **Art Day 067 — Set-dressing placement rules:** Define deterministic seed and spacing rules; no prop placement through walls or routes.
- [ ] **Art Day 068 — Instanced placements:** Use MultiMesh for repeated decorative assets; compare draw calls and bounds.
- [ ] **Art Day 069 — Decal atlas:** Author sparse scuffs, leaks, stencil labels and cracks; benchmark projected versus mesh alternatives.
- [ ] **Art Day 070 — Material library review:** Save thumbnail contact sheet and render comparison with documented budgets.

### Days 071–080 — Lighting systems and reflection detail

- [ ] **Art Day 071 — Night exterior rig:** Configure moon/cool ambient, lamp warm pools and safe brightness anchors.
- [ ] **Art Day 072 — Interior indirect rig:** Design believable fill around machinery; test baked vs dynamic ambient.
- [ ] **Art Day 073 — Shadow tuning:** Tune cascade/bias/range per renderer, inspect acne and peter-panning near the hero.
- [ ] **Art Day 074 — Localized reflection probes:** Place volumes for dry and wet areas; verify boundaries and moving object response.
- [ ] **Art Day 075 — Wetness mask shader:** Create controllable roughness/wet patches without global mirror floors.
- [ ] **Art Day 076 — Planar reflection experiment:** On supported tier, test one selective surface and resolution limits; compare probe fallback.
- [ ] **Art Day 077 — Screen-space reflection experiment:** Evaluate visible/occluded objects on Forward+; record artifacts and cost.
- [ ] **Art Day 078 — Baked lightmap UVs:** Create secondary UV channels for static modules, validate overlaps and bake sample block.
- [ ] **Art Day 079 — Light-source art:** Create lamps with believable fixtures, flicker-safe brightness and emissive core materials.
- [ ] **Art Day 080 — Lighting review:** Compare reference frames of street and interior; establish no-effect and high-quality presets.

### Days 081–090 — Atmospheric depth and weather

- [ ] **Art Day 081 — Ground haze:** Author low-contrast distance fog and stable perspective separation across arena routes.
- [ ] **Art Day 082 — Local mist cards:** Create transparent mist textures with depth fade where supported; limit fill-rate overlap.
- [ ] **Art Day 083 — Volumetric spotlight study:** Tune Forward+ scattering and beam boundaries; validate against desktop performance.
- [ ] **Art Day 084 — Fog volume motion:** Animate subtle local mist drift; prevent excessive temporal ghosting during dash.
- [ ] **Art Day 085 — Rain system:** Build lightweight falling droplets and optional high-tier near-camera streaks; verify visibility.
- [ ] **Art Day 086 — Puddle ripple variant:** Add localized low-frequency ripple material; use static normal map on low tier.
- [ ] **Art Day 087 — Rain-darkened brick:** Adjust roughness and edge highlights per wetness mask; keep material readable.
- [ ] **Art Day 088 — Steam/smoke vents:** Prototype low-density emitters with bounded lifetimes and culling.
- [ ] **Art Day 089 — Dust mote lighting:** Add sparse slow particles near warm shafts; disable if overdraw exceeds budget.
- [ ] **Art Day 090 — Weather review:** Test dry, mist and rain presets at identical landmarks; retain competitive clarity.

### Days 091–100 — Shader and post-processing craft

- [ ] **Art Day 091 — Glow threshold ladder:** Tune calibrated emissive swatches; measure clip, halo size and reticle contrast.
- [ ] **Art Day 092 — Color grading LUT:** Create original neutral-to-noir LUT or adjustments equivalent; export documented strength.
- [ ] **Art Day 093 — Exposure stability:** Compare bright doorway and dark room transitions; clamp adaptation or use stable authored exposure.
- [ ] **Art Day 094 — Film grain shader:** Implement subtle stable screen-space grain without crumbling UI or motion readability.
- [ ] **Art Day 095 — Dither and pixel texture:** Test low-intensity retro dithering on textures and/or fullscreen pass; avoid text damage.
- [ ] **Art Day 096 — Sharpening and anti-aliasing:** Compare native, MSAA and suitable AA settings; record edge quality and cost.
- [ ] **Art Day 097 — Optional chromatic fringing:** Prototype restrained edge effect only for cinematic mode; ensure gameplay off by default.
- [ ] **Art Day 098 — Vignette and black levels:** Tune edge tone and near-black detail; check visible opponents on both dark/light backgrounds.
- [ ] **Art Day 099 — Depth of field:** Reserve for inspection and promo cameras; never obscure active combat reticle.
- [ ] **Art Day 100 — Post-process preset review:** Publish OFF, performance and cinematic comparisons; document unsupported effects and fallback.

### Days 101–110 — Procedural graphics slice and arena editor visuals

- [ ] **Art Day 101 — Arena tile preview:** Create a neutral inspection treatment for procedural tiles and grid outlines.
- [ ] **Art Day 102 — Seed consistency:** Compare dressing and lighting in fixed seeds; version art rules and identify alternate routes.
- [ ] **Art Day 103 — Cover visibility:** Check prop silhouette against hit/collision volume from three approach angles.
- [ ] **Art Day 104 — Selection highlight:** Add non-color-only outline and handles to buildable modules.
- [ ] **Art Day 105 — Placement ghost:** Design valid/invalid appearance with shape and text, not hue alone.
- [ ] **Art Day 106 — Object gizmos:** Build clear translate/rotate/scale affordances that remain legible in fog.
- [ ] **Art Day 107 — Arena thumbnail camera:** Render consistent camera and crop for approved layouts; record seed and revision.
- [ ] **Art Day 108 — Procedural lighting validation:** Ensure spawn, target and traversal lanes have balanced luminance across seeds.
- [ ] **Art Day 109 — Art kit stress test:** Profile repeated modules at maximum planned density and fix dominant bottleneck.
- [ ] **Art Day 110 — Day 110 graphics slice:** Export actual arena screenshots and profiler report; reject seams, broken materials or unreadable routes.

### Days 111–120 — Character production kit and original cast

- [ ] **Art Day 111 — Character style sheet:** Define adult proportions, outfit range, head planes, silhouette and color rules from original concepts.
- [ ] **Art Day 112 — Hero mesh refinement:** Clean topology around shoulders, elbows and fingers; compare pose deformation.
- [ ] **Art Day 113 — Hero hair options:** Create two original angular hair silhouettes and low-poly groom materials.
- [ ] **Art Day 114 — Hero face textures:** Paint brows, eyes, skin planes and beard stubble; maintain neutral skin under colored light.
- [ ] **Art Day 115 — Hero outfit variant A:** Model long overcoat over simple undershirt with independent garment topology.
- [ ] **Art Day 116 — Hero outfit variant B:** Create Italian pinstripe satin variant and rolled sleeve material; avoid changing hit regions.
- [ ] **Art Day 117 — Rival A silhouette:** Design original contrasting body/outfit silhouette and turnaround.
- [ ] **Art Day 118 — Rival A mesh:** Build body, face and clothing with shared skeleton proportions where appropriate.
- [ ] **Art Day 119 — Rival B silhouette:** Create original character with separate head shape and garment language.
- [ ] **Art Day 120 — Cast board:** Render hero and two rivals under the same neutral key and noir key; assess distinction at distance.

### Days 121–130 — Character UV, rigging and clothes

- [ ] **Art Day 121 — Shared skeleton contract:** Define bone hierarchy, naming, scale and rest pose; import validation checks.
- [ ] **Art Day 122 — Skin weighting test:** Adjust elbows, wrists, fingers, hips and knees in a pose sheet; log deformation bugs.
- [ ] **Art Day 123 — Coat weighting:** Create coat skinned panels with predictable motion; prevent mesh intersection during vault.
- [ ] **Art Day 124 — Garment seams:** Texture buttons, cuffs, seams and satin folds using atlas/material slots.
- [ ] **Art Day 125 — Coat cloth approximation:** Prototype keyed or bone-driven coat tails; prefer deterministic constrained motion.
- [ ] **Art Day 126 — Facial rig basics:** Add blink, brows, jaw and restrained expression blend shapes; verify export.
- [ ] **Art Day 127 — Accessory sockets:** Establish hat, collar and eyewear attachment points; check scope silhouette.
- [ ] **Art Day 128 — Hair LOD:** Build simplified hair/face variant with preserved silhouette in mid-distance.
- [ ] **Art Day 129 — Clothing damage variant:** Author optional restrained stains/scuffs as material switch; maintain mature 16+ intent, no graphic injury.
- [ ] **Art Day 130 — Character asset review:** Export GLB, compare source and game import, confirm independent collision/raycast volumes.

### Days 131–140 — Locomotion, traversal and animation quality

- [ ] **Art Day 131 — Neutral idle:** Author breathing and stance at rest; suppress distracting looping noise.
- [ ] **Art Day 132 — Walk cycle:** Animate weight transfer and planted feet; use root-motion policy compatible with engineering.
- [ ] **Art Day 133 — Sprint posture:** Create distinctive forward-leaning locomotion; check character silhouette.
- [ ] **Art Day 134 — Low vault animation:** Match validated flight envelope with takeoff, tucked pose, landing; no physics changes.
- [ ] **Art Day 135 — Air redirect animation:** Add controlled torso rotation and recovery that reflects actual accepted movement.
- [ ] **Art Day 136 — Wall-kick animation:** Align pose and foot contact with tagged wall; avoid clipping and fake hit timing.
- [ ] **Art Day 137 — Turn in place:** Animate controlled foot reposition and torso follow-through.
- [ ] **Art Day 138 — Landing variants:** Blend low/high impact landings based on validated motion events; reduce motion option.
- [ ] **Art Day 139 — Animation transitions:** Test blend tree interruptibility and pose recovery from cancel/reset.
- [ ] **Art Day 140 — Locomotion sheet:** Capture keyframes and video on three character silhouettes, compare feet and garment clipping.

### Days 141–150 — Weapon art, first-person hands and combat animation

- [ ] **Art Day 141 — Fictional weapon family:** Create original shape sheets for Long Glass, Iron Sight and Brass Heavy; map IDs to visuals.
- [ ] **Art Day 142 — Long Glass mesh:** Detail silhouette, stock/receiver/sight geometry with low-poly bevels.
- [ ] **Art Day 143 — Iron Sight mesh:** Build compact distinct silhouette and original iron-sight geometry.
- [ ] **Art Day 144 — Brass Heavy mesh:** Build bulkier fictional shape, brass accents and grip; avoid real-world replica.
- [ ] **Art Day 145 — Weapon atlas:** Paint worn steel, brass, wood or grip materials; use shared texture memory.
- [ ] **Art Day 146 — Hand grip pose library:** Author hand positioning for all three viewmodels; compare wrist clipping and finger silhouette.
- [ ] **Art Day 147 — Equip animation:** Animate holster/raise transition for each; preserve gameplay readiness gating.
- [ ] **Art Day 148 — Recoil animation tiers:** Match three game profiles with different visual return curves; no gameplay aim changes.
- [ ] **Art Day 149 — Hit reaction presentation:** Animate non-graphic stagger/round defeat on target events; no extra damage.
- [ ] **Art Day 150 — Weapon art review:** Capture all weapon views, scoped views and recoil across portrait sizes; log near-plane and pose checks.

### Days 151–160 — Character LOD and first mobile renderer pass

- [ ] **Art Day 151 — Third-person LODs:** Create near/mid/far mesh variants retaining cast silhouette.
- [ ] **Art Day 152 — Texture mip and resolution:** Compare texture readability at target distances and reduce unused atlas space.
- [ ] **Art Day 153 — Character attachment QA:** Check accessories across skeletons, poses and lower LODs.
- [ ] **Art Day 154 — Animation retarget check:** Reuse compatible authored motions while preserving character proportions.
- [ ] **Art Day 155 — Day 155 cast milestone:** Export rigged hero, rivals, three viewmodels and animation test sheet with actual comparisons.
- [ ] **Art Day 156 — Mobile device matrix:** Choose representative low/mid/high Android and desktop target profiles; record renderer and RAM.
- [ ] **Art Day 157 — Material simplification:** Define low-tier shader variant with fewer samples and correct base color.
- [ ] **Art Day 158 — Light count budget:** Measure active lights in reference route; prioritize authored key and readable silhouette.
- [ ] **Art Day 159 — Shadow tier settings:** Tune distance/resolution by tier; preserve contact cues using cheap fallbacks.
- [ ] **Art Day 160 — Mobile fallback review:** Compare first playable route with cinematic preset and minimum tier; document differences.

### Days 161–170 — GPU budgets and responsive presentation

- [ ] **Art Day 161 — Draw-call profiling:** Capture fixed route, identify repeated geometry and excessive material switches.
- [ ] **Art Day 162 — Mesh batch optimization:** Merge compatible static decorative meshes; compare culling vs batch cost.
- [ ] **Art Day 163 — Occlusion culling:** Test hidden interior segments and occluders; confirm no visible pop at doorways.
- [ ] **Art Day 164 — Visibility ranges:** Author LOD thresholds and fade policy; inspect rapid dash transitions.
- [ ] **Art Day 165 — Texture compression:** Compare platform export formats and texture artifacts on target hardware.
- [ ] **Art Day 166 — Particle budget:** Cap per-emitter count, lifetime and transparency overlap; test busy arena.
- [ ] **Art Day 167 — Volumetric fallback optimization:** Reduce fog card overlap and shader complexity; compare frame-time baseline.
- [ ] **Art Day 168 — Dynamic resolution experiment:** Benchmark supported render scaling with text/HUD kept native resolution.
- [ ] **Art Day 169 — Render frame pacing:** Record long-run frame time percentiles during repeated movement and shooting.
- [ ] **Art Day 170 — Touch latency and visuals:** Compare input-to-feedback timing across tiers; keep guide response independent of render effects.

### Days 171–180 — Safe area, accessibility and polish under constraints

- [ ] **Art Day 171 — Device safe-area check:** Capture two narrow and two tall viewport layouts; ensure notches do not cover status.
- [ ] **Art Day 172 — Thumb reach review:** Compare left/right preferred-hand modes during dash, aim and cancel.
- [ ] **Art Day 173 — Contrast modes:** Add optional high-contrast reticle and status indicators; ensure readability on all materials.
- [ ] **Art Day 174 — Reduced-motion preset:** Turn off cosmetic shake, flicker, intense grain and camera-only pulses where appropriate.
- [ ] **Art Day 175 — HUD scale presets:** Verify health and time text on target small screens without covering aim.
- [ ] **Art Day 176 — Scoped visibility:** Test scope mask, viewmodel bounds and opposing silhouette at all FOV profiles.
- [ ] **Art Day 177 — Thermal stress scene:** Repeat representative route for sustained duration; log temperature proxy/frame-time trends if available.
- [ ] **Art Day 178 — Texture memory audit:** Remove unused imports and excessive resolutions; record exported memory estimates.
- [ ] **Art Day 179 — Glare and fog readability:** Tune bright lanterns and fog in extreme cases; no aim obstruction.
- [ ] **Art Day 180 — Mobile visual review:** Publish real device screenshots and performance measurements where available; distinguish simulation evidence.

### Days 181–190 — Android art gate and player interface language

- [ ] **Art Day 181 — Android export art check:** Confirm models, fonts, textures, materials and shader variants survive a real export.
- [ ] **Art Day 182 — Installation visual check:** Verify icon, splash, portrait startup and safe settings on device.
- [ ] **Art Day 183 — Preset selection UI:** Design clear low/medium/high appearance options with readable explanations.
- [ ] **Art Day 184 — Renderer fallback messaging:** Show friendly compatibility warning or auto fallback; avoid empty or black world.
- [ ] **Art Day 185 — Day 185 mobile gate:** Assemble screenshots plus actual device data when available; list unresolved platforms.
- [ ] **Art Day 186 — Player interface style tile:** Define type, panel spacing, icons, ivory/brass accents and focus states.
- [ ] **Art Day 187 — Home screen composition:** Design serious noir title/menu hierarchy with immediate Play access.
- [ ] **Art Day 188 — Navigation motion:** Prototype restrained transitions and reduced-motion variants; avoid heavy fullscreen effects.
- [ ] **Art Day 189 — Profile card:** Draft avatar, identity, level and match history presentation without fake statistics.
- [ ] **Art Day 190 — Interface review:** Test keyboard/touch navigation, text contrast and 320px readability.

### Days 191–200 — Rival discovery and profile presentation

- [ ] **Art Day 191 — Rival card composition:** Design portrait card with character artwork, alias, verified match data and challenge action.
- [ ] **Art Day 192 — Portrait crop system:** Author safe crops for hero and rivals across aspect ratios; prevent clipped faces.
- [ ] **Art Day 193 — Rival feed rhythm:** Design swipe feedback and loading placeholders using native UI structure.
- [ ] **Art Day 194 — Empty discovery state:** Create informative empty view with retry and no fabricated rivals.
- [ ] **Art Day 195 — Challenge overlay:** Make accept/decline actions unambiguous and thumb-reachable.
- [ ] **Art Day 196 — Match history visual:** Distinguish win/loss/draw by symbol, text and color.
- [ ] **Art Day 197 — Stat layout:** Set clear comparison scale, labels and unit formatting for supplied metrics.
- [ ] **Art Day 198 — Profile customization preview:** Use a separate turntable scene with original garment and face variants.
- [ ] **Art Day 199 — Avatar fallback:** Create original silhouette placeholders when artwork is absent.
- [ ] **Art Day 200 — Player discovery review:** Walk three realistic tasks using mock data clearly labeled; record usability issues.

### Days 201–210 — Wardrobe, cosmetic art and inventory

- [ ] **Art Day 201 — Wardrobe icon set:** Create original silhouettes for coats, shirts, headgear and accessories.
- [ ] **Art Day 202 — Item thumbnail rig:** Standardize neutral/hero lighting, background and crop for each cosmetic.
- [ ] **Art Day 203 — Garment catalog:** Make variant identity, silhouette and material names consistent.
- [ ] **Art Day 204 — Rarity presentation:** If rarity exists, use accessible labels/icons without deceptive visual emphasis.
- [ ] **Art Day 205 — Selection preview:** Highlight selected outfit with clear active state and undo.
- [ ] **Art Day 206 — Equip transition:** Add short restrained animation and explicit completion state tied to validated equip event.
- [ ] **Art Day 207 — Accessory conflict visuals:** Show unavailable combinations with reason, not color alone.
- [ ] **Art Day 208 — Inventory empty/loading states:** Create responsive placeholders and retry path.
- [ ] **Art Day 209 — Original cosmetic pack one:** Author a small interchangeable noir garment set with license and texture checks.
- [ ] **Art Day 210 — Wardrobe review:** Compare thumbnail and actual in-engine appearance; check every attachment in motion.

### Days 211–220 — Arena browsing and creation experience

- [ ] **Art Day 211 — Arena discovery layout:** Design searchable preview cards with actual authored thumbnail and creator data.
- [ ] **Art Day 212 — Thumbnail generation tool:** Capture arena previews at standardized height and exposure.
- [ ] **Art Day 213 — Arena category icons:** Create readable original symbols for urban, warehouse, industrial and authored variants.
- [ ] **Art Day 214 — Arena details page:** Highlight terrain, route type and version; label unavailable metrics.
- [ ] **Art Day 215 — Builder toolbar layout:** Keep essential actions accessible without hiding arena preview.
- [ ] **Art Day 216 — Asset palette:** Group modules by structural, props and lighting use; consistent thumbnail scale.
- [ ] **Art Day 217 — Valid placement material:** Use shape-coded preview and clear collision warning.
- [ ] **Art Day 218 — Undo/redo feedback:** Show state changes and restore scene preview without redundant animation.
- [ ] **Art Day 219 — Preview quality switch:** Allow low/high art preview without altering saved arena geometry.
- [ ] **Art Day 220 — Builder usability review:** Test selection, placement and publication preview with visual evidence.

### Days 221–230 — User-facing progression and store-safe visuals

- [ ] **Art Day 221 — Progress presentation:** Design objective and milestone UI from actual data; no fake achievements.
- [ ] **Art Day 222 — Milestone iconography:** Create coherent original icon set for traversal, duels and exploration.
- [ ] **Art Day 223 — Reward preview:** Distinguish earned, locked and available items with text and symbols.
- [ ] **Art Day 224 — Settings hierarchy:** Group input, audio, display and accessibility controls.
- [ ] **Art Day 225 — Audio-visual cue coordination:** Pair actual UI and gameplay sounds with visible indicators; avoid constant flashes.
- [ ] **Art Day 226 — Loading screen art:** Create original arena illustration and factual status/progress when available.
- [ ] **Art Day 227 — Error states:** Design connection, unavailable service and retry messages with calm hierarchy.
- [ ] **Art Day 228 — Privacy and consent UI:** Keep choices clear and legible; no buried controls.
- [ ] **Art Day 229 — Localization stress pass:** Test longer strings, line wraps and fallback fonts in portrait layout.
- [ ] **Art Day 230 — Platform UI review:** Audit route discoverability and accessible interactions against engineering states.

### Days 231–240 — Platform polish and multiplayer visual contracts

- [ ] **Art Day 231 — UI component gallery:** Capture all reusable panels, buttons, status states and typographic sizes.
- [ ] **Art Day 232 — Responsive menu QA:** Test short/tall layouts and hardware back behavior.
- [ ] **Art Day 233 — Account avatar presentation:** Confirm real account identity and fallback image handling.
- [ ] **Art Day 234 — Profile export/presentation:** Create clean user-owned summary with readable data; no unsupported claims.
- [ ] **Art Day 235 — Day 235 platform art gate:** Record representative user paths and actual responsive captures.
- [ ] **Art Day 236 — Duel staging concept:** Design pre-round lobby with two characters and arena context.
- [ ] **Art Day 237 — Opponent silhouette readability:** Compare hero/rival colors and forms against dark and bright cover.
- [ ] **Art Day 238 — Team/side marker system:** Design shape+text identifiers independent of skin color or cosmetics.
- [ ] **Art Day 239 — Presence status:** Show joined, loading, ready and disconnected from actual network state.
- [ ] **Art Day 240 — Multiplayer visual contract:** Map presentation signals to authoritative engineering state; no synthetic outcomes.

### Days 241–250 — Match entry, countdown and synchronization

- [ ] **Art Day 241 — Matchmaking waiting view:** Provide calm waiting animation, cancel and factual state labels.
- [ ] **Art Day 242 — Opponent introduction:** Create portrait reveal card with actual opponent alias and outfit.
- [ ] **Art Day 243 — Arena loading preview:** Show map art and readiness without exposing hidden gameplay positions.
- [ ] **Art Day 244 — Round countdown:** Animate readable 3–2–1 state without excessive flash; bind to authoritative time.
- [ ] **Art Day 245 — Starting position framing:** Verify control restore and camera alignment on round start.
- [ ] **Art Day 246 — Remote locomotion pose:** Map received movement state to idle/run pose; no gameplay authority in animation.
- [ ] **Art Day 247 — Remote vault pose:** Map networked airborne state to visual vault animation.
- [ ] **Art Day 248 — Remote kick pose:** Show valid kick reaction from authoritative event; avoid duplicate animation.
- [ ] **Art Day 249 — Remote aim posture:** Present readable aiming animation independent of local camera.
- [ ] **Art Day 250 — Snapshot visual baseline:** Capture local/remote transforms, smoothing and pose state in deterministic fixture.

### Days 251–260 — Networked animation and effects

- [ ] **Art Day 251 — Remote interpolation:** Visualize pose interpolation at controlled packet delay and compare snapping.
- [ ] **Art Day 252 — Reconciliation concealment:** Test bounded cosmetic correction/settling that never changes authority.
- [ ] **Art Day 253 — Remote outfit resolution:** Resolve validated cosmetic IDs to assets and fallback mesh.
- [ ] **Art Day 254 — Remote weapon loadout:** Resolve selected weapon visual and transition from server event.
- [ ] **Art Day 255 — Shot animation dedup:** Fire one visual recoil or remote flash per validated event ID.
- [ ] **Art Day 256 — Impact presentation sync:** Use server result for world mark or target reaction; prevent speculative double effects.
- [ ] **Art Day 257 — Damage cue design:** Show received damage via readable status and restrained screen treatment.
- [ ] **Art Day 258 — Death/round-end animation:** Author non-graphic defeat pose triggered only by authoritative result.
- [ ] **Art Day 259 — Recovery animation:** Restore pose and viewmodel after reset or rematch; clear stale effects.
- [ ] **Art Day 260 — Network visual QA:** Simulate delay, loss and correction; capture visual artifacts and failed cues.

### Days 261–270 — Fairness and competitive readability

- [ ] **Art Day 261 — Spawn-room art:** Create visually distinct neutral staging rooms with equivalent visibility.
- [ ] **Art Day 262 — Arena lighting fairness:** Compare opponent contrast at both ends using fixed exposure and camera.
- [ ] **Art Day 263 — Fog fairness:** Test line-of-sight readability in fog; use identical competitive settings for both players.
- [ ] **Art Day 264 — Cosmetic fairness:** Check outfits do not create hidden silhouettes or alter region boundaries.
- [ ] **Art Day 265 — High contrast visibility:** Compare accessibility outlines/status against gameplay rules without advantage leakage.
- [ ] **Art Day 266 — Hit feedback limits:** Ensure blocked, invalid and miss states remain distinguishable without exposing hidden data.
- [ ] **Art Day 267 — Spectator framing concept:** Design spectator-only view with clear mode and allowed information.
- [ ] **Art Day 268 — Spectator camera cuts:** Prototype smoothing, respectful framing and safe transition at player switch.
- [ ] **Art Day 269 — Round-end score card:** Display actual authoritative round result, timer and winner without invented stats.
- [ ] **Art Day 270 — Fairness art audit:** Capture paired spawn perspectives and three common poses; log contrast and visibility issues.

### Days 271–280 — Duel flows, result polish and replay visualization

- [ ] **Art Day 271 — Duel ready panel:** Add visible readiness, connection and selected loadout states.
- [ ] **Art Day 272 — Inspection mode camera:** Present arena inspection with clear state and restrained depth of field.
- [ ] **Art Day 273 — Round transition:** Create concise fade or diegetic transition without changing server timer.
- [ ] **Art Day 274 — Win result composition:** Present winner based on server result; optional short character pose.
- [ ] **Art Day 275 — Loss result composition:** Keep neutral non-shaming presentation with retry/rematch actions.
- [ ] **Art Day 276 — Draw and abort states:** Distinguish draw, cancel and disconnect with factual copy.
- [ ] **Art Day 277 — Rematch readiness animation:** Show accepted/pending/declined state once per event.
- [ ] **Art Day 278 — Replay timeline design:** Create scrubber with shot, dash, hit and round event markers.
- [ ] **Art Day 279 — Replay camera inspection:** Review actual saved events and shots through allowed camera; label replay mode.
- [ ] **Art Day 280 — Results review:** Test win/loss/draw/abort flows with fixtures and inspect all portrait frames.

### Days 281–290 — Multiplayer beta art pass

- [ ] **Art Day 281 — Latency perception study:** Compare animation jitter and delayed feedback under realistic network conditions.
- [ ] **Art Day 282 — Remote LOD stress:** Test many visible avatars with mesh LOD and texture budgets.
- [ ] **Art Day 283 — Effect replication cap:** Confirm remote shot, impact and movement effects obey caps and cleanup.
- [ ] **Art Day 284 — Network reconnect visuals:** Restore interface and outfit from current state without stale event ghosting.
- [ ] **Art Day 285 — Spectator accessibility:** Check captions, color independence and focus navigation for permitted views.
- [ ] **Art Day 286 — Competitive preset:** Lock readable effects defaults; compare lower device rendering without hidden advantage.
- [ ] **Art Day 287 — Arena preview consistency:** Verify loaded map and preview match actual version, including material variants.
- [ ] **Art Day 288 — Round visual bug triage:** Prioritize clipping, animation duplication and unreadable event feedback.
- [ ] **Art Day 289 — Beta clip capture:** Record real duel footage with build/version label; no staged multiplayer claims.
- [ ] **Art Day 290 — Day 290 multiplayer art gate:** Publish verified dual-client captures, known network conditions and unresolved limitations.

### Days 291–300 — Asset pipeline, CI and visual regression

- [ ] **Art Day 291 — Asset manifest:** List source path, export path, license, author, version and hash for hero assets.
- [ ] **Art Day 292 — Import automation:** Validate GLB scale, materials, texture references and accepted extensions in CI.
- [ ] **Art Day 293 — Art lint rules:** Detect oversized textures, duplicate material names and missing attachments.
- [ ] **Art Day 294 — Canonical reference scene:** Create fixed cameras, pose, light and renderer presets for repeatable captures.
- [ ] **Art Day 295 — Golden frames:** Capture approved graphical reference images with build, GPU and resolution.
- [ ] **Art Day 296 — Image-diff metric:** Compare fixed-region pixel differences and tolerance; require human review of deviations.
- [ ] **Art Day 297 — HUD screenshot fixtures:** Capture idle, aim, cancel, damage, complete and narrow layout states.
- [ ] **Art Day 298 — Character pose fixtures:** Capture neutral, vault, recoil and defeat for each approved cast member.
- [ ] **Art Day 299 — Shader compile smoke:** Validate supported renderer variants/imports in available environments.
- [ ] **Art Day 300 — Regression review:** Introduce intentional changed texture/offset in fixture and prove report catches it.

### Days 301–310 — Production asset automation and delivery

- [ ] **Art Day 301 — Texture inventory scanner:** Generate dimensions, compression format and estimated memory table.
- [ ] **Art Day 302 — Mesh complexity scanner:** Record triangles, materials, bones and LODs; flag above defined budget.
- [ ] **Art Day 303 — Duplicate asset finder:** Identify byte-identical and visually redundant imports; review before removing.
- [ ] **Art Day 304 — License completeness check:** Require explicit original/permitted source metadata; flag missing.
- [ ] **Art Day 305 — Deterministic export config:** Lock export orientation, consistent normals and texture paths.
- [ ] **Art Day 306 — Import cache hygiene:** Confirm clean checkout reimports all assets; exclude generated caches from Git.
- [ ] **Art Day 307 — Asset build packaging:** Build repeatable asset bundle with manifest and verified relative paths.
- [ ] **Art Day 308 — Dynamic preload audit:** Inspect materials and meshes loaded on arena entry; measure hitch sources.
- [ ] **Art Day 309 — Loading visual progress:** Tie loading screen to measured stages when exposed; avoid fake percentages.
- [ ] **Art Day 310 — Asset pipeline gate:** Rebuild from clean source and compare manifests and actual rendered frame.

### Days 311–320 — Performance monitoring and visual diagnostics

- [ ] **Art Day 311 — GPU frame capture plan:** Define reference route, duration and settings for comparable timing.
- [ ] **Art Day 312 — CPU/GPU overlay design:** Create developer-only metrics for frame time, draw calls and memory.
- [ ] **Art Day 313 — Renderer state display:** Show renderer, tier and enabled effects in debug overlay.
- [ ] **Art Day 314 — Shader variant counters:** Track compilation warnings and asset load failures in developer view.
- [ ] **Art Day 315 — Frame spike markers:** Correlate visible hitch with scene change, particle burst or shader warm-up.
- [ ] **Art Day 316 — LOD diagnostics:** Add debug color labels for active mesh level; disable in production view.
- [ ] **Art Day 317 — Fog and overdraw overlay:** Inspect dense translucent areas with profiler and conditional art flags.
- [ ] **Art Day 318 — Light complexity review:** Profile worst-case light/shadow junctions and reduce unnecessary overlap.
- [ ] **Art Day 319 — Memory regression thresholds:** Set platform-specific alert thresholds from real baselines, not guessed benchmarks.
- [ ] **Art Day 320 — Telemetry review:** Capture anonymized visual performance trace with no personal identity data.

### Days 321–330 — Operational build quality and promotional evidence

- [ ] **Art Day 321 — Build badge design:** Put version, preset and revision in developer capture metadata only.
- [ ] **Art Day 322 — Screenshot automation:** Save actual renderer frames on supported graphical agents; fail explicitly if headless.
- [ ] **Art Day 323 — Reference platform matrix:** Assign real or unavailable status to tested OS/GPU/renderer combinations.
- [ ] **Art Day 324 — Visual regression report:** Generate contact sheet, diffs and pass/review classifications with source metadata.
- [ ] **Art Day 325 — Release asset checklist:** Validate icons, fonts, textures, licenses, fallback effects and no missing imports.
- [ ] **Art Day 326 — Crash/recovery UI:** Show actionable status without unearned confidence; preserve original artwork assets.
- [ ] **Art Day 327 — Settings persistence QA:** Confirm saved visual tier restores across restart and supported fallback.
- [ ] **Art Day 328 — Promotional capture rig:** Build cinematic camera path that uses original in-engine art and labels dev build.
- [ ] **Art Day 329 — Milestone gallery:** Produce actual screenshots, clips and comparisons for portfolio evidence.
- [ ] **Art Day 330 — Day 330 operational visual gate:** Archive repeatable build instructions, render test outputs and pending device coverage.

### Days 331–340 — AI experiment presentation and designer tooling

- [ ] **Art Day 331 — AI debug art direction:** Define distinct developer-only overlays for paths, decisions and visibility tests.
- [ ] **Art Day 332 — Navmesh display:** Render optional navmesh edges and blocked zones without modifying simulation.
- [ ] **Art Day 333 — Path trail:** Show actual computed routes with timestamps in developer mode.
- [ ] **Art Day 334 — Perception cone display:** Draw documented simulated perception ranges with explicit debug labels.
- [ ] **Art Day 335 — Cover choice overlay:** Show evaluated candidate positions and score labels from actual agent output.
- [ ] **Art Day 336 — Agent state HUD:** Display finite state or planner stage using concise text from real state.
- [ ] **Art Day 337 — Behavior event markers:** Render decision changes and transitions in a recorded test.
- [ ] **Art Day 338 — Evaluation arena look:** Create neutral benchmark materials so art does not bias measurement.
- [ ] **Art Day 339 — Bot identity styling:** Differentiate test agents with original shapes/labels; avoid fake personality claims.
- [ ] **Art Day 340 — AI visualization review:** Compare developer overlays on/off and check all remain absent from gameplay capture.

### Days 341–350 — AI training environments and variation

- [ ] **Art Day 341 — Training arena palette:** Create neutral reference style separate from competitive art.
- [ ] **Art Day 342 — Scenario tile set:** Author test environment props for defined engineering scenarios only.
- [ ] **Art Day 343 — Goal marker visualization:** Show current measurable task and completion indicator in developer mode.
- [ ] **Art Day 344 — Motion trace visualization:** Trace actual local and agent trajectories with clear legend.
- [ ] **Art Day 345 — Failure replay camera:** Allow controlled inspection of recorded failure frames and event states.
- [ ] **Art Day 346 — Seed comparison panel:** Display deterministic scenario ID, actual result and representative screenshot.
- [ ] **Art Day 347 — Visibility sample review:** Test silhouettes under lighting variations to characterize measured perception.
- [ ] **Art Day 348 — Obstacle category symbols:** Label moving/static/blocked surfaces using debug metadata.
- [ ] **Art Day 349 — Agent test animation:** Configure placeholder animation map for valid movement states; avoid hiding errors.
- [ ] **Art Day 350 — Training visuals gate:** Review repeatability across seeds and separate debug evidence from art showcase.

### Days 351–360 — NPC visual differentiation and animation mapping

- [ ] **Art Day 351 — NPC concept set A:** Design three original supporting-character silhouettes fitting world occupations.
- [ ] **Art Day 352 — NPC base variation:** Reuse compatible skeleton with adult proportion variation and distinct head shapes.
- [ ] **Art Day 353 — NPC clothing palettes:** Create restrained fabric variants using existing atlas and city districts.
- [ ] **Art Day 354 — NPC idle variations:** Author limited breathing, glance and posture loops without excessive motion.
- [ ] **Art Day 355 — NPC walking poses:** Tune walk loops and safe turn animation under actual navigation.
- [ ] **Art Day 356 — NPC interaction pose:** Create conversational stance and hand gesture tied to valid interaction event.
- [ ] **Art Day 357 — NPC scene placement:** Test believable spacing and sight lines; no blockage of gameplay collision zones.
- [ ] **Art Day 358 — NPC LOD strategy:** Compare face/garment readability and draw costs in background populations.
- [ ] **Art Day 359 — Conversation staging:** Design close-up composition with speaker readability and reduced-motion support.
- [ ] **Art Day 360 — NPC art review:** Render group lineup and scene capture; confirm originality and silhouette differentiation.

### Days 361–370 — AI gameplay readability and behavior cues

- [ ] **Art Day 361 — Bot aiming visual:** Present clear aiming posture using actual aim state without invented precision.
- [ ] **Art Day 362 — Bot traversal cues:** Map vault/redirect/kick states to verified animation events.
- [ ] **Art Day 363 — Bot reaction animation:** Distinguish valid hit, blocked action and reset; non-graphic reactions.
- [ ] **Art Day 364 — Bot recovery blending:** Ensure smooth pose change without animation affecting state logic.
- [ ] **Art Day 365 — Bot behavior clarity:** Inspect movement intent visually in varied cover and fog from player perspective.
- [ ] **Art Day 366 — Agent animation fairness:** Compare AI and player-facing cues; avoid hidden or misleading visual states.
- [ ] **Art Day 367 — Agent event dedup:** Prevent duplicate reaction particles from repeated events in fixtures.
- [ ] **Art Day 368 — Crowd effect capping:** Budget background NPC animation and effects by distance and count.
- [ ] **Art Day 369 — Difficulty UI:** Design clear difficulty labels based on actual supported settings.
- [ ] **Art Day 370 — Bot visual QA:** Capture scripted benchmark scenarios and record cue ambiguity or clipping.

### Days 371–380 — AI evaluation dashboards and evidence

- [ ] **Art Day 371 — Evaluation summary layout:** Present actual success/failure metrics with context and units.
- [ ] **Art Day 372 — Trajectory comparison chart:** Compare recorded paths against reference state without fake samples.
- [ ] **Art Day 373 — Scenario gallery:** Render seed-indexed thumbnails from actual test scenes.
- [ ] **Art Day 374 — Failure case contact sheet:** Show distinct verified failure frames and event captions.
- [ ] **Art Day 375 — Agent replay timeline:** Align recorded action markers with state transitions and timestamps.
- [ ] **Art Day 376 — Heatmap study:** Map aggregate verified spatial events with normalization legend.
- [ ] **Art Day 377 — Coverage visualization:** Show evaluated scenarios and missing cases without implying untested performance.
- [ ] **Art Day 378 — Model/version labeling:** Record actual policy/config version in development tools.
- [ ] **Art Day 379 — Accessibility of metrics:** Ensure color-independent legends, contrast and readable axes.
- [ ] **Art Day 380 — AI evidence review:** Compare dashboard numbers with underlying logs and archive reproducible runs.

### Days 381–390 — AI tuning feedback and visual polish

- [ ] **Art Day 381 — Avoidance cue review:** Inspect agent navigation around actual geometry without altering collision.
- [ ] **Art Day 382 — Lighting variation scenarios:** Run controlled tests across dry, dark, warm and fog presets.
- [ ] **Art Day 383 — Clothing/cosmetic robustness:** Compare visible character silhouettes across implemented outfits.
- [ ] **Art Day 384 — Fast-motion readability:** Capture agent movement and target contours during quick traversal.
- [ ] **Art Day 385 — Agent state transition polish:** Refine animation blends only after behavior events are confirmed.
- [ ] **Art Day 386 — Camera inspection controls:** Add safe developer orbit and pause for recorded behavior debugging.
- [ ] **Art Day 387 — Debug overlay performance:** Profile tools off/on and make overlays optional by build.
- [ ] **Art Day 388 — Visual benchmark A/B:** Capture identical seed and route before/after art changes to expose differences.
- [ ] **Art Day 389 — NPC animation cleanup:** Correct feet sliding, intersections and repetitive visible transitions.
- [ ] **Art Day 390 — AI scene polish review:** Produce real gameplay frames with debug tooling hidden and list unresolved behavior limitations.

### Days 391–400 — Original narrative preproduction and world language

- [ ] **Art Day 391 — Story visual bible:** Define original noir setting, themes, serious tone, adult cast and content boundaries.
- [ ] **Art Day 392 — District palette sheets:** Assign distinctive primary palettes to foundry, rail yard and old quarter.
- [ ] **Art Day 393 — Original character story thumbnails:** Visualize cast narrative roles through posture, clothing and original silhouettes.
- [ ] **Art Day 394 — Scene composition boards:** Sketch camera blocking and readable narrative beats; no borrowed film/game framing.
- [ ] **Art Day 395 — Day 395 AI/narrative handoff:** Archive AI visual evidence and separate new story art plans from implemented systems.
- [ ] **Art Day 396 — Opening environment concept:** Create original establishing composition with route, lanterns and atmospheric depth.
- [ ] **Art Day 397 — Narrative prop language:** Design period-inspired fictional labels, objects and signage without copied logos.
- [ ] **Art Day 398 — Story chapter material swatches:** Develop coherent changes in tone across planned chapters.
- [ ] **Art Day 399 — Hero portrait dialogue art:** Create original in-engine or authored profile portrait with neutral expressions.
- [ ] **Art Day 400 — Campaign art preproduction review:** Approve scene list, visual standards and required original assets.

### Days 401–410 — Campaign location one: rail yard

- [ ] **Art Day 401 — Rail-yard blockout adaptation:** Transform validated traversal route into narrative space; preserve movement constraints.
- [ ] **Art Day 402 — Rail models:** Build tracks, crossing and switch decoration using existing floor kit.
- [ ] **Art Day 403 — Freight car exterior:** Author original low-poly wagon silhouette and weathered materials.
- [ ] **Art Day 404 — Station architecture:** Create modular station front, door and platform details.
- [ ] **Art Day 405 — Rail-yard signage:** Design fictional station names and painterly metal signs.
- [ ] **Art Day 406 — Industrial lighting:** Place readable warm lamps and cool ambient along story route.
- [ ] **Art Day 407 — Atmospheric layer:** Create night fog, subtle steam and distant yard silhouettes; profile fallback.
- [ ] **Art Day 408 — Narrative prop set:** Place readable original documents, luggage and work items with clear interaction cues.
- [ ] **Art Day 409 — Story camera angles:** Capture fixed establishing, conversation and exit shots using actual assets.
- [ ] **Art Day 410 — Rail-yard review:** Walk route and inspect lighting, frame time, collision alignment and narrative readability.

### Days 411–420 — Campaign location two: old quarter

- [ ] **Art Day 411 — Street layout:** Compose indoor/outdoor transitions with routes and readable cover.
- [ ] **Art Day 412 — Apartment facade:** Build modular window, lintel and brick variants in original style.
- [ ] **Art Day 413 — Storefront kit:** Design original shop front geometry, signage and shutters.
- [ ] **Art Day 414 — Interior room kit:** Create walls, furniture, floor and lamp assets with shared textures.
- [ ] **Art Day 415 — Interior color grade:** Tune warm interior and cool street contrast; avoid exposure jumps.
- [ ] **Art Day 416 — Window-lighting study:** Prototype light shafts or inexpensive cards; check renderer-specific fallbacks.
- [ ] **Art Day 417 — Street clutter:** Add parked props and weathered details without blocking routes.
- [ ] **Art Day 418 — Night weather pass:** Add rain, puddles and localized haze with preset budgets.
- [ ] **Art Day 419 — Conversation staging:** Compose original character interaction positions and camera angles; subtitle safe zone.
- [ ] **Art Day 420 — Old-quarter review:** Capture walkthrough, inspect clipping, transitions, atmosphere and readability.

### Days 421–430 — Storytelling, cinematics and side-mode separation

- [ ] **Art Day 421 — Story scene transitions:** Build restrained transitions between validated story states.
- [ ] **Art Day 422 — Dialogue typography:** Create accessible subtitles and speaker labels with strong contrast.
- [ ] **Art Day 423 — Lip and facial cues:** Map authored facial poses to approved dialogue assets or timed placeholders.
- [ ] **Art Day 424 — Character closeup lighting:** Tune key/fill/rim for adult face planes and satin textures.
- [ ] **Art Day 425 — Narrative cutscene camera:** Build original camera move with optional skip and reduced motion.
- [ ] **Art Day 426 — Prop inspection:** Create close-up camera and readable original prop labels without distorting game timing.
- [ ] **Art Day 427 — Story continuity test:** Compare clothing, damage variants, palette and location lighting across scenes.
- [ ] **Art Day 428 — Content rating audit:** Review non-graphic violence, language and other content for intended 16+ tone; no rating guarantee.
- [ ] **Art Day 429 — Side-mode style boundary:** Define a clearly separate surreal side-mode look and entry/exit, not comedy in main campaign.
- [ ] **Art Day 430 — Side-mode scene kit:** Create original stylized props distinct from main noir assets and label mode clearly.

### Days 431–440 — Side-mode and campaign atmosphere integration

- [ ] **Art Day 431 — Side-mode visual cues:** Design clear behavior and interaction feedback distinct from serious campaign.
- [ ] **Art Day 432 — Side-mode characters:** Create original comedic silhouettes only within this optional mode.
- [ ] **Art Day 433 — Side-mode effects:** Use restrained playful FX with reduced-motion and flash controls.
- [ ] **Art Day 434 — Return-to-campaign transition:** Restore serious noir palette and HUD without leaking assets across modes.
- [ ] **Art Day 435 — Campaign chapter grading:** Compare before/after color tone and fog across locations using fixed cameras.
- [ ] **Art Day 436 — Narrative continuity sheet:** Verify recurring props, clothing and characters across authored scenes.
- [ ] **Art Day 437 — Chapter title card:** Create original plain titles that support narrative navigation and subtitle placement.
- [ ] **Art Day 438 — Campaign lighting performance:** Profile real story route at supported quality tiers; apply necessary fallbacks.
- [ ] **Art Day 439 — Story clip capture:** Record actual scene footage with build status and no unreleased-content claims.
- [ ] **Art Day 440 — Day 440 campaign visual gate:** Review original art, narrative readability, content boundaries and unresolved story features.

### Days 441–450 — Final integration: cross-mode art consistency

- [ ] **Art Day 441 — Global material audit:** Find duplicate material definitions and inconsistent roughness values.
- [ ] **Art Day 442 — Color palette audit:** Compare title, arena, characters and UI across all modes; preserve distinct side mode.
- [ ] **Art Day 443 — Character scale audit:** Check every cast mesh, accessory and weapon against canonical units.
- [ ] **Art Day 444 — Collision/art alignment audit:** Compare character hitboxes and cover surfaces with visual shapes from three directions.
- [ ] **Art Day 445 — Animation integration audit:** Check equip, aim, vault, hit and reset transitions across supported modes.
- [ ] **Art Day 446 — Effect cleanup audit:** Test every reset, exit and reconnect for stale particles or overlays.
- [ ] **Art Day 447 — HUD integration audit:** Verify status bindings, labels and text hierarchy using actual recorded events.
- [ ] **Art Day 448 — World lighting consistency:** Review exposure, shadow readability, probes and fog at all arena entrances.
- [ ] **Art Day 449 — Preset parity review:** Compare low and high tiers for necessary gameplay cues, not identical pixels.
- [ ] **Art Day 450 — Day 450 integration capture:** Archive verified portrait and desktop visual comparisons with identified defects.

### Days 451–460 — Physical-device and accessibility acceptance

- [ ] **Art Day 451 — Android low-tier route:** Measure frame time, memory and screenshots on available low-tier device or mark unavailable.
- [ ] **Art Day 452 — Android mid-tier route:** Repeat fixed route at medium preset with actual data.
- [ ] **Art Day 453 — Android high-tier route:** Repeat cinematic or high preset if supported; record renderer fallback behavior.
- [ ] **Art Day 454 — Desktop renderer matrix:** Verify actual supported Compatibility/Mobile/Forward+ feature tiers on desktop hardware.
- [ ] **Art Day 455 — Safe-area capture:** Record real notch/cutout and orientation behavior, including system navigation bar.
- [ ] **Art Day 456 — Text scaling and font review:** Test larger text, fallback fonts and longer localized content.
- [ ] **Art Day 457 — Color blindness review:** Compare grayscale and color-vision simulations of health, focus, cancel and multiplayer cues.
- [ ] **Art Day 458 — Flash and motion stress:** Test reduced-motion/low-flash settings across weapon, UI, weather and transitions.
- [ ] **Art Day 459 — Thermal run:** Record sustained frame pacing and device observations where hardware allows.
- [ ] **Art Day 460 — Device acceptance review:** Mark actual pass/fail/unavailable by device; do not claim untested hardware.

### Days 461–470 — Optimization and final visual rendering

- [ ] **Art Day 461 — Geometry cleanup:** Remove unseen triangles, redundant details and poorly weighted meshes after review.
- [ ] **Art Day 462 — Texture atlas cleanup:** Consolidate compatible materials and remove unused textures with manifest verification.
- [ ] **Art Day 463 — LOD transition tuning:** Fix silhouette popping and distracting simplification in movement routes.
- [ ] **Art Day 464 — Instance batching review:** Compare draw-call gains vs culling regressions for modular props.
- [ ] **Art Day 465 — Lighting bake cleanup:** Correct light leaks, seam artifacts and baked inconsistencies on actual hardware.
- [ ] **Art Day 466 — Transparency optimization:** Reduce rain, mist and particle overdraw; verify visual continuity.
- [ ] **Art Day 467 — Reflection artifacts:** Fix probe seams, SSR edge changes and extreme puddle mirror artifacts.
- [ ] **Art Day 468 — Volumetric quality tuning:** Adjust high-tier fog density, noise and volume bounds based on real GPU cost.
- [ ] **Art Day 469 — Bloom and tone finalization:** Tune glare and exposure against neutral references and UI; preserve highlight detail.
- [ ] **Art Day 470 — Frame-time regression review:** Compare latest performance with milestone baseline and explain trade-offs.

### Days 471–480 — Final asset and visual bug triage

- [ ] **Art Day 471 — Character clipping cleanup:** Inspect hero/rivals during all supported poses and weapon switches.
- [ ] **Art Day 472 — First-person near-plane audit:** Check camera-relative models at all FOV and recoil states.
- [ ] **Art Day 473 — Texture seam review:** Inspect high-visibility walls, faces, sleeves and cover edges in context.
- [ ] **Art Day 474 — Animation edge-case review:** Resolve transition snapping, footsteps sliding and frozen pose after reset.
- [ ] **Art Day 475 — UI alignment review:** Inspect highest-density screens, long text and small viewport sizes.
- [ ] **Art Day 476 — Post-process artifact sweep:** Fix banding, ghosting, grain shimmer and halos that distract from combat.
- [ ] **Art Day 477 — Weather continuity review:** Check rain, steam, haze and puddle effects across camera cuts and scene loading.
- [ ] **Art Day 478 — Material ownership review:** Remove temporary unlicensed or unverified assets; ensure attribution is recorded.
- [ ] **Art Day 479 — Placeholder inventory:** Identify remaining developer-only meshes or assets; replace priority visible items or document explicitly.
- [ ] **Art Day 480 — Final look review:** Compare actual hero shots to original poster art bible; approve or file specific issues.

### Days 481–490 — Store presentation and honest marketing assets

- [ ] **Art Day 481 — Key art production:** Create original finished character/arena poster from approved game art direction.
- [ ] **Art Day 482 — In-engine poster camera:** Compose actual character and environment frame with controlled grading.
- [ ] **Art Day 483 — Character reveal pack:** Capture approved silhouettes, portraits and outfit detail shots with accurate labels.
- [ ] **Art Day 484 — Weapon reveal pack:** Capture original fictional weapon models and material closeups.
- [ ] **Art Day 485 — Environment showcase pack:** Capture diverse finished arenas and story locations from actual builds.
- [ ] **Art Day 486 — Gameplay clip selection:** Record verified dash, vault, aiming, combat and round footage using supported rendering tier.
- [ ] **Art Day 487 — Trailer art sequence:** Assemble clear actual gameplay and labeled concept art; avoid implying unimplemented content.
- [ ] **Art Day 488 — Store screenshot sizing:** Prepare requested platform crops with visible interface and readable captions.
- [ ] **Art Day 489 — Accessibility/store copy visuals:** Include factual content-tone and supported-feature presentation; no invented rating.
- [ ] **Art Day 490 — Marketing review:** Verify promotional assets correspond to actual game or labeled concept art and record sources.

### Days 491–500 — Release art lock, documentation and portfolio evidence

- [ ] **Art Day 491 — Release candidate asset freeze:** Lock approved original art exports, source hashes and license records.
- [ ] **Art Day 492 — Clean import rehearsal:** Open a fresh checkout and verify every asset, shader and renderer fallback.
- [ ] **Art Day 493 — Reference screenshot refresh:** Capture approved final cameras on real available hardware, recording build/revision.
- [ ] **Art Day 494 — Visual regression final run:** Compare final captures to approved golden references, triage differences.
- [ ] **Art Day 495 — Device performance final report:** Publish measured frame time, budgets, limitations and unavailable device tests.
- [ ] **Art Day 496 — Artist source handoff:** Organize Blender files, source textures, export recipes and import metadata.
- [ ] **Art Day 497 — Portfolio case study:** Show actual greybox-to-polished comparisons, measured tradeoffs and technical decisions.
- [ ] **Art Day 498 — Accessibility acceptance summary:** Record safe-area, motion, color contrast and text verification; list unresolved items.
- [ ] **Art Day 499 — Release readiness review:** Check no misleading promo or unsupported performance claims; approve documented known issues.
- [ ] **Art Day 500 — Day 500 art milestone:** Deliver final gallery, assets/source manifest, screenshots, video evidence, test report and next-release visual backlog.

## Primary technical references

- Godot renderer comparison and supported effects: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
- Godot environment and post-processing: https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html
- Godot fog volume documentation: https://docs.godotengine.org/en/stable/tutorials/3d/volumetric_fog.html
- Godot reflection probes: https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/reflection_probes.html

Project inputs: prior OVERCOAT 500-day engineering roadmap, prior visual polish companion, Day 021 native build, original anonymous character reveal poster and the user's requested serious retro noir direction. This is a new parallel art-production schedule, not a claim that the 500-day work is implemented.
