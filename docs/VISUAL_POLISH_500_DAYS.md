# OVERCOAT — 500-day visual polish companion

**Parallel track:** one focused art, lighting, animation, UI or graphics task every development day. The engineering plan still owns functionality and acceptance. Budget 20–40 minutes on regular days; move larger work into its scheduled phase. Do not mark a task done until its evidence exists.

## Daily rule

1. Capture the baseline at a fixed scene/camera and graphics preset (on Day 001 use the first scene).
2. Make the one listed change, or document a design-only result if its dependency has not landed.
3. Check portrait readability, left/right thumb reach, performance and reduced motion as relevant. Re-run affected game tests.
4. Save an actual before/after capture or quantitative result plus device, renderer, revision and unresolved issues. Never mark unmeasured results as verified.
5. Commit the visual change with the day’s engineering work, or a separate descriptive visual commit. For external art, record permission/license.

Days 001–005 have code, reference scenes and automated checks in the visual update (see `docs/visual/IMPLEMENTATION_001_005.md`); rendered captures and physical-device sign-off remain pending. Days 006–010 now have implementation and automated checks (see docs/visual/IMPLEMENTATION_006_010.md); actual rendered visual sign-off still remains open. Days 011–016 now have corresponding code changes; visual sign-off remains a separate checkbox. Later tasks are planned. No task is a promise of a completed feature. Rendering options depend on Godot renderer support, mobile budgets and actual hardware.

## Daily running log

### Days 001–045 · Native movement / combat presentation

- [ ] **Day 001 — Visual baseline:** Capture a neutral floor-and-light screenshot; choose original noir references.
- [ ] **Day 002 — Visual baseline:** Define portrait composition and safe edges at 540×960.
- [ ] **Day 003 — Visual baseline:** Check capsule-height framing against a doorway-sized reference.
- [ ] **Day 004 — Visual baseline:** Set yaw/pitch scene framing so collision and view are visibly separate.
- [ ] **Day 005 — Visual baseline:** Draw a clear, thin touch trace against dark and bright backgrounds.

- [ ] **Day 006 — Gesture legibility:** Assign distinct focus, cancel and movement colors; test them without relying on hue alone.
- [ ] **Day 007 — Gesture legibility:** Establish the dash direction guide using the actual movement vector.
- [ ] **Day 008 — Gesture legibility:** Tune the low vault silhouette and horizon stability.
- [ ] **Day 009 — Gesture legibility:** Design readable redirect charge pips and empty states.
- [ ] **Day 010 — Gesture legibility:** Mark only kick-enabled surfaces with a consistent brass edge.

- [ ] **Day 011 — Camera and focus:** Tune bounded camera bank, FOV pulse and landing settle; test rapid alternation and low-motion mode.
- [ ] **Day 012 — Camera and focus:** Make the lower cancel zone visible only while aiming; confirm normal grip remains usable.
- [ ] **Day 013 — Camera and focus:** Mirror thumb guide placement, not world direction; keep aim controls consistent.
- [ ] **Day 014 — Camera and focus:** Tune single-camera scope zoom, circular mask and an uncluttered center reticle.
- [ ] **Day 015 — Camera and focus:** Add clear accepted/cooldown/canceled shot-state text without a large flash.

- [ ] **Day 016 — Practice arena:** Add contrasting practice boards, small impact markers, paving seams and rail inlays; check collision is unchanged.
- [ ] **Day 017 — Practice arena:** Compare marker readability against metal, wood and brick; choose compact hit feedback.
- [ ] **Day 018 — Practice arena:** Set viewmodel safe margins so wrists and future weapons do not obscure the reticle.
- [ ] **Day 019 — Practice arena:** Establish first-person hand placement guide at both sides of the portrait screen.
- [ ] **Day 020 — Practice arena:** Capture a repeatable scope, unscoped and missed-shot visual comparison.

- [ ] **Day 021 — Combat readability:** Sketch three original weapon silhouettes with distinct mass, without final modeling.
- [ ] **Day 022 — Combat readability:** Set a reusable HUD baseline for health and equipment without crowding the scope.
- [ ] **Day 023 — Combat readability:** Create muted visual feedback states for different modeled hit regions when damage is implemented.
- [ ] **Day 024 — Combat readability:** Check negative space around opponent silhouettes at mid-range.
- [ ] **Day 025 — Combat readability:** Compare high-contrast text and reticle colors on a dark test floor.

- [ ] **Day 026 — Motion feedback:** Prototype gentle recoil translation separate from gameplay aim when recoil is implemented.
- [ ] **Day 027 — Motion feedback:** Define a return-to-rest animation curve for the viewmodel.
- [ ] **Day 028 — Motion feedback:** Test sprint-vault-to-aim framing with no horizon flip.
- [ ] **Day 029 — Motion feedback:** Check animation interruptibility on cancel, landing and wall kick.
- [ ] **Day 030 — Motion feedback:** Record two comfort presets as authored values, not platform claims.

- [ ] **Day 031 — Duel interface:** Draft an original ready/inspect/fight/end layout with one clear dominant status.
- [ ] **Day 032 — Duel interface:** Choose timer typography with tabular numerals and a short status line.
- [ ] **Day 033 — Duel interface:** Make health and round-state markers distinguishable by shape.
- [ ] **Day 034 — Duel interface:** Test compact victory/defeat/draw cards on a 320 px screen.
- [ ] **Day 035 — Duel interface:** Save a before-and-after duel UI image with no opponent or network claims.

- [ ] **Day 036 — Accessibility and controls:** Check reachability of every primary touch target with left/right grip diagrams.
- [ ] **Day 037 — Accessibility and controls:** Establish a readable minimum type scale and consistent spacing system.
- [ ] **Day 038 — Accessibility and controls:** Design a text explanation for cancellation, cooldown and invalid input.
- [ ] **Day 039 — Accessibility and controls:** Test high-contrast reticle alternatives against all arena material samples.
- [ ] **Day 040 — Accessibility and controls:** Audit animation-removal settings and keyboard debug affordances.

- [ ] **Day 041 — Vertical slice art gate:** Capture fixed camera poses for clear, blocked and miss environments.
- [ ] **Day 042 — Vertical slice art gate:** Unify slate, brass, sepia and ivory palette across HUD and prototype materials.
- [ ] **Day 043 — Vertical slice art gate:** Remove debug noise from a clean capture mode while retaining diagnostics.
- [ ] **Day 044 — Vertical slice art gate:** Compare native and browser framing; label their different geometry.
- [ ] **Day 045 — Vertical slice art gate:** Lock the first visual slice with screenshots, limitations and next art backlog.

