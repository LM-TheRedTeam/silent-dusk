# PROGRESS — 0.2.1 / 22-12-2026
Current gate: **Phase 0 migration + first Phase 1 Visual Prototype delivered for review. Phase 1 not accepted yet.**
| System | State | Evidence / limitation |
|---|---|---|
| Legacy archive, audit | Implemented / Tested | archive/web-v1 at original commit; old web test passes |
| Godot project / Main Menu | Implemented / Tested | Godot 4.8 import/boot; menu real render |
| Side-view Minh / movement / animations | Implemented / Tested (logic) | original art, 5 clips; PC feel and animation polish need review |
| Vietnamese street and lodging | Implemented / Tested | textures and live render, floor and boundaries, other buildings mostly facades |
| Camera / parallax | Implemented / Tested (logic + render) | smoothing/lookahead/limits, multiple layers; cinematic tuning pending |
| Day/night / flashlight / rain / local light | Implemented / Tested (logic + render) | dynamic light, rain; no full weather/fog, dynamic reflections |
| Two-way area traversal / story interaction | Implemented / Tested | door fade, phone / notice; no persistent entity state |
| Audio ambience | Partially Implemented | synthetic rain bed, sound-design approval pending |
| Visual art | Prototype | 21 original PNGs (10 individual sign textures); not final HD commercial asset set; artist/user review required |
| VI/EN / settings | Partially Implemented / Tested | keys paired, localized menu, settings file; other modules not built |
| Input | Partially Implemented | keyboard and mapped controller tested in code, no physical controller |
| Windows .exe | Blocked | export attempted; Windows 4.8 stable templates missing in environment; PCK exported |
| Combat, zombie, survival, save | Partially Implemented / Tested | 0.1.7 single-slot saves, local AI and survival; see latest section |
| Steamworks/Steam Deck, truck, full quest, achievements | Not Started | Phase 2+; do not claim integration |
| Performance | Not Started (target-hardware profiler) | compatibility render via Mesa llvmpipe successful, vsync not supported in virtual driver; no 60 FPS claim |

## QA
- Legacy `node test.cjs` PASS.
- Full Godot import, headless menu boot, phase 1 smoke: **25/25** passed (key maps, translation, 7 menu entries, startup, floor, animation, speeds, flashlight, reading/closing note, area transitions, camera limits, rain, parallax, cycle, invalid area).
- Render QA: actual Compatibility OpenGL 4.5 via Mesa llvmpipe virtual display; menu, room and street captured. Screenshots inspected for readable Vietnamese, silhouette, scene and bounds.
- Raster dimensions/catalog via verify_assets.py.
- Export attempted: Windows desktop blocked (missing windows_debug_x86_64.exe and windows_release_x86_64.exe templates); PCK pack generated.
## Next
1. User review of art, framing, atmosphere, sprite proportions, movement/animation, street layout; iterate before gameplay scope expansion.
2. Install 4.8 stable Windows export templates on PC; build and run .exe, test keyboard and hardware controller and profile frame pacing at 720p/1080p.
3. Improve environment diversity/lighting/fog, animation grounding, sound and accessible settings as requested by review. Approve Phase 1; then begin Phase 2 through tests.

## 0.1.1 — art feedback pass
- Separate authored sign art, warmer sunset / richer colored lighting, improved menu fonts and focus presentation; all remain prototype art, not commercial final.
- Godot import, 25/25 smoke checks and real Compatibility render; extended preview for motel and pharmacy blocks. Rendering uses virtual software GPU, not target PC performance.
- Gameplay systems and Phase 1 gate unchanged; awaiting art feedback.

## 0.1.2 — Main Menu
- Implemented / Tested: independent sunset backdrop, right-facing Minh walk from the existing 8-frame atlas, gentle background drift, contact shadow and screen dust. All seven existing Godot menu entries retained; save actions remain disabled intentionally.
- Godot 4.8 import and 33/33 headless smoke checks passed, including settings/guide/credits, back, keyboard focus and walk motion. Raster verification passed (12 base textures, 10 signs, 42 localization pairs).
- Actual Compatibility-render menu captured in docs/previews/menu.jpg; visually reviewed at 640×360. Virtual graphics hardware only, no target PC performance or Windows executable validation.
- Menu art needs approval, character/background consistency polish and commercial AI/rights review; clouds are painted into the backdrop (not independently animated). Phase 1 remains open.

