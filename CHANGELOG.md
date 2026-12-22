# Changelog
## 0.2.1 — 2026-12-22 — Motion & Noir
- Correct premature evacuation signage: ordinary Minh Tâm grocery, improvised blockade and uncertain local reports.
- Original 16-pose motion atlas, distance-based gait, braking and contact footsteps, timed prop interaction with cancellation and repeated-input guard.
- Noir screen grade below HUD and colder ambient palette. Fixed native actor scale, scene coordinates, narrative and save format retained.
- 159/159 headless tests; graphics / commercial art validation pending.

## 0.2.0 — 2026-12-22 — Visual Overhaul
- Repaint remaining six street facades with original HD pixel art and individually authored Vietnamese signs/props, keeping first four. Full native-sized architecture texture.
- New cinematic sky and detailed distant neighborhood layer, rain ripples anchored to the wet road.
- Preserved 160px native Minh, 1:1 camera, collision, entrance/quest/NPC coordinates and save compatibility.
- CPU layout proofs; no live gameplay screenshot or claim of final commercial art.

## 0.1.10 — 2026-12-22 — Unified world scale
- Native 160px Minh everywhere, NPC and infected maintain their individual sizes; removed per-area scale override.
- Enlarge street uniformly 4/3 and all related anchors/collision/lighting; camera 1:1 with adjusted framing.
- Migrate legacy street positions and Runner memory once; preserve indoor saves and original assets.
- CPU layout proofs only, no new runtime screenshot.

## 0.1.9 — 2026-12-22 — Street scale & movement
- Corrected exterior actors to 75% world scale, with full indoor scale restored on return; retained art identity and foot pivot.
- Calibrated facade/door heights across the entire existing street strip, including evidence anchors; no map or save coordinates changed.
- Synchronized collider, movement, combat/AI, torch, interaction and footstep intensity across area scales.
- CPU before/after layout proofs, not rendered gameplay; graphics display unavailable in this session.

## 0.1.8 — 2026-12-22 — Character identity & scale
- Five distinct original HD character atlases; adult Minh with glasses, backpack, grounded feet and adjusted collision and melee reach. Six wake poses, updated menu walk, local hitstop and camera feedback.
- Two optional survivors with separate bilingual dialogue and nonverbal voice cues.
- First street segment rebuilt with detailed Vietnamese facades; rest unchanged.
- 121/121 smoke checks and actual Godot previews. Sprite timing and commercial artwork remain prototype; no new chapter.

## 0.1.7 — 2026-12-22 — Survival & interaction UX
- Context-sensitive world-space icons for doors, pickups and clues; highlights only the nearest actionable point.
- Brief cinematic chapter title and bottom thought subtitles; ten one-time tutorial cards with persistent history, bilingual Guide from menu/pause.
- 8 kg inventory, food/water/rest and bleeding, 100% durability steel pipe, timed melee.
- Manual safe-area single-slot save/load, prior save backup, persistent evidence/pickups and independent corridor/street infected state.
- Street runner: original workwear atlas, faster pursuit and attack; no new story or locations.
- Existing street textures retained; full commercial sprite/animation polish still pending. QA 111/111 smoke checks.

## 0.1.6 — 2026-12-22 — Visual consistency & first combat
- New HD Room 04 and reception textures, familiar Vietnamese details and corrected pickup placement.
- Timed unarmed punch, shove, backstep and stamina; infected stagger, knockback, death pose and session persistence.
- Conditional stamina HUD, updated bilingual controls, spatial foley and dust/light variation in all lodging interiors.
- Prior prologue content retained; no new story/locations.

## 0.1.5 — 2026-12-22 — Visual & AI Overhaul
- Unique HD textures for Room 02/corridor; original furniture, clues and doors remain in place. Warm sunset, aged materials, window dust, contact shadows and a foreground cart.
- Seven Minh animation states, speed-aware transition phase, crouch breathing and hurt pose; three infected animation rows including wind-up/attack.
- Local raycast sight, directional torch, sound events with cover attenuation, patrol, investigate, pursue last known location, search and telegraphed attacks.
- No new story/locations; art/animations and additional AI types remain in production.

## 0.1.4 — 2026-12-22
- Animated wake sequence; An Bình corridor, room 04 and reception connected to original room/street.
- Four in-world pickups, backpack, bandage use, context objective, one first-infected stealth encounter with condition damage and restart.
- Grounded reception clue, original environment/actor prototypes and procedural step/door sounds; title and prior evidence unchanged.

## 0.1.3 — 2026-12-22
- Grounded opening backstory: Minh’s stalled delivery, overheated truck, lodging receipt and illness, minimal non-spoiler epidemic headlines.
- Nine optional evidence interactions, journal, first-read character thoughts, original small environment prop overlays.
- Six nonverbal voice profiles, eighteen original cues, deep Minh voice with subtitle-driven narrative. No actor clone or English dub.

## 0.1.2 — 2026-12-22
- Main-menu title-only presentation per user feedback; remove subtitle and tagline, retain all functions. 34/34 smoke checks.
- Dedicated original sunset main menu texture and animated Minh walking toward the horizon; gentle backdrop drift and atmospheric dust.
- Retained the existing Godot menu functions and localization, plus the previous HUD cleanup.
- Expanded headless smoke suite to 33 checks, verified texture dimensions and rendered the new menu.

## 0.1.1 — 2026-12-22
- Art iteration based on user feedback: ten distinct original storefront textures (enamel, painted metal, timber, neon, canvas, lightbox, directional signs), individually generated and registered.
- Rich sunset palette, differentiated facades, colored local storefront light and wet road highlights.
- Barlow Condensed Bold and Space Grotesk Regular with OFL licenses, improved menu composition and focus/hover styles.
- Expanded render QA to three sections of the street; unchanged side-view movement and locations.

## 0.1.0 — 2026-12-22
- Archive original web branch at baseline; replace main development with native Godot 4 / Compatibility project.
- New typed modules, native main menu, VI/EN keys, settings persistence, input mappings.
- Original 128px-frame Minh atlas (idle/walk/run/crouch/interact) and original street/rental room art; side-view motion/collision/camera.
- Real Parallax2D, dynamic day/night grading, lights/flashlight, foreground shadows and screen rain, synthetic rain ambience.
- Door transitions both ways, phone/narrative notice; basic pause.
- Smoke and render QA scenes / art verification / Windows export preset; document the missing Windows templates.
- Establish design, technical, art, story, world, asset, roadmap, progress and migration audit docs.