### Days 046–110 · Procedural environments / arena visuals

- [ ] **Day 046 — Industrial kit:** Set modular wall, floor and doorway proportions with an original blockout.
- [ ] **Day 047 — Industrial kit:** Author a repeatable brick panel mesh with clean pivots.
- [ ] **Day 048 — Industrial kit:** Build a door/window trim variant sharing the panel grid.
- [ ] **Day 049 — Industrial kit:** Inspect seams and silhouette at multiple view distances.
- [ ] **Day 050 — Industrial kit:** Publish a small kit reference sheet and geometry counts.

- [ ] **Day 051 — Procedural assembly:** Define deterministic seed and placement rules for facade modules.
- [ ] **Day 052 — Procedural assembly:** Generate a repeatable row of ground-level facades.
- [ ] **Day 053 — Procedural assembly:** Introduce controlled variation in windows and cornices.
- [ ] **Day 054 — Procedural assembly:** Validate placement against arena boundary and navigation paths.
- [ ] **Day 055 — Procedural assembly:** Capture two seeds and compare instance counts.

- [ ] **Day 056 — Instancing:** Profile repeated mesh draws in a baseline test scene.
- [ ] **Day 057 — Instancing:** Replace identical static props with MultiMesh batches.
- [ ] **Day 058 — Instancing:** Group instances by shared material and spatial chunk.
- [ ] **Day 059 — Instancing:** Check bounds and visibility culling at camera edges.
- [ ] **Day 060 — Instancing:** Record draw-call difference; revert if readability regresses.

- [ ] **Day 061 — Surface materials:** Author brick albedo and roughness references without baked lighting.
- [ ] **Day 062 — Surface materials:** Create matching normal maps and validate tangent direction.
- [ ] **Day 063 — Surface materials:** Add a controlled dampness variant using roughness, not invented glow.
- [ ] **Day 064 — Surface materials:** Compare PBR response under neutral and warm key lights.
- [ ] **Day 065 — Surface materials:** Approve material swatches and texture memory budgets.

- [ ] **Day 066 — Metal and wood:** Create worn steel and cast-iron material samples.
- [ ] **Day 067 — Metal and wood:** Author restrained edge wear and oxidized metal accents.
- [ ] **Day 068 — Metal and wood:** Build timber plank material with consistent grain scale.
- [ ] **Day 069 — Metal and wood:** Compare metalness, roughness and diffuse values under mixed lights.
- [ ] **Day 070 — Metal and wood:** Save reusable material presets and license/source notes.

- [ ] **Day 071 — Ground and drainage:** Create pavement modules with seam alignment and believable scale.
- [ ] **Day 072 — Ground and drainage:** Add drain grates and flush tram-track geometry.
- [ ] **Day 073 — Ground and drainage:** Paint wetness masks near edges and drainage paths.
- [ ] **Day 074 — Ground and drainage:** Test slipperiness visually without changing collision or movement.
- [ ] **Day 075 — Ground and drainage:** Compare a dry and wet material pass using the same camera.

- [ ] **Day 076 — Reflections:** Establish a non-reflective baseline exposure and GPU cost.
- [ ] **Day 077 — Reflections:** Prototype a reflection-probe wet-ground material.
- [ ] **Day 078 — Reflections:** Create one selectively enabled planar reflection surface.
- [ ] **Day 079 — Reflections:** Compare render resolution and update rates on a supported renderer.
- [ ] **Day 080 — Reflections:** Document fallback material on Compatibility and low device tiers.

- [ ] **Day 081 — Lighting:** Design warm key, cool ambient and readable silhouettes.
- [ ] **Day 082 — Lighting:** Place practical lamps as low-cost emissive geometry.
- [ ] **Day 083 — Lighting:** Tune lamp attenuation and light budgets by route.
- [ ] **Day 084 — Lighting:** Test hard shadows against target and cover readability.
- [ ] **Day 085 — Lighting:** Record approved light colors, intensities and actual performance.

- [ ] **Day 086 — Atmosphere:** Establish depth through distance fog and contrast separation.
- [ ] **Day 087 — Atmosphere:** Prototype inexpensive light-shaft geometry or shader approximation.
- [ ] **Day 088 — Atmosphere:** Tune upper/lower fog density without hiding the reticle.
- [ ] **Day 089 — Atmosphere:** Compare supported volumetric settings against baseline approximation.
- [ ] **Day 090 — Atmosphere:** Choose tier-specific presets with clear visual and GPU trade-offs.

- [ ] **Day 091 — Bloom and grading:** Select restrained emissive intensities from calibrated swatches.
- [ ] **Day 092 — Bloom and grading:** Tune bloom threshold on a supported renderer and add a fallback.
- [ ] **Day 093 — Bloom and grading:** Create an original noir grading reference with neutral skin and materials.
- [ ] **Day 094 — Bloom and grading:** Compare near-black detail, clipped highlights and interface colors.
- [ ] **Day 095 — Bloom and grading:** Save low/medium/high look presets with evidence.

- [ ] **Day 096 — Arena builder visuals:** Design readable modular asset thumbnails and category symbols.
- [ ] **Day 097 — Arena builder visuals:** Create placement previews with valid and invalid states.
- [ ] **Day 098 — Arena builder visuals:** Tune grid opacity and placement outlines at portrait scale.
- [ ] **Day 099 — Arena builder visuals:** Check selected-object contrast in fog and shadow.
- [ ] **Day 100 — Arena builder visuals:** Document visual snapping conventions and thumbnail budgets.

- [ ] **Day 101 — Map identity:** Block out two distinct original industrial arena themes.
- [ ] **Day 102 — Map identity:** Assign readable landmarks to each route and spawn.
- [ ] **Day 103 — Map identity:** Differentiate kick walls, cover and paths by geometry plus color.
- [ ] **Day 104 — Map identity:** Inspect visibility and gameplay-safe silhouettes from both spawns.
- [ ] **Day 105 — Map identity:** Capture map overview and first-person comparison for both themes.

- [ ] **Day 106 — World art gate:** Review all materials at close, medium and distant range.
- [ ] **Day 107 — World art gate:** Measure model, instance, material and texture counts.
- [ ] **Day 108 — World art gate:** Remove accidental seams, z-fighting and distracting emissions.
- [ ] **Day 109 — World art gate:** Check baseline graphics against the higher-quality preset.
- [ ] **Day 110 — World art gate:** Record world-art reference captures, budgets and remaining issues.

