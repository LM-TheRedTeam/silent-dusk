# Technical design
Godot 4.8 stable, Compatibility, typed GDScript, 960×540 viewport, nearest texture. Windows x86_64 preset; desktop first. Godot project tại repository root. Không cần Python để chạy.
## Phase 1 architecture
- App autoload: InputMap keyboard/gamepad, Translation từ JSON, preferences ConfigFile `user://settings.cfg`.
- MainMenu Control, SDUI style helpers, SDHUD CanvasLayer; luồng navigation và panel đọc tin nhắn. Continue/Load disabled có thông báo, không phải hệ thống save.
- SDSession giữ MinhController, area host, HUD, SDDayNight, SDWeather, SDAmbience. SDLocation scene chứa layers, floor, boundaries, Spawns, Interactions. SDInteraction Marker2D keyed by translation, link target/spawn; chọn điểm trong 76px.
- Minh CharacterBody2D + AnimatedSprite2D atlas + Camera2D smoothing và look-ahead + PointLight2D. Collision x/y, gravity, acceleration. InputMap có action keyboard và joy; phần cứng chưa kiểm.
- Scene transfer unload scene cũ, spawn theo marker, giữ player/cycle, crossfade. Lighting CanvasModulate and light nodes; Weather screen overlay per delta; rain audio generated runtime.
- JSON localization VI/EN; bản dịch nạp lúc boot. Không hardcode text gameplay trong script ngoài brand và lựa chọn tên ngôn ngữ. Sign Việt là artwork diegetic.
- Tests: headless smoke scene và optional real-render scene; asset dimensions / catalog Python.
## Module contract (planned)
AnimationController, CombatSystem, HealthSystem, SurvivalSystem, MentalStateSystem; Inventory/Equipment/Crafting; InteractionSystem mở rộng; ZombieAI và NPCController; NPCMemorySystem, Dialogue, Quest, Consequence; WorldManager, WorldState, AreaStreaming; VehicleController/Upgrade; Lighting/Weather/DayNight/Audio; SaveManager, Input/Localization, AchievementManager, UIManager. Tách khi có feature thực, không tạo module rỗng giả hoàn thành. Resources, signals, stable IDs, typed enums.
## Save (Phase 2+)
Serialize có schema_version, player, inventory, equipment, mental, vehicle, quest, choices, world (areas/entity IDs, flags, NPC memory), pending consequences. Multiple slots, autosave/manual ở thời điểm an toàn; temp file/atomic rename, backup và xác nhận xóa; migration schema, validate corruption, Steam Cloud sau. Không lưu trên IndexedDB desktop.
## Steam & shipping
Internal achievement IDs, Cloud slots, Overlay, Rich Presence, controller, Deck, localization, crash logging, Windows demo and release presets. Steamworks cần SDK/plugin, App ID, tài khoản và thử nghiệm store: **Not Started**, không giả lập thành tích tích hợp. Web export tùy chọn (không gameplay song song Phaser). Target 60FPS PC; profile tải texture/light/particles/AI/audio/memory/scene/save thật trước khẳng định.

## 0.1.3 evidence / VO
SDInteraction exports record_evidence and thought_key. SDEvidenceLog stores stable body keys and titles within SDSession, deduplicated across scene unloads. SDEvidenceJournal uses localized text and ItemList; J / controller Back opens and locks movement, Escape/Back closes. Voice player maps Minh line IDs to one of three original non-language vocalizations in audio/voice/cues/minh; play_profile supports five further timbre profiles. Missing clips/unknown IDs do not error and subtitle text remains visible. No runtime synthesis or third-party API. Intro and first-time character thoughts only; documents are silent. No save integration yet.

## 0.1.4 segment
SDWakeSequence is a separate six-frame atlas; SDSession locks controls and shows original sprite on finish/skip. SDLocation contains reusable marker links and props. SDLodgingInventory records stable pickup IDs and item counts; collected markers are hidden and ignored on reentry; use_bandage consumes one and recovers 25/100 condition. SDWalker processes only active corridor, detection, pursuit and cooldown; previous position/awareness stored by session on room change; no navmesh/occlusion yet. Defeat offers full scene restart. SDLodgingFoley makes short original WAV cues at runtime; two step surfaces and door. No inventory/save disk persistence. UI localization in catalog.