### Main menu title cleanup (0.1.2)
- Implemented / Tested: removed subtitle and tagline from the menu scene and script in both languages; retained the title, seven buttons, version label, animated background and existing behavior.
- 34/34 smoke checks passed; refreshed real Godot Compatibility-render preview. No new Windows build.

## 0.1.3 — grounded prologue clues
- Implemented: nine optional contextual records in the existing room/street, physical pixel props, 3 localized first-read thoughts, session-only journal and nonverbal character vocal cues. Title and prior gameplay maintained.
- Prologue scope locked to 25–30 minutes target; current play area is still a short prototype. No accessible new interiors, NPC, zombie combat, inventory/loot, truck or persistent save yet. 18 original synthesized clips: Minh (deep slightly rough baritone) and five additional age/timbre profiles; only Minh integrated into scenes. No English dub or actor clone; sonic quality needs listening approval.
- QA: Godot 4.8 import and 44/44 smoke checks passed (including 18 clips load, dialogue cue, journal). 14 base rasters, 10 signs and 64 translated keys verified. Actual Compatibility render of repair clue and journal inspected (virtual GPU); render exit emitted two ObjectDB leak warnings, not yet diagnosed.

## 0.1.4 — An Bình opening playable segment
- Implemented: six original wake poses (lying to sitting to standing), fade-in and skip, input lock until sequence finishes. Existing Minh identity kept. No full glasses-donning/equipment animation.
- Five linked areas: room 02 → corridor ↔ room 04 → reception ↔ street, all accessible doors have matching return links. Receipt relocated to reception; cold meal clue (total 10 optional records); prior nine evidence records preserved. Objective text, no map location header.
- Four actual pickups (water, bandage, crackers, batteries) removed when collected, deduplicated across scene reloads. I/LB opens bag; Q/R3 spends a bandage to recover 25 health. Other supplies are stored only; survival/weight/food consumption and permanent save not implemented.
- One adult infected in corridor, prototype Idle/Investigate/Chase/Search, nearby noise and frontal sight, crouched passage, limited chase range, contact damage and cooldown, defeat/restart. Position and last awareness retained during session; investigation/search simplified; no combat attacks, weapons, stealth occlusion or obstacle pathfinding. Avoidance is the intended opening approach.
- Original procedural indoor/outdoor footstep/door cues; infected low nonverbal groan; not commercial-quality sound design. Art prototypes authored at same pixel density, QA preview. Phase 1 art review still open; small gameplay iteration explicitly requested, no broad expansion. No 5–7 minute timing claim or completed 30-minute Prologue; NPC encounters, truck, survival, full save, chapter ending, Windows build/real hardware remain pending.
- QA: Godot 4.8 import and 65/65 smoke checks passed (opening control lock/release, area links, pickup uniqueness, inventory, crouch avoidance, detection, damage, bandage, remembered walker state, clue retention and foley initialization); 20 base raster dimensions, 10 sign textures, 101 paired translation keys verified. Actual Compatibility render in virtual software GPU captured, no ObjectDB leak warning in final run; no target Windows build/hardware performance claim. Visual polish and actual gamepad testing pending.


## 0.1.5 — Visual & AI overhaul
- Implemented: distinct HD Room 02/corridor textures, sunset lighting, dust, contact shadows and a low foreground cart with sight/light occlusion. Existing locations, story clues, pickups, and main menu retained.
- Implemented: new player atlas 7 rows (including breathing crouch and damage reaction), locomotion phase preservation, acceleration and velocity-dependent animation cadence; infected idle/walk/attack. Animation remains prototype-quality; no full motion-captured sequence or player combat.
- Implemented: six-state walker, real vision raycast, direction/range/crouch/flashlight detection, discrete sound events attenuated by cover, last-known location, pursuit/search and attack wind-up/recovery. Session memory extended; only one infected, no group behavior or obstacle navigation yet.
- Tested: 72/72 Godot 4.8 headless checks, including cover occlusion, noise attenuation, last-known memory and dodge/hit timing; 26 raster dimensions, 10 sign textures, 101 localization pairs.
- Partially implemented: commercial art consistency (Room 04/reception/street and wake animation still older pipeline), final animation/audio design, navigation and varied infected. Phase 1 gate still open. No claimed complete 30-minute chapter, Steam integration, target PC performance, Windows executable or real controller test.
- Actual 960×540 Godot Compatibility render captured for all 11 existing preview views; Room 02 and corridor visually checked. Virtual software GPU, not a performance benchmark. Render-only harness emitted two ObjectDB leak warnings at exit (still to diagnose); headless gameplay smoke completed 72/72 without reported script errors. No Windows export performed.


