extends Node

var save_path := "user://road_challenge.json"

# ============================================================
# TIERS
# The first three are open from the start; wins in the others open the next one.
# ============================================================

const START := {
	"tier1": true,
	"tier2": true,
	"tier3": true,
	"tier4": false,
	"tier5": false,
	"tier6": false,
	"tier7": false
}

const CLASS_ORDER := ["tier3", "tier4", "tier5", "tier6", "tier7"]

# Saves from before the tiers: what was open then opens the tier with the same kind of cars.
const OLD_CLASSES := {"sedans": "tier4", "urban": "tier5", "sport": "tier6", "sport_racing": "tier6", "supercars": "tier7"}

var unlocked := START.duplicate()
var progress := _no_wins()

static func _no_wins() -> Dictionary:
	var wins := {}
	for tier: String in CLASS_ORDER:
		wins[tier] = 0
	return wins

# ============================================================
# SAVE / LOAD
# ============================================================

func save_progress():

	var data := {
		"unlocked": unlocked,
		"progress": progress
	}

	var file := FileAccess.open(save_path, FileAccess.WRITE)

	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_progress():

	if not FileAccess.file_exists(save_path):
		save_progress()
		return

	var file := FileAccess.open(save_path, FileAccess.READ)

	if not file:
		return

	var text := file.get_as_text()

	file.close()

	var data = JSON.parse_string(text)

	if typeof(data) != TYPE_DICTIONARY:
		return

	if data.has("unlocked"):
		unlocked = data["unlocked"]

	if data.has("progress"):
		progress = data["progress"]

	if not unlocked.has("tier1"):
		var old := unlocked
		unlocked = START.duplicate()
		progress = _no_wins()
		for old_class: String in OLD_CLASSES:
			if old.get(old_class, false):
				unlocked[OLD_CLASSES[old_class]] = true

# ============================================================
# CHALLENGE REQUIREMENTS
# ============================================================

func get_required_races(class_id: String) -> int:

	if class_id == "tier3":
		return 2

	return 3

# ============================================================
# REGISTER WIN
# NORMAL RACE ONLY
# ============================================================

func register_win(class_id: String):

	if not progress.has(class_id):
		return

	progress[class_id] += 1

	var required := get_required_races(class_id)

	print(
		class_id,
		" Progress: ",
		progress[class_id],
		"/",
		required
	)

	if progress[class_id] >= required:
		unlock_next_class(class_id)

	save_progress()

# ============================================================
# UNLOCK NEXT CLASS
# ============================================================

func unlock_next_class(class_id: String):

	var idx := CLASS_ORDER.find(class_id)

	if idx == -1:
		return

	if idx >= CLASS_ORDER.size() - 1:
		return

	var next_class :String= CLASS_ORDER[idx + 1]

	if unlocked.get(next_class, false):
		return

	unlocked[next_class] = true

	print("UNLOCKED CLASS: ", next_class)

	save_progress()

# ============================================================
# DEBUG
# ============================================================

func reset_progress():

	unlocked = START.duplicate()
	progress = _no_wins()

	save_progress()

	print("Road Challenge reset")