### Days 111–155 · Character art / animation

- [ ] **Day 111 — Original character design:** Draft three long-coat silhouette concepts and choose an original shape language.
- [ ] **Day 112 — Original character design:** Define proportions from front, side and rear reference views.
- [ ] **Day 113 — Original character design:** Set a restrained accessory and headgear palette.
- [ ] **Day 114 — Original character design:** Check silhouettes at gameplay distance without relying on clothing color.
- [ ] **Day 115 — Original character design:** Archive turnaround sheets and original design provenance.

- [ ] **Day 116 — Body modeling:** Block out torso, legs and arms with human-readable proportions.
- [ ] **Day 117 — Body modeling:** Refine the coat body and layered collar forms.
- [ ] **Day 118 — Body modeling:** Simplify folds and geometry for phone-scale silhouette.
- [ ] **Day 119 — Body modeling:** Inspect neutral pose clipping and texture density.
- [ ] **Day 120 — Body modeling:** Record mesh budgets and the approved neutral model.

- [ ] **Day 121 — Heads and headgear:** Block out original head and hair shapes.
- [ ] **Day 122 — Heads and headgear:** Model two distinct fictional headgear silhouettes.
- [ ] **Day 123 — Heads and headgear:** Align anchors and fit against head variations.
- [ ] **Day 124 — Heads and headgear:** Test readability from front, side and distant lighting.
- [ ] **Day 125 — Heads and headgear:** Capture helmet and hat variants without altering competitive hitboxes.

- [ ] **Day 126 — Clothing:** Create coat, shirt and glove material assignments.
- [ ] **Day 127 — Clothing:** Author seams, buttons and cuff detail with controlled geometry.
- [ ] **Day 128 — Clothing:** Make a second coat variant using shared UV layout.
- [ ] **Day 129 — Clothing:** Inspect overlap and clipping through representative poses.
- [ ] **Day 130 — Clothing:** Log texel density, materials and variant screenshots.

- [ ] **Day 131 — Rigging:** Create a consistent skeleton naming and orientation scheme.
- [ ] **Day 132 — Rigging:** Weight the shoulders, elbows and wrists in a neutral pose.
- [ ] **Day 133 — Rigging:** Tune coat weights and secondary attachment points.
- [ ] **Day 134 — Rigging:** Run extreme motion poses to find skinning problems.
- [ ] **Day 135 — Rigging:** Save rig reference poses and weight validation.

- [ ] **Day 136 — First-person arms:** Build original gloves and sleeves for first-person framing.
- [ ] **Day 137 — First-person arms:** Set left/right viewmodel anchors and scoped clearance.
- [ ] **Day 138 — First-person arms:** Align hand grip poses to abstract prototype weapon geometry.
- [ ] **Day 139 — First-person arms:** Test clipped wrists and camera intersections across pitch limits.
- [ ] **Day 140 — First-person arms:** Capture both hand orientations and report viewmodel limits.

- [ ] **Day 141 — Animation:** Prototype restrained idle and ready movement loops.
- [ ] **Day 142 — Animation:** Author a low-vault pose sequence with clear anticipation.
- [ ] **Day 143 — Animation:** Tune landing and redirect transitions against movement timing.
- [ ] **Day 144 — Animation:** Check interruptions and frame-to-frame silhouette stability.
- [ ] **Day 145 — Animation:** Save reusable animation test clips and transition timings.

- [ ] **Day 146 — Equipment animation:** Create reload and ready pose concepts for fictional equipment.
- [ ] **Day 147 — Equipment animation:** Author viewmodel transition timing from aim to rest.
- [ ] **Day 148 — Equipment animation:** Keep loading/ready animation clear without blocking center view.
- [ ] **Day 149 — Equipment animation:** Check holster/scope transitions at both thumb orientations.
- [ ] **Day 150 — Equipment animation:** Capture equipment previews and document unfinished behaviors.

- [ ] **Day 151 — Character art gate:** Compare character readability in neutral, amber and cool lighting.
- [ ] **Day 152 — Character art gate:** Review animation clipping while moving through a doorway.
- [ ] **Day 153 — Character art gate:** Measure LOD and texture footprints.
- [ ] **Day 154 — Character art gate:** Check cosmetic variants for consistent competitive silhouettes.
- [ ] **Day 155 — Character art gate:** Publish internal character style sheet and art acceptance checklist.

### Days 156–185 · Mobile rendering / device budgets

- [ ] **Day 156 — Render budgets:** Capture baseline draw calls, frame times and memory on available devices.
- [ ] **Day 157 — Render budgets:** Define low, medium and high graphics toggles against actual renderer support.
- [ ] **Day 158 — Render budgets:** Reduce unnecessary overdraw in the scope and effects.
- [ ] **Day 159 — Render budgets:** Measure sustained rendering rather than a single peak FPS.
- [ ] **Day 160 — Render budgets:** Record device model, resolution and test duration for every result.

- [ ] **Day 161 — Texture budgets:** Inventory texture dimensions and formats used by the prototype.
- [ ] **Day 162 — Texture budgets:** Tune compression and mipmaps for distant surfaces.
- [ ] **Day 163 — Texture budgets:** Reduce oversized textures whose detail is not visible on phone.
- [ ] **Day 164 — Texture budgets:** Inspect compression artifacts on lettering and fine trim.
- [ ] **Day 165 — Texture budgets:** Record before/after memory use and screenshots.

- [ ] **Day 166 — Geometry budgets:** Identify distant props with excessive triangles or material slots.
- [ ] **Day 167 — Geometry budgets:** Author simplified LOD silhouettes for repeated props.
- [ ] **Day 168 — Geometry budgets:** Test transitions and culling from movement routes.
- [ ] **Day 169 — Geometry budgets:** Verify occluders and collision stay independent of visual LOD.
- [ ] **Day 170 — Geometry budgets:** Record LOD thresholds and measured draw statistics.

- [ ] **Day 171 — Lighting budgets:** Measure active lights and shadow passes in the test arena.
- [ ] **Day 172 — Lighting budgets:** Limit simultaneous practical lights by graphics tier.
- [ ] **Day 173 — Lighting budgets:** Tune shadows and use lower-cost fallback for baseline devices.
- [ ] **Day 174 — Lighting budgets:** Check target visibility in both presets.
- [ ] **Day 175 — Lighting budgets:** Capture preset comparison and frame-time evidence.