## 0.1.6 — An Bình visual consistency & first combat
- Implemented: unique original AI-assisted HD textures for Room 04 and reception matching Room 02/corridor. Four lodging spaces now share color/material direction. Pickup elevation adjusted to tabletop; original records, area links, story and all pickups retained.
- Implemented: SDCombat typed module for timed punch, shove, backstep, recovery, stamina consumption and regeneration. Punch checks direction/range/ray at contact; shove creates space without damage; backstep physically moves the player and grants no invulnerability. Hit interrupts player actions. Ten adult Minh animation rows, five infected rows including stagger and fall. Defeated infected remains dead upon area transition (session only); no kill reward or respawn.
- Implemented: localized, conditional stamina HUD; keyboard/mouse/controller mappings and guide. Distance-attenuated walker footstep/impact/groan, player swing and effort sounds; original synthetic cues, not final recording. Subtle window dust and light variation across four spaces. Short hit camera impulse.
- Tested: 89/89 headless gameplay regression checks before final atmosphere/audio pass, including timing, recovery, stamina, interrupt, shove, physical backstep, fall and corpse persistence; 30 base rasters, 10 signs, 105 translation pairs after adding the final defeat status.
- Partially implemented: no weapons, active block, multiple infected/group navigation, injury/needs simulation, vehicle, permanent save, later narrative scenes, full 20–30-minute prologue or commercial-ready animation/audio. Street and wake sequence still older art. Controller mappings present but not tested on physical hardware; Windows executable, measured target PC performance and Steam integration pending; Phase 1 art gate remains open.

- Final QA: clean Godot 4.8 import, 89/89 gameplay headless checks, all 13 actual Compatibility 960×540 render previews captured. Earlier render run showed two ObjectDB exit warnings; final verbose render completed without those warnings, so no claim of a fully resolved intermittent issue. Virtual software GPU only. PCK export succeeded; no Windows executable build.

## 0.1.7 — Survival & UX
- Implemented / Tested: 10 bilingual context tutorials, persistent seen IDs per installation; Guide from main and pause menu. Chapter title fades, thoughts subtitled at bottom. Nearby marker and selection tested.
- Implemented / Tested: weighted inventory (8 kg), pipe uses/durability, hunger/thirst/fatigue/bleeding, consumables, limited room rest.
- Implemented / Tested: versioned manual save, backup previous file, restore area/player/inventory/evidence/defeated infected; single slot only (backup recovery UI and autosave pending).
- Implemented / Tested: street Runner with separate atlas, local perception and patrol, faster chase/strike and independent persistent state. No group AI, expanded world or new story.
- QA: Godot 4.8 headless import and phase1_smoke **111/111 passed**. Actual Compatibility render captures. Windows/physical controller and target hardware performance still unverified.
- Art: no full street replacement, pipe overlay and runner atlas remain prototype. Phase 1 approval not assumed, Prologue not yet 30-minute complete.

## 0.1.8 — character identity & scale
- Implemented / Tested: Minh 160px, upright adult proportion; separate Walker (151px hunched), Runner (157px), Lan (145px) and Bảy (146px) atlases; matching collision, melee reach, torch and ground contact. Wake poses updated. Menu uses updated walk art.
- Implemented / Tested: two optional, independent survivor dialogues with nonverbal voice cues; fixed authored positions, no branching, roaming AI or NPC memory yet. Existing prologue story intact.
- Partially implemented: HD facade texture covers first ~1,175px of 3,520px street; rest retained. Distinct pose drawings reused in animation sequences; full commercial frame-by-frame cleanup pending.
- QA: 121/121 smoke checks, Godot 4.8 import and 21 real Compatibility screenshots; no script errors. Virtual Mesa llvmpipe; VSync unsupported and exit ObjectDB warnings. Windows performance and controller hardware not tested.
- Next: art approval and remaining street texture, pose continuity/foot planting, richer NPC/AI only after visual gate.

## 0.1.9 — exterior scale & movement
- Implemented: authored street scale 0.75, Minh 120px; indoors 1.0 / 160px. Separate sprite offset, shape, equipment, torch, foot shadow; no scaling CharacterBody root or Camera2D. Scale is assigned on area entry including save restore, never multiplied cumulatively.
- Implemented: facade and evidence texture calibration (fixed x and ground y427; legacy doors enlarged, previously tall HD doors compressed). Original assets kept. New CPU geometry previews of before/after use actual game atlases and textures, not gameplay screenshots.
- Implemented: logical movement/needs/foley/combat/perception and AI distances maintain relative scale; NPC and pickup/door marker proximity scaled, icons readable. No new chapter, no change in character identity.
- Render QA blocked: virtual display could not connect (X11/Wayland unavailable); do not label CPU proofs as live gameplay. Visual lighting/animation, Windows EXE, measured PC performance and controller hardware still need manual QA. Old street art still less detailed; HD repaint is a separate future art task.

