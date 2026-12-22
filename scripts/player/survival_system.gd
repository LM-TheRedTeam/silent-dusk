class_name SDSurvival
extends RefCounted
## Slow-paced gameplay needs. Values represent condition, not real medical guidance.
var hunger: float = 100.0
var thirst: float = 100.0
var fatigue: float = 0.0
var bleeding: bool = false
var damage_clock: float = 0.0
func tick(delta: float, sprinting: bool) -> int:
	hunger = maxf(0.0,hunger-delta*0.035)
	thirst = maxf(0.0,thirst-delta*(0.13 if sprinting else 0.055))
	fatigue = clampf(fatigue+delta*(0.10 if sprinting else 0.025),0,100)
	if bleeding or hunger <= 0.0 or thirst <= 0.0:
		damage_clock += delta
		if damage_clock >= 24.0:
			damage_clock = 0.0
			return 3 if bleeding else 2
	else:
		damage_clock = 0.0
	return 0
func eat() -> void:
	hunger = minf(100.0,hunger+35.0)
func drink() -> void:
	thirst = minf(100.0,thirst+45.0)
func rest() -> void:
	fatigue = maxf(0.0,fatigue-35.0)
	hunger = maxf(0.0,hunger-3.0)
	thirst = maxf(0.0,thirst-5.0)
func regen_factor() -> float:
	return clampf(minf(hunger,thirst)/50.0,0.35,1.0)*clampf(1.0-fatigue/140.0,0.35,1.0)
func snapshot() -> Dictionary:
	return {"hunger":hunger,"thirst":thirst,"fatigue":fatigue,"bleeding":bleeding,"damage_clock":damage_clock}
func restore(d: Dictionary) -> void:
	hunger = clampf(float(d.get("hunger",100)),0,100)
	thirst = clampf(float(d.get("thirst",100)),0,100)
	fatigue = clampf(float(d.get("fatigue",0)),0,100)
	bleeding = bool(d.get("bleeding",false))
	damage_clock = clampf(float(d.get("damage_clock",0)),0,24)