- [ ] **Day 176 — Touchscreen presentation:** Check aspect-ratio crop on representative tall and short phone layouts.
- [ ] **Day 177 — Touchscreen presentation:** Respect notch and safe-area bounds for HUD and settings.
- [ ] **Day 178 — Touchscreen presentation:** Tune visual scaling for screen resolution changes.
- [ ] **Day 179 — Touchscreen presentation:** Test text, reticle and cancel strip in both handedness modes.
- [ ] **Day 180 — Touchscreen presentation:** Record screenshots from emulator and physical devices if available.

- [ ] **Day 181 — Android art gate:** Check exported build for missing textures, shaders and UI fonts.
- [ ] **Day 182 — Android art gate:** Inspect pause/resume, focus loss and orientation recovery.
- [ ] **Day 183 — Android art gate:** Validate sustained temperature-related visual-tier behavior where hardware permits.
- [ ] **Day 184 — Android art gate:** Check APK content and asset size changes from art pipeline.
- [ ] **Day 185 — Android art gate:** Document verified devices and unresolved platform limitations.

### Days 186–235 · Player platform / interface design

- [ ] **Day 186 — Profile interface:** Create a compact profile header with an original avatar placeholder.
- [ ] **Day 187 — Profile interface:** Design stats cards with consistent units and typography.
- [ ] **Day 188 — Profile interface:** Add loading, empty and failed state compositions.
- [ ] **Day 189 — Profile interface:** Check long display names and narrow layouts.
- [ ] **Day 190 — Profile interface:** Capture profile UI and accessibility checks.

- [ ] **Day 191 — Player discovery:** Design vertical rival-card layout with a distinctive OVERCOAT identity.
- [ ] **Day 192 — Player discovery:** Set preview crop and identity hierarchy for each card.
- [ ] **Day 193 — Player discovery:** Implement a subtle snap/transition state with reduced-motion fallback.
- [ ] **Day 194 — Player discovery:** Test cards for partial data, slow media and missing previews.
- [ ] **Day 195 — Player discovery:** Compare thumb reach and scroll stability at 320 and 390 px.

- [ ] **Day 196 — Loadout catalog:** Create a reusable item-card thumbnail composition.
- [ ] **Day 197 — Loadout catalog:** Distinguish equipment categories using meaningful icons and labels.
- [ ] **Day 198 — Loadout catalog:** Design equipped, locked and unavailable visual states.
- [ ] **Day 199 — Loadout catalog:** Check long item names and image fallback without shifting layout.
- [ ] **Day 200 — Loadout catalog:** Save representative cards and interaction screenshots.

- [ ] **Day 201 — Arena catalog:** Create map preview framing that preserves orientation landmarks.
- [ ] **Day 202 — Arena catalog:** Design metadata for author, version and validation state.
- [ ] **Day 203 — Arena catalog:** Make rejected/unsupported maps visibly distinct with human-readable reasons.
- [ ] **Day 204 — Arena catalog:** Test placeholders and corrupt or unavailable preview assets.
- [ ] **Day 205 — Arena catalog:** Record approved thumbnail size and capture process.

- [ ] **Day 206 — Match queue:** Design a compact queue indicator and clear cancel affordance.
- [ ] **Day 207 — Match queue:** Add visual feedback for finding, waiting and connecting states.
- [ ] **Day 208 — Match queue:** Make connection failure and retry actions distinct.
- [ ] **Day 209 — Match queue:** Check progress displays without misleading time estimates.
- [ ] **Day 210 — Match queue:** Review screen transitions and reduced-motion behavior.

- [ ] **Day 211 — Account and privacy:** Design sign-in screen with readable focus and validation states.
- [ ] **Day 212 — Account and privacy:** Separate privacy-relevant controls from cosmetic preferences.
- [ ] **Day 213 — Account and privacy:** Make session expiry and retry feedback unambiguous.
- [ ] **Day 214 — Account and privacy:** Check keyboard and screen-reader-friendly web form labels.
- [ ] **Day 215 — Account and privacy:** Capture non-production fictional account states.

- [ ] **Day 216 — Ranking:** Create a leaderboard grid with readable numbers and player names.
- [ ] **Day 217 — Ranking:** Design rank tiers that remain clear without color.
- [ ] **Day 218 — Ranking:** Show provisional and unavailable ranking states honestly.
- [ ] **Day 219 — Ranking:** Check ties, paging and long labels at portrait width.
- [ ] **Day 220 — Ranking:** Capture fixture-only leaderboard views with no live-scale claim.

- [ ] **Day 221 — Social and rematch:** Design challenge, decline and rematch cards with distinct actions.
- [ ] **Day 222 — Social and rematch:** Keep confirmation and cancellation flows one-handed.
- [ ] **Day 223 — Social and rematch:** Make blocked or unavailable user states respectful and clear.
- [ ] **Day 224 — Social and rematch:** Test expired challenges and empty histories.
- [ ] **Day 225 — Social and rematch:** Capture interaction state matrix and visual errors.

- [ ] **Day 226 — Backend status UI:** Create compact service status components for local development.
- [ ] **Day 227 — Backend status UI:** Design safe failure and maintenance screens without exposing internals.
- [ ] **Day 228 — Backend status UI:** Make offline practice visibly available when online mode is unavailable.
- [ ] **Day 229 — Backend status UI:** Check spinners, retry timers and no layout jumps.
- [ ] **Day 230 — Backend status UI:** Record fixture-based status snapshots for the next integration.

- [ ] **Day 231 — Platform visual gate:** Audit repeated component spacing and focus outlines.
- [ ] **Day 232 — Platform visual gate:** Check color contrast and readable labels across catalog and profile.
- [ ] **Day 233 — Platform visual gate:** Test image dimension consistency and graceful placeholders.
- [ ] **Day 234 — Platform visual gate:** Review actual API-driven states where implemented, fixtures otherwise.
- [ ] **Day 235 — Platform visual gate:** Freeze the interface design tokens and backlog unresolved gaps.

### Days 236–290 · Multiplayer visual feedback

- [ ] **Day 236 — Connection feedback:** Create a restrained connection-quality indicator.
- [ ] **Day 237 — Connection feedback:** Map measured latency and packet-loss states to readable text.
- [ ] **Day 238 — Connection feedback:** Show reconnecting without implying gameplay has stopped unless it has.
- [ ] **Day 239 — Connection feedback:** Check warnings do not obscure the center reticle.
- [ ] **Day 240 — Connection feedback:** Capture simulated latency states and record their data source.

