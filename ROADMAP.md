# Roadmap
Phase gates — không triển khai tất cả một lượt.
| Phase | Trọng tâm | Tiêu chí qua giai đoạn |
|---|---|---|
| 0 Migration | backup web, project Godot typed, docs/Git/export | archive kiểm chứng, import/boot; Windows export còn phụ thuộc template |
| 1 Visual Prototype | sprite nam kính, movement/camera/parallax, phố Việt & nhà, ánh sáng/đèn pin/mưa/ngày đêm, animation | chạy và review hình ảnh, frame pacing/controller trên PC, duyệt art scale trước mở rộng |
| 2 Gameplay Prototype | zombie AI, combat, interaction, inventory/items, survival, transition, save/load | logic, trạng thái quay lại, save corruption tests |
| 3 Narrative Vertical Slice | prologue, trọ/phố, xe, nhà bỏ hoang, gia đình, NPC thù địch, lựa chọn/hậu quả, dialogue/mental/audio | 20–30 phút có chất lượng đánh giá thương mại |
| 4 Public Demo | polish art, performance, QA, UI, localization, controller, trailer/screenshot/store | build demo Windows, test người chơi, không blocker |
| 5 Content production | thế giới/narrative/NPC/quests, Nhà Nghỉ Lê Minh, The Red Team, vehicle, consequence | nội dung theo gate, QA từng region |
| 6 Alpha | toàn gameplay/cốt truyện, data | chơi xuyên suốt từ đầu tới kết thúc |
| 7 Beta | bug/balance/optimization, localization/accessibility, Steamworks | release candidate & giấy phép |
| 8 Release | commercial build, store/trailer, achievements/cloud, license, support | Steam release thật, không giả tích hợp |
Mốc hiện tại: 0.2.1 (Motion & Noir, bối cảnh sơ tán thực tế, tiếp xúc vật phẩm theo animation, giữ tỷ lệ 1:1). Phase 1 art approval vẫn mở; chưa coi Phase 2 hay Prologue hoàn tất.

## Next iterations (prologue, visual approval first)
- 0.2.1: initial animation continuity, grounded movement, interaction poses and noir grade implemented; graphical QA and full art pass still open.
- 0.2.2: infected perception/group behavior and variety.
- 0.2.3: character dialogue choices, NPC memory and consequences.
- 0.2.4: survival/combat/environment audio and essential enterable interiors.
- 0.2.5: truck and prologue conclusion. 0.3.0 gate: validated ~30 minute prologue, real PC art/performance review. Do not declare completion before those tests.
