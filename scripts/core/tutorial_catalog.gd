class_name SDTutorialCatalog
extends RefCounted
const IDS: Array[StringName] = [&"MOVE", &"INTERACT", &"BAG", &"STEALTH", &"COMBAT", &"HEAL", &"LIGHT", &"NEEDS", &"WEAPON", &"SAVE"]
const KEYS: Dictionary = {
	&"MOVE": ["A / D", "SHIFT", "C"], &"INTERACT": ["E", "A (GAMEPAD)"],
	&"BAG": ["I", "LB"], &"STEALTH": ["C", "B"], &"COMBAT": ["K / RT", "G / LT", "SPACE / L3"],
	&"HEAL": ["Q", "R3"], &"LIGHT": ["F", "X"], &"NEEDS": ["I", "LB"], &"WEAPON": ["I", "LB", "K / RT"], &"SAVE": ["ESC", "START"]
}
static func title(id: StringName) -> String:
	return TranslationServer.translate(StringName("TUT_"+String(id)+"_TITLE"))
static func body(id: StringName) -> String:
	return TranslationServer.translate(StringName("TUT_"+String(id)+"_BODY"))