- [ ] **Day 241 — Spawn and inspection:** Design a clear neutral-arena versus custom-arena intro.
- [ ] **Day 242 — Spawn and inspection:** Show the inspection timer and allowed movement prompt.
- [ ] **Day 243 — Spawn and inspection:** Distinguish designated spawn areas with unobtrusive geometry.
- [ ] **Day 244 — Spawn and inspection:** Check both players' views of landmarks and countdown.
- [ ] **Day 245 — Spawn and inspection:** Capture inspection start/end state at both spawns.

- [ ] **Day 246 — Remote player rendering:** Design a non-intrusive opponent outline for test visibility only.
- [ ] **Day 247 — Remote player rendering:** Compare interpolated remote movement with authoritative samples.
- [ ] **Day 248 — Remote player rendering:** Tune interpolation smoothing without hiding genuine corrections.
- [ ] **Day 249 — Remote player rendering:** Check pop-in, visibility and silhouette across occluders.
- [ ] **Day 250 — Remote player rendering:** Record replay capture of known test motion.

- [ ] **Day 251 — Correction effects:** Define a subtle visual diagnostic for position corrections.
- [ ] **Day 252 — Correction effects:** Add optional debug overlay of predicted and authoritative paths.
- [ ] **Day 253 — Correction effects:** Tune correction visualization without changing simulation.
- [ ] **Day 254 — Correction effects:** Verify diagnostic labels match recorded correction values.
- [ ] **Day 255 — Correction effects:** Save before/after test replay with numeric evidence.

- [ ] **Day 256 — Aim and shot replication:** Design visible local versus remote shot-state diagnostics.
- [ ] **Day 257 — Aim and shot replication:** Color-code shot confirmation and rejection without flash spam.
- [ ] **Day 258 — Aim and shot replication:** Tune replicated impact marker lifetime and size.
- [ ] **Day 259 — Aim and shot replication:** Check duplicate event display and occluded world impacts.
- [ ] **Day 260 — Aim and shot replication:** Capture a deterministic replay of accepted and rejected shots.

- [ ] **Day 261 — Round HUD:** Add score and round number hierarchy using tabular numbers.
- [ ] **Day 262 — Round HUD:** Design first/second round transitions without excessive animation.
- [ ] **Day 263 — Round HUD:** Distinguish draw, win and loss with explicit text.
- [ ] **Day 264 — Round HUD:** Test disconnect and timeout states against actual match state.
- [ ] **Day 265 — Round HUD:** Capture both rounds with consistent portrait framing.

- [ ] **Day 266 — Spectator and replay:** Draft a replay timeline with clear play/pause and scrub controls.
- [ ] **Day 267 — Spectator and replay:** Add camera identity and timestamp labels for recorded sessions.
- [ ] **Day 268 — Spectator and replay:** Keep observed target and local camera states distinguishable.
- [ ] **Day 269 — Spectator and replay:** Check jump-to-timestamp behavior and empty replay handling.
- [ ] **Day 270 — Spectator and replay:** Save a fixture replay presentation with recorded evidence.

- [ ] **Day 271 — Match summary:** Design a succinct post-match screen for verified outcome data.
- [ ] **Day 272 — Match summary:** Display shot/accuracy metrics only when the denominator is defined.
- [ ] **Day 273 — Match summary:** Add rematch and exit paths with no hidden actions.
- [ ] **Day 274 — Match summary:** Test incomplete summary, draw and disputed results.
- [ ] **Day 275 — Match summary:** Review readable results with synthetic sessions identified.

- [ ] **Day 276 — Arena inspection visuals:** Create orientation mini-map symbols if the map system supports them.
- [ ] **Day 277 — Arena inspection visuals:** Highlight inspection-only cues without revealing hidden enemies.
- [ ] **Day 278 — Arena inspection visuals:** Check custom arena previews for landmark consistency.
- [ ] **Day 279 — Arena inspection visuals:** Test dynamic map-loading placeholders and retry.
- [ ] **Day 280 — Arena inspection visuals:** Record the map versions used in inspection captures.

- [ ] **Day 281 — Network stress readability:** Run planned simulated loss and inspect visual degradations.
- [ ] **Day 282 — Network stress readability:** Tune correction and stale-state warnings under jitter.
- [ ] **Day 283 — Network stress readability:** Check animation and marker deduplication on repeated events.
- [ ] **Day 284 — Network stress readability:** Verify low bandwidth does not trigger misleading UI success.
- [ ] **Day 285 — Network stress readability:** Save failure-mode clips, test conditions and mitigation notes.

- [ ] **Day 286 — Multiplayer visual gate:** Audit all screen states from discovery through both rounds.
- [ ] **Day 287 — Multiplayer visual gate:** Compare client visual state with authoritative replay logs.
- [ ] **Day 288 — Multiplayer visual gate:** Check remote player rendering at low/medium graphics.
- [ ] **Day 289 — Multiplayer visual gate:** Review accessibility of connection and result messages.
- [ ] **Day 290 — Multiplayer visual gate:** Approve only verified gameplay footage for future public previews.

### Days 291–330 · Build, monitoring and visual regression

- [ ] **Day 291 — Debug dashboard:** Define consistent palette and chart units for developer telemetry.
- [ ] **Day 292 — Debug dashboard:** Create a compact performance panel with actual local metrics.
- [ ] **Day 293 — Debug dashboard:** Distinguish absent measurements from zeros.
- [ ] **Day 294 — Debug dashboard:** Check chart legibility at narrow and desktop widths.
- [ ] **Day 295 — Debug dashboard:** Capture a sample dashboard with fixture labeling.

- [ ] **Day 296 — Build artefacts:** Create naming and thumbnail rules for generated visual captures.
- [ ] **Day 297 — Build artefacts:** Automate a fixed set of scene screenshots when render tooling exists.
- [ ] **Day 298 — Build artefacts:** Separate debug and clean marketing capture modes.
- [ ] **Day 299 — Build artefacts:** Review failed capture outputs and unavailable GPU paths.
- [ ] **Day 300 — Build artefacts:** Store versioned artifact metadata with each accepted image.