### 0.1.5 perception and presentation
- SDWalker: Idle, Patrol, Investigate, Chase, Search, Attack. Physics ray on vision-only layer 4; low cover can conceal a crouched player, but crouching is not invisibility. Facing, distance, crouch and directed flashlight affect detection. Step/door sound events attenuate through cover. Awareness stores last known location, searches there, then returns to patrol. No real-time omniscient tracking when the target is not perceived.
- Attack uses a 0.30 s telegraph and range/facing/LOS recheck, 0.70 s animation/recovery and additional cooldown. One stationary corridor actor; no navigation mesh, group communication, other infected classes, player weapon combat or cross-area pursuit.
- World state remembers position, facing and last known location in session; pursuit becomes Search on area reload. No disk save yet.
- Cover cart's layer 4 is not in player collision mask; actors pass behind it in side-view lane. LightOccluder2D interacts with flashlight shadows. Contact shadows and dust are independent visuals. Footstep events are emitted at distinct walk/run/crouch intervals through the existing procedural sound system.

### 0.1.6 combat
SDCombat (RefCounted) maintains state, time, stamina, recovery and one contact per action. On the contact frame, direction, maximum reach and cover raycast are evaluated; shove applies displacement/stagger without damage. Backstep is a short physical movement opposite the player's facing; no immunity. Actor state blocks locomotion during commitment; hit cancels combat. SDWalker owns local health, knockback, STAGGER/DEAD states and distinct animations. Session memory restores health/corpse on revisits; no disk persistence yet. Spatial impact/step sound nodes and combat sound player have attenuation and pause behavior. HUD shows stamina only when depleted; no floating HP bars. Existing area transition and evidence logic retained.

### 0.1.7 survival & UX
- SDInteraction owns a world-space SDInteractionIndicator; SDLocation selects nearby candidates and SDSession suppresses during modal/combat. SDTutorialCatalog uses translation keys, App persists seen IDs in tutorials.cfg independent of slot; SDHUD queues and SDTutorialGuide reuses catalog.
- SDSurvival owns needs; SDLodgingInventory owns weights, items and pipe durability. SDCombat owns timed contact and stamina; SDSession coordinates damage/consumables.
- SDSaveManager uses user://survival_slot.cfg schema 1, validated ConfigFile, staged rename and previous-file backup. Safe manual save only, no autosave or multi-slot yet. Separate enemy memory by area; no Steam integration.

## 0.1.8 actor presentation
ActorFrames centralizes atlas slicing and clip definitions, not art identity. Each actor has a separate texture. PlayerController uses taller standing/crouch shapes, adult-height torch and combat ray. Local visual hitstop and camera impulse do not stop survival clock. Survivor nodes are fixed optional interactables with separate localized note-style dialogue and voice cue; no NPC memory/consequences yet.

## 0.1.9 — authored area unit
SDLocation.actor_scale configures the player, infected and survivor art on each instantiation. Explicit sprite offset / scale, collider dimensions, shadow, torch, weapon, horizontal movement/acceleration, interaction radius and AI distances preserve the physical relationship; normalized logical speed feeds needs/foley/stamina thresholds. Camera remains unscaled. Save schema unchanged, since scale derives from area ID on load. tools/calibrate_street.gd remaps the existing street and evidence artwork offline, retaining fixed width and sidewalk coordinates; no runtime shader or dependency.

## 0.1.10 — common world unit
SDLocation.ACTOR_SCALE = 1.0 replaces exported scale. Camera zoom is reset to Vector2.ONE per area, top from SDLocation.camera_top. Street width 4693 world px; every street landmark x uses old x*4/3, y remains 427 at foot level, other art/light positions expand about that ground. Static floor/boundary shapes and patrol intervals were resized, actor roots unscaled. Save layout marker 2 migrates old player street x and street infected x/last_known once, even when player saves indoors; indoor positions untouched. Read and restore are idempotent; write records layout 2; historical saves are not rewritten on read.

## 0.2.0 environment
tools/pack_street_v20.gd packs first strip and two generated plates through piecewise x/y placement to existing native street coordinates (floor y427), plus independent sky and near layers. Architecture Sprite2D now scale 1 and image 4693×720; other scene anchors unchanged. New SDStreetAtmosphere is a road-only Node2D with seeded positions and bounded short arc drawing, not physics entities. Session propagates rain settings and pause state. Existing camera, character sizes, save layout 2 and collision coordinates unchanged.

## 0.2.1 — movement and interaction timing
MinhController advances gait phase from actual horizontal movement after move_and_slide, preserves phase across walk/run/crouch, brakes before reversing and emits a single consumed half-cycle contact for foley/AI noise. SDSession holds a single pending SDInteraction and commits one transaction at 0.28 s; SDInteraction supplies door/low pickup/high pickup/inspection pose. Invalid point, damage, area change and out-of-range cancel before commit. Pausing freezes progress; save blocked during pending action. Door remains existing coordinated sound/fade, not animated geometry. Physics/scale/save schema unchanged. ColorRect shader on CanvasLayer 6 samples rendered world and weather; HUD on 10 remains ungraded. No shader visual verification in headless mode.
