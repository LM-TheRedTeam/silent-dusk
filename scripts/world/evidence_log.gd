class_name SDEvidenceLog
extends RefCounted
## Session-only discoveries. Keys survive scene reloads, never duplicate.
var records: Dictionary = {}

func discover(id: StringName, title: StringName) -> bool:
	if id.is_empty() or records.has(id):
		return false
	records[id] = title
	return true