- [ ] **Day 301 — CI visual checks:** Choose stable visual regression scenes and camera pose IDs.
- [ ] **Day 302 — CI visual checks:** Define image comparison tolerances where rendering is deterministic.
- [ ] **Day 303 — CI visual checks:** Add failure snapshots to test reporting.
- [ ] **Day 304 — CI visual checks:** Review font and renderer differences across runners.
- [ ] **Day 305 — CI visual checks:** Record which checks run versus which remain manual.

- [ ] **Day 306 — Deployment presentation:** Design non-production deployment status and version labels.
- [ ] **Day 307 — Deployment presentation:** Match build revision to visible prototype version.
- [ ] **Day 308 — Deployment presentation:** Make maintenance and unavailable states clear.
- [ ] **Day 309 — Deployment presentation:** Verify web asset cache behavior after stylesheet changes.
- [ ] **Day 310 — Deployment presentation:** Capture staging states without claiming public uptime.

- [ ] **Day 311 — Monitoring UI:** Create restrained latency, frame-time and error trend charts.
- [ ] **Day 312 — Monitoring UI:** Add threshold ranges from measured budgets, not arbitrary ratings.
- [ ] **Day 313 — Monitoring UI:** Check units and missing data labels across charts.
- [ ] **Day 314 — Monitoring UI:** Review colorblind-safe chart series and tooltip clarity.
- [ ] **Day 315 — Monitoring UI:** Save a dashboard reference with test conditions.

- [ ] **Day 316 — Infrastructure diagrams:** Draw a simple system map with component boundaries.
- [ ] **Day 317 — Infrastructure diagrams:** Label actual versus planned services distinctly.
- [ ] **Day 318 — Infrastructure diagrams:** Create a readable request-flow diagram for engineering documentation.
- [ ] **Day 319 — Infrastructure diagrams:** Check diagram export at phone and desktop scales.
- [ ] **Day 320 — Infrastructure diagrams:** Publish only architecture that matches the current implementation status.

- [ ] **Day 321 — Incident UX:** Design reconnect and maintenance messages for game-facing failures.
- [ ] **Day 322 — Incident UX:** Show retry controls only when the operation can retry.
- [ ] **Day 323 — Incident UX:** Test offline, timeout and unavailable asset placeholders.
- [ ] **Day 324 — Incident UX:** Check user-facing errors omit secrets and raw stack traces.
- [ ] **Day 325 — Incident UX:** Archive screenshots of tested incident states.

- [ ] **Day 326 — Ops art gate:** Audit version labels across website, client and artifacts.
- [ ] **Day 327 — Ops art gate:** Review screenshot automation and storage footprint.
- [ ] **Day 328 — Ops art gate:** Check visual regression report readability and false positives.
- [ ] **Day 329 — Ops art gate:** Verify low-motion behavior in utility views.
- [ ] **Day 330 — Ops art gate:** Record reproducible capture commands and known renderer limits.

### Days 331–395 · AI visualization / evaluation

- [ ] **Day 331 — Bot visual identity:** Design test-only bot labels distinguishable from real accounts.
- [ ] **Day 332 — Bot visual identity:** Create idle and movement silhouette poses for training NPCs.
- [ ] **Day 333 — Bot visual identity:** Check bot label visibility without wallhack-style indicators.
- [ ] **Day 334 — Bot visual identity:** Test placeholders for unavailable policies.
- [ ] **Day 335 — Bot visual identity:** Record synthetic fixtures and test-mode labeling.

- [ ] **Day 336 — Navigation debug:** Assign route, waypoint and obstacle diagnostic colors.
- [ ] **Day 337 — Navigation debug:** Display waypoint arrows only in developer mode.
- [ ] **Day 338 — Navigation debug:** Tune debug line density and clipping at screen edges.
- [ ] **Day 339 — Navigation debug:** Validate visual route against actual navigation data.
- [ ] **Day 340 — Navigation debug:** Capture route comparison and failure case.

- [ ] **Day 341 — Behavior state feedback:** Create readable idle/search/engage/retreat test labels.
- [ ] **Day 342 — Behavior state feedback:** Display current state with timestamps from the bot runtime.
- [ ] **Day 343 — Behavior state feedback:** Visualize transitions without pretending model confidence exists.
- [ ] **Day 344 — Behavior state feedback:** Test unknown/fallback states and stale labels.
- [ ] **Day 345 — Behavior state feedback:** Archive a scripted replay with matching state log.

- [ ] **Day 346 — Policy experiment UI:** Define compact model version and seed labels.
- [ ] **Day 347 — Policy experiment UI:** Create a chart of evaluated metrics with units.
- [ ] **Day 348 — Policy experiment UI:** Distinguish training and held-out evaluation visually.
- [ ] **Day 349 — Policy experiment UI:** Check missing-run, failed-run and low-sample warnings.
- [ ] **Day 350 — Policy experiment UI:** Produce a reproducible fixture dashboard.

- [ ] **Day 351 — Vision evaluation:** Set fixed scene views for visual perception tests.
- [ ] **Day 352 — Vision evaluation:** Vary lighting and occlusion with controlled presets.
- [ ] **Day 353 — Vision evaluation:** Add target bounding diagnostics only in developer mode.
- [ ] **Day 354 — Vision evaluation:** Compare false positives and misses using held-out fixtures.
- [ ] **Day 355 — Vision evaluation:** Record examples of successes and failures.

- [ ] **Day 356 — Training environments:** Design neutral arena variants with distinct landmarks.
- [ ] **Day 357 — Training environments:** Create controlled texture and lighting variation settings.
- [ ] **Day 358 — Training environments:** Check randomized visuals preserve collision and labels.
- [ ] **Day 359 — Training environments:** Verify deterministic seed reproduction for scene variants.
- [ ] **Day 360 — Training environments:** Capture a multi-seed contact sheet.

- [ ] **Day 361 — Adaptive opponent tuning:** Create readable skill-level and policy labels for practice.
- [ ] **Day 362 — Adaptive opponent tuning:** Show scripted fallback mode when a model is unavailable.
- [ ] **Day 363 — Adaptive opponent tuning:** Test feedback for invalid or unsupported difficulty settings.
- [ ] **Day 364 — Adaptive opponent tuning:** Check AI presentation does not suggest unsupported online behavior.
- [ ] **Day 365 — Adaptive opponent tuning:** Capture both policy and scripted modes.