- Final QA: 138/138 smoke checks passed (17 new scale/transition/interaction/combat/save checks), no script errors or warnings in final headless run. PCK export succeeded (8.2 MiB); no Windows EXE.

## 0.1.10 — canonical world scale (supersedes 0.1.9 per-area actor scale)
- Implemented: exactly 1 world unit per atlas pixel in all gameplay areas; native 160px Minh and existing individual NPC/zombie sizes. Camera zoom stays 1:1; exterior vertical framing -64px; lower road band is narrower in view, tall roofs may crop.
- Implemented: street scene architecture, foreground/evidence/parallax 4/3 uniformly about ground y427; enlarged boundaries and floor, anchors, NPC/runner patrol and lights. Existing textures retained, no HD repaint.
- Implemented: idempotent old street position and enemy memory migration, same schema with layout marker 2. Interior coordinates unchanged; old builds not expected to read new-layout saves correctly.
- CPU layout proof from actual runtime scene and atlases, no live lighting/animation/weather/HUD. Graphical QA remains pending, not a commercial art pass.

- Final QA: 143/143 headless checks passed, no final run warnings or errors. PCK export succeeded (8.2 MiB). Live render explicitly attempted and blocked by unavailable X11/Wayland; Windows EXE not tested.

## 0.2.0 — street visual overhaul
- Implemented: native 4693×720 full-width street texture. Preserve authored first four storefronts; repaint the six remaining facades with original AI-assisted HD pixel art, differentiated Vietnamese signs and local prop detail. Original v0.1.10 textures retained. Pack calibrated to current ground plane and static anchors.
- Implemented: independent cinematic dusk sky 2172×720 and near rooftops/tropical vegetation 2600×720; old far silhouette subdued. Near parallax 0.4 and sky 0.08, no camera zoom changes.
- Implemented: 60 deterministic world-space rain ripple points over road band, draw short pulses when rain enabled; pause and settings integrated. Puddle reflections are baked art, not real-time reflections. Props remain painted scenery, no new collision or enterable rooms.
- Keep Minh 160px and distinct NPC/zombie atlases, existing interactions, map coordinates, save schema and story intact.
- CPU proof captures of five locations from actual runtime scene and assets. Not gameplay renders; lighting, weather, animation and target PC performance require graphical QA. Commercial art and license/AI disclosure review pending.

- Final QA: 150/150 headless checks passed. PCK export successful (14.4 MiB); no Windows EXE. Graphical render attempted, unable to open display.

## 0.2.1 — Motion & Noir
- Implemented: early-collapse street correction, unique Minh Tâm shopfront, no permanent evacuation direction. Bilingual closure notice and Bảy dialogue now communicate uncertainty, no guaranteed route or spoilers; old art kept archival.
- Implemented: original motion atlas (16 generated poses, selected 6 distinct walk / 4 run / 4 reach and low pickup poses); retain idle/combat/crouch art and native actor scale. Distance phase with grounded stride transitions, braking, contact footstep audio, distinct door/inspect/high/low pickup tracks. Not a fully hand-animated commercial cycle.
- Implemented: pending world interaction, contact at 0.28 s and 0.48 s pose, repeat guards, cancellation on damage/area change/out-of-range, existing inventory/evidence/door transaction at contact. No physical hinged doors, hand IK or persistent prop physics.
- Implemented (runtime scene wiring, graphical QA pending): noir color grade via screen-space shader below HUD, new ambient palette; fixed side view and existing parallax remain.
- Tested: 159/159 smoke checks; include new motion atlas, pose tracks, distance progression, grade node placement, delayed pickup/inspection/door, repeat and cancellation; old save/scale/combat tests preserved.
- Not Started: full animation sets for NPC/zombie, all interiors repaint, 2.5D lighting/material art polish, Windows hardware visual QA, commercial release.
- Implemented: original cold storm-cloud sky texture (native 2172×720), old dusk preserved; current art remains fixed blue-hour across time preview.

- Final QA after sky swap: 159/159 headless checks passed; PCK export successful (19.8 MiB). Live graphical preview attempted, X11/Wayland unavailable; Windows EXE not built. CPU grade proofs do not verify actual render.
