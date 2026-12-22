# Art direction — HD pixel side view
## Khóa phong cách
Không top-down, isometric, xoay camera, góc chiến đấu riêng, chibi hoặc hình khối giả sprite trong bản thương mại. Tỷ lệ trưởng thành; tóc đen, kính đen, jacket xanh rêu, quần tối và balo là silhouette bắt buộc của Minh. Tỉ lệ sprite hiện hành 0.1.8: ô 224×224, Minh cao 160px, một pixel asset = một pixel viewport ở 960×540. Căn bàn chân y=216 trong atlas; mặt đất y≈428. Phóng theo nearest-neighbour, không trộn pixel density. Bản thử còn cần duyệt animation và nghệ thuật.

## Palette và texture
Thử bảng tối xanh đen (#121d27), xanh rêu (#59634a), xi măng xanh xám (#68786c), gạch nâu (#996b57), ánh điện vàng (#c5ac78), đèn pin lạnh (#dce8ff). Độ tương phản có đọc silhouette; dấu thời gian, ẩm mốc, rỉ, kính, vải, tường/cửa cũ. Biển hiệu Việt có dấu. Ưu tiên cảnh điện ảnh, mất mát đời thường, không làm thành phố phương Tây đổi tên.
## Layer
Sky (0.08), Far (0.20), Near (0.54), architecture (1), gameplay, foreground, lighting, weather. Camera bám ngang smoothing, look-ahead, giới hạn area. CanvasModulate ngày/đêm, PointLight2D, đèn pin, pole occluder, rain layer, phản chiếu tĩnh của mặt đường. Phase 1: chưa fog động, phản xạ vật lý, lá chuyển động, camera shake hoặc zoom/cinematic framing hoàn chỉnh. Thực hiện từng lớp sau review.
## Animation
Idle 4, walk 8, run 8, crouch 6, interact 4 frame trong atlas 1024×640. Dùng AnimatedSprite2D, atlas đồng nhất. Thử cảm giác trọng lượng/tiếp xúc đất và tránh trượt chân; animation thương mại cần pass review. Còn climb/jump phù hợp, stumble/hurt/death, melee/aim/shoot/reload/push, open door/loot/eat/drink/heal/sleep/vehicle. Equipment overlays về sau.
## Audio & presentation
Rain bed tổng hợp dùng để thử không khí, không dùng như âm thanh đã đạt chuẩn. Bản thương mại cần âm thanh bề mặt, mưa/gió/sấm/côn trùng, cửa, zombie, máy xe, radio/loa, thở/va chạm; âm thanh theo khoảng cách, ambient melancholic minimalist, không nhạc liên tục. UI trầm, dễ đọc, font dấu Việt; không dùng icon rực rỡ. Hỗ trợ độ sáng/cỡ chữ/phụ đề.
## Quy trình
Asset gốc PNG, source generator lưu tools; artist pass có palette, material & animation sheet, kiểm tra scale, viền, giấy phép, frame, in-game lighting. Không xem concept art là gameplay sprite. Không đưa asset chưa duyệt hoặc chưa xác nhận giấy phép vào release. Ảnh render kiểm thử thực tế trong docs/previews.

## 0.1.1 — feedback iteration
Replace templated rectangular text strips with separately authored raster sign designs at native game pixel density: yellow hand-painted grocery, blue enamel lodging, timber café, red corrugated workshop, pink neon motel, painted canvas rice shop, green/cream pharmacy lightbox, electric repair emblem, industrial stencil and evacuation arrow. Materials, engraved fasteners, paint wear, icons and lettering composition differ. Not photographs or third-party logos.
Palette evolves toward cinematic warm coral/amber against blue-violet shadows and localized teal/neon colors, preserving readability and late-evening mood. Barlow Condensed Bold for title/actions and Space Grotesk for UI body, with Vietnamese support. No copying Replaced artwork; its broad warm-cool cinematic contrast is a directional reference only.

## 0.1.2 — main menu sunset
Dedicated original AI-assisted cinematic key art (not an in-world tile or copied game asset): abandoned Vietnamese roadside, electric poles, motorbike, distant truck, puddle reflections and coral/amber sunset. Native 960×540 texture, nearest sampling, preserved teal/violet shadows for left-side menu readability. Minh uses the existing eight-frame walk atlas facing right, with a restrained warm tint, contact shadow and a slow looping crossing toward the sun. The backdrop drifts gently and pixel dust moves independently; no fake gameplay, no change to scene cameras. Menu art remains subject to art consistency and release rights review.

## 0.1.4 An Bình
Native-size prototype corridor, small rented room, reception: numbered doors, barred sunset-lit windows, chipped plaster, plastic stools, food dome, tiled floor, wear, reception sign; no westernized architecture or fixed base. Side-view original adult wake/Walker poses. Texture and sprite quality still below final commercial HD pixel standard; animation and atmosphere require further artist pass, avoid claiming final art.

### 0.1.5 — Visual & AI pass: An Bình
- New unique 1600×540 corridor and 1280×540 Room 02 background textures: warm sunset, oxidized rails, peeling plaster, worn blue-green paint and reflective floral cement/ceramic tiles. Original layout is retained for gameplay interaction anchors.
- Actor atlases stay 128×128 per cell; adult proportions, glasses, olive jacket, backpack, stride transitions, breathing crouch and a hit reaction. Infected's maintenance uniform, hunch and wind-up use distinct poses. Contact shadows ground both actors; subtle world-space dust in the corridor. Laundry cart is a foreground prop that actually blocks low line of sight, not a painted gameplay promise.
- Backgrounds are AI-assisted prototype assets with human layout integration and review; detailed art still needs pixel-level continuity, Room 04/reception/street matching, animation cleanup and commercial approval. Do not label as final art.

### 0.1.6
Room 04 and reception have independent HD textures with matching aged plaster, faded teal walls, traditional Vietnamese tiles, signage, reception counter and covered meal. All four interiors retain the same navigation/interaction scale. Dynamic dust and modest light variation across the four rooms, not a substitute for real material lighting. Actor combat silhouettes are hand-authored procedural pixel poses; final animation cleanup, street/background matching, wake sequence and visual review remain open.

## 0.1.8 — adult character standard
- Minh 160px relative to 180–190px interior doors; Walker 151px hunched, Runner 157px leaning, Lan 145px, Bảy 146px hunched. Distinct body shape, clothing, face/hair and gait; not recolors of a shared sprite.
- Each placed character needs independent art identity; reuse runtime controllers, not silhouettes. NPC dialogue poses and infected motions are authored separately. 16 Minh poses, 4 each other identity, 6 Minh wake poses; sequences reuse drawings; no claim of full commercial animation.
- Native 224px cells, 216 foot baseline, nearest sampling; match collider and interaction anchors to scale; test against doors and furniture. AI-assisted prototype art, final consistency and release review pending.
- Street first four facade section receives warm Vietnamese HD art, blending into the original strip; remaining architecture requires future pass.

## 0.1.9 — exterior composition
Outdoor actors are 0.75 of native atlas size (Minh 120px; Runner ~118px; Lan ~109px; Bảy ~110px) and stand at the same y427 baseline. Interiors still use 160px Minh. All existing street architecture is recalibrated: roof band y≤80 and pavement y≥427 unchanged, ground-floor openings normalized through the first and old facade strips using a continuous x blend. Target actor/door proportion approximately 0.75–0.85; avoid huge characters relative to storefronts. This is a spatial correction, not a full HD repaint. CPU layout proofs in docs/previews/scale_019_* show before/after without real-time lighting, HUD or weather.

## 0.1.10 — canonical scale (supersedes 0.1.9)
The 160px native Minh sprite and other identity heights (Walker 151px, Runner 157px, Lan 145px, Bảy 146px) are identical indoors/outdoors. Never scale an actor based on area. Enlarge street architecture/props 4/3 uniformly on both axes around ground y427; use 1:1 camera, movable framing only (-64 px top outdoors, 0 indoors). The camera trades some sky/road/roof coverage for the same apparent actor height. No new art identity or repaint. CPU proof from scene coordinates shows geometry, not gameplay screenshots.

## 0.2.0 — unified street visual pass
Native 4693×720 street atlas, first four facades retained, six new painted facade designs: Nhà Nghỉ Lê Minh, Quán Cơm Bình Dân, Hiệu Thuốc An Tâm, Điện Dân Dụng, Kho Vật Tư An Bình, Khu Sơ Tán. Specific sign materials (neon, lightbox, enameled/painted/metal signs) and Vietnamese props (scooters, bicycle, bánh mì cart, stools, crates, rooftop tanks). Separate dark-purple/rose cloud sky and layered tropical neighborhood silhouette with tiled roofs and palms. Warm lamps against aged teal/plaster and wet street reflections; rain ripples drawn world-space. Prior near/far/simple art retained as sources, far silhouette muted. Some roof crop is intentional with 1:1 camera. No real-time reflection, no claimed final-grade art or graphical lighting validation.

## 0.2.1 — noir 2.5D direction (current, supersedes warm/coral default)
- Reference: Silver Pines (Wych Elm/Team17), broad noir contrast, atmospheric layering and hand-animated feeling only. Original Silent Dusk art and Vietnam identity; do not copy characters, locations, assets or exact imagery. The game remains fixed orthogonal side-view 2D, with layered 2.5D visual depth. No 3D camera or genre pivot.
- Blue-grey/teal shadow masses, muted aged plaster, restrained warm amber practical lights, selective warm dusk areas rather than uniformly orange. Shader grade preserves pixel edges, selective contrast and subtle vignette; UI unaffected. Ambient lighting revised. Review palette with PC display; do not claim final quality.
- Existing wear is ordinary pre-outbreak tropical wear (paint, rust, damp); no rapid years-long overgrowth, permanent post-collapse structures or conveniently installed evacuation signs just days after H-32. Use temporary tape/barriers, closed shutters, abandoned belongings and credible paper clues.
- Existing approved Minh identity retained. Separate motion sheet with 16 original poses, 224 px cells, foot baseline 216, standing reference height 160, nearest sampling. No changes to native NPC or infected scale, no swapped identities.
- New slate/teal storm-cloud sky atlas replaces bright rose/orange sky on An Bình street; subtle muted amber horizon. Fixed blue-hour art under current lighting cycle (not full time-of-day sky blending). Prior sky retained.