- [ ] **Day 366 — Narrative assistant interface:** Design a compact dialogue selection presentation.
- [ ] **Day 367 — Narrative assistant interface:** Make selected, pending and unavailable choices distinct.
- [ ] **Day 368 — Narrative assistant interface:** Check long or generated lines wrap with no hidden content.
- [ ] **Day 369 — Narrative assistant interface:** Add readable fallback text when a story model is unavailable.
- [ ] **Day 370 — Narrative assistant interface:** Record fixture and evaluated dialogue state examples.

- [ ] **Day 371 — Model performance display:** Visualize inference timing with measured percentiles.
- [ ] **Day 372 — Model performance display:** Design CPU/GPU/unsupported runtime status labels.
- [ ] **Day 373 — Model performance display:** Check no misleading live metrics when model is stopped.
- [ ] **Day 374 — Model performance display:** Compare interface overhead against model inference budget.
- [ ] **Day 375 — Model performance display:** Save trace-backed timing panel evidence.

- [ ] **Day 376 — AI accessibility:** Test practice UI without color-coding alone.
- [ ] **Day 377 — AI accessibility:** Review text hints and assist settings for clarity.
- [ ] **Day 378 — AI accessibility:** Add reduced-animation variants for bot diagnostics.
- [ ] **Day 379 — AI accessibility:** Check pointer reachability of retry and exit actions.
- [ ] **Day 380 — AI accessibility:** Record accessibility findings and unresolved items.

- [ ] **Day 381 — Evaluation reports:** Create consistent comparison tables for model variants.
- [ ] **Day 382 — Evaluation reports:** Include denominators and uncertainty where available.
- [ ] **Day 383 — Evaluation reports:** Design failure-case gallery using original project captures.
- [ ] **Day 384 — Evaluation reports:** Check report typography at mobile-width and export size.
- [ ] **Day 385 — Evaluation reports:** Publish an internally reproducible evaluation summary.

- [ ] **Day 386 — AI scene polish:** Tune action silhouettes in controlled bot-versus-bot tests.
- [ ] **Day 387 — AI scene polish:** Check readability of rapid movement against fog and cover.
- [ ] **Day 388 — AI scene polish:** Adjust environment visuals without changing labels or evaluation protocol.
- [ ] **Day 389 — AI scene polish:** Check that changes do not invalidate baseline test fixtures.
- [ ] **Day 390 — AI scene polish:** Record new scene version and rerun affected visual checks.

- [ ] **Day 391 — AI art gate:** Audit debug versus player-facing indicators.
- [ ] **Day 392 — AI art gate:** Verify policy labels and visual metrics against actual logs.
- [ ] **Day 393 — AI art gate:** Check model fallback states and capture accuracy.
- [ ] **Day 394 — AI art gate:** Review original character art consistency across AI scenes.
- [ ] **Day 395 — AI art gate:** Freeze evaluation captures and limitations for the portfolio.

### Days 396–440 · Story mode / original side mode

- [ ] **Day 396 — Noir art bible:** Create original locations and visual motifs for the fictional city.
- [ ] **Day 397 — Noir art bible:** Set chapter palettes and establish contrast progression.
- [ ] **Day 398 — Noir art bible:** Draft title-card typography with original naming.
- [ ] **Day 399 — Noir art bible:** Check reference boards for distinctiveness and rights.
- [ ] **Day 400 — Noir art bible:** Save the narrative style guide.

- [ ] **Day 401 — Story environments:** Block out an original street-to-interior story route.
- [ ] **Day 402 — Story environments:** Add architecture landmarks tied to narrative beats.
- [ ] **Day 403 — Story environments:** Tune practical lighting for readable entrances and exits.
- [ ] **Day 404 — Story environments:** Inspect route flow without combat or quest spoilers.
- [ ] **Day 405 — Story environments:** Capture key establishing views.

- [ ] **Day 406 — Cinematic framing:** Define portrait shot language for dialogue and arrival scenes.
- [ ] **Day 407 — Cinematic framing:** Set framing for one original character conversation.
- [ ] **Day 408 — Cinematic framing:** Tune camera easing and cuts with motion comfort settings.
- [ ] **Day 409 — Cinematic framing:** Check subtitles remain visible across scene transitions.
- [ ] **Day 410 — Cinematic framing:** Capture the scene sequence with timecodes.

- [ ] **Day 411 — Narrative props:** Design original documents, signs and evidence props.
- [ ] **Day 412 — Narrative props:** Set readable prop typography at interaction distance.
- [ ] **Day 413 — Narrative props:** Create worn material variants without using real protected assets.
- [ ] **Day 414 — Narrative props:** Check important symbols remain legible under noir lighting.
- [ ] **Day 415 — Narrative props:** Archive prop sheet and source notes.

- [ ] **Day 416 — Dialogue presentation:** Design speaker labels and subtitle safe areas.
- [ ] **Day 417 — Dialogue presentation:** Add accessible line spacing and background contrast.
- [ ] **Day 418 — Dialogue presentation:** Check long dialogue and multiple choice states.
- [ ] **Day 419 — Dialogue presentation:** Test localization expansion using synthetic longer strings.
- [ ] **Day 420 — Dialogue presentation:** Capture representative dialogue states.

- [ ] **Day 421 — Chapter transitions:** Design original chapter title-card system.
- [ ] **Day 422 — Chapter transitions:** Create low-motion fades and a skip affordance where implemented.
- [ ] **Day 423 — Chapter transitions:** Tune visual continuity between locations.
- [ ] **Day 424 — Chapter transitions:** Check save/resume and interrupted transition presentation.
- [ ] **Day 425 — Chapter transitions:** Record sequence timings and remaining issues.

- [ ] **Day 426 — Surreal side mode:** Define an original absurd visual language separate from noir campaign.
- [ ] **Day 427 — Surreal side mode:** Create two original fictional comic prop or character concepts.
- [ ] **Day 428 — Surreal side mode:** Tune palette to signal the mode without borrowing meme assets.
- [ ] **Day 429 — Surreal side mode:** Check readability and asset provenance.
- [ ] **Day 430 — Surreal side mode:** Capture a content-safe side-mode style board.

- [ ] **Day 431 — Story atmosphere:** Tune atmosphere during tense and quiet narrative moments.
- [ ] **Day 432 — Story atmosphere:** Match character readability to practical light placements.
- [ ] **Day 433 — Story atmosphere:** Compare fog and color grade changes across chapters.
- [ ] **Day 434 — Story atmosphere:** Check comfort and readability during story-camera motion.
- [ ] **Day 435 — Story atmosphere:** Record scene-specific presets and evidence.

