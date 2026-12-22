class_name SDCombat
extends RefCounted
## Deliberate, single-contact actions. No free invulnerability or instant repeat.
enum Action {NONE, PUNCH, PUSH, DODGE, STRIKE}
var action: Action = Action.NONE
var elapsed: float = 0.0
var stamina: float = 100.0
var recovery: float = 0.0
var regen_delay: float = 0.0
var resolved: bool = false
var last_contact: bool = false
var regen_scale: float = 1.0

func begin(next: Action, player: MinhController) -> bool:
	if next == Action.NONE or action != Action.NONE or recovery > 0.0 or not player.input_enabled or player.hurt_timer > 0.0 or player.interacting > 0.0:
		return false
	var cost: float = 30.0 if next == Action.STRIKE else (24.0 if next == Action.PUNCH else (18.0 if next == Action.PUSH else 22.0))
	if stamina < cost:
		return false
	stamina -= cost
	regen_delay = 1.0
	action = next
	elapsed = 0.0
	resolved = false
	last_contact = false
	player.begin_combat_pose(&"punch" if next in [Action.PUNCH, Action.STRIKE] else (&"push" if next == Action.PUSH else &"dodge"))
	return true

func cancel(player: MinhController) -> void:
	action = Action.NONE
	player.combat_pose = &""
	recovery = maxf(recovery, 0.25)

func tick(delta: float, player: MinhController, walker: SDWalker) -> bool:
	recovery = maxf(0.0, recovery-delta)
	regen_delay = maxf(0.0, regen_delay-delta)
	if action == Action.NONE:
		if regen_delay <= 0.0 and player.logical_speed() < 145.0:
			stamina = minf(100.0, stamina+delta*17.0*regen_scale)
		return false
	elapsed += delta
	var contact: bool = false
	if not resolved and elapsed >= 0.22 and action != Action.DODGE:
		resolved = true
		if is_instance_valid(walker) and walker.state != SDWalker.State.DEAD:
			var dx: float = walker.global_position.x-player.global_position.x
			if absf(dx) <= (108.0 if action == Action.STRIKE else (86.0 if action == Action.PUNCH else 76.0)) * player.actor_scale and dx*player.facing >= 0.0 and walker._clear_path(player.global_position+Vector2(0,-110)*player.actor_scale,walker.global_position+Vector2(0,-110)*walker.actor_scale):
				walker.receive_impact(40 if action == Action.STRIKE else (25 if action == Action.PUNCH else 0), player.facing, 42.0 if action == Action.STRIKE else (30.0 if action == Action.PUNCH else 72.0))
				contact = true
				last_contact = true
	var duration: float = 0.56 if action == Action.DODGE else (0.82 if action == Action.STRIKE else 0.64)
	if elapsed >= duration:
		cancel(player)
	return contact