- [ ] **Day 436 — Campaign art gate:** Review the original narrative locations for coherent visual identity.
- [ ] **Day 437 — Campaign art gate:** Check character/prop consistency from scene to scene.
- [ ] **Day 438 — Campaign art gate:** Audit subtitles and interaction prompts across the campaign.
- [ ] **Day 439 — Campaign art gate:** Verify chapter art screenshots represent real implemented content.
- [ ] **Day 440 — Campaign art gate:** Archive a release-candidate campaign visual checklist.

### Days 441–500 · Integration / visual polish / release

- [ ] **Day 441 — Integration pass:** Review the live prototype and native client for inconsistent visual tokens.
- [ ] **Day 442 — Integration pass:** Fix obvious palette, spacing and reticle mismatches.
- [ ] **Day 443 — Integration pass:** Check art assets load from clean checkout.
- [ ] **Day 444 — Integration pass:** Capture baseline and polished version side-by-side.
- [ ] **Day 445 — Integration pass:** Record unresolved cross-platform visual differences.

- [ ] **Day 446 — Performance pass:** Profile the heaviest tested arena and identify visual bottlenecks.
- [ ] **Day 447 — Performance pass:** Tune the top measured bottleneck while preserving readability.
- [ ] **Day 448 — Performance pass:** Compare low/medium/high graphic presets on supported hardware.
- [ ] **Day 449 — Performance pass:** Test a sustained session for stability and memory growth.
- [ ] **Day 450 — Performance pass:** Record measured performance and any missing hardware evidence.

- [ ] **Day 451 — Mobile QA:** Test portrait layouts on available screen sizes and safe areas.
- [ ] **Day 452 — Mobile QA:** Review UI touch targets and comfort settings across both grips.
- [ ] **Day 453 — Mobile QA:** Check Android export rendering for shader/material fallbacks.
- [ ] **Day 454 — Mobile QA:** Inspect interrupted sessions and focus loss visually.
- [ ] **Day 455 — Mobile QA:** Publish tested device matrix without inventing results.

- [ ] **Day 456 — Multiplayer QA:** Review two-player test captures for synchronized visible states.
- [ ] **Day 457 — Multiplayer QA:** Test both rounds and custom arena inspection presentation.
- [ ] **Day 458 — Multiplayer QA:** Check reconnect, timeout and agreed match results.
- [ ] **Day 459 — Multiplayer QA:** Inspect packet-loss replays for visual artifacts.
- [ ] **Day 460 — Multiplayer QA:** Archive tested sessions and unresolved desync cases.

- [ ] **Day 461 — Campaign QA:** Review chapter transition and subtitle consistency.
- [ ] **Day 462 — Campaign QA:** Check visual navigation cues through each playable story area.
- [ ] **Day 463 — Campaign QA:** Test low-motion story camera and pause/resume states.
- [ ] **Day 464 — Campaign QA:** Inspect original asset provenance and missing textures.
- [ ] **Day 465 — Campaign QA:** Document campaign limitations and accepted captures.

- [ ] **Day 466 — Accessibility QA:** Verify color contrast on UI and gameplay critical cues.
- [ ] **Day 467 — Accessibility QA:** Test readable type and focus indicators at smallest supported screen.
- [ ] **Day 468 — Accessibility QA:** Review reduced-motion and flash intensity settings.
- [ ] **Day 469 — Accessibility QA:** Check keyboard debug and one-handed touch navigation.
- [ ] **Day 470 — Accessibility QA:** Record accessibility checklist with failures explicitly marked.

- [ ] **Day 471 — Art cleanup:** Identify distracting shader artifacts and seams from review captures.
- [ ] **Day 472 — Art cleanup:** Remove unreferenced duplicate assets and material variants.
- [ ] **Day 473 — Art cleanup:** Check LOD transitions and image compression quality.
- [ ] **Day 474 — Art cleanup:** Review final texture and geometry memory budgets.
- [ ] **Day 475 — Art cleanup:** Log content removals and confirm no gameplay regressions.

- [ ] **Day 476 — Store presentation:** Select representative verified gameplay frames for listing imagery.
- [ ] **Day 477 — Store presentation:** Create original portrait key art distinct from existing franchises.
- [ ] **Day 478 — Store presentation:** Frame feature graphics without misleading unlived modes.
- [ ] **Day 479 — Store presentation:** Check text legibility at thumbnail and storefront crop sizes.
- [ ] **Day 480 — Store presentation:** Save draft listings and distinguish concept art from screenshots.

- [ ] **Day 481 — Trailer and capture:** Choose an honest sequence of implemented gameplay moments.
- [ ] **Day 482 — Trailer and capture:** Capture clean footage with stable framing and no debug overlay.
- [ ] **Day 483 — Trailer and capture:** Grade footage consistently with the approved game palette.
- [ ] **Day 484 — Trailer and capture:** Check captions and pacing without using unlicensed music.
- [ ] **Day 485 — Trailer and capture:** Archive a trailer edit plan and raw evidence clips.

- [ ] **Day 486 — Release documentation:** Create visual diagrams of actual implemented architecture.
- [ ] **Day 487 — Release documentation:** Select before/after screenshots for engineering case studies.
- [ ] **Day 488 — Release documentation:** Match test report charts and screenshots to source revisions.
- [ ] **Day 489 — Release documentation:** Review license notices and public asset provenance.
- [ ] **Day 490 — Release documentation:** Publish a reproducible portfolio capture index.

- [ ] **Day 491 — Final visual regression:** Run fixed-pose screenshot comparisons on supported renderers.
- [ ] **Day 492 — Final visual regression:** Review known intentional deviations versus visual defects.
- [ ] **Day 493 — Final visual regression:** Check scope, markers and HUD across all graphics presets.
- [ ] **Day 494 — Final visual regression:** Rerun relevant regression tests after art fixes.
- [ ] **Day 495 — Final visual regression:** Lock final accepted image set with revision IDs.

- [ ] **Day 496 — Post-release readiness:** Review player-reported visual issues using real evidence if available.
- [ ] **Day 497 — Post-release readiness:** Rank polish fixes by impact and reproducibility.
- [ ] **Day 498 — Post-release readiness:** Create a documented hotfix visual verification checklist.
- [ ] **Day 499 — Post-release readiness:** Prepare an honest visual recap and explicit remaining limitations.
- [ ] **Day 500 — Post-release readiness:** Finish the 500-day art log with approved captures, budgets and follow-up backlog.
