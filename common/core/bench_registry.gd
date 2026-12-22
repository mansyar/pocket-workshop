class_name BenchRegistry
extends RefCounted

## Pure bench registry contract for the thin MVP shell (FR-1).
##
## Resolves bench metadata from static data only: no scene loading, player data,
## global app state, or rendered shell screen. Signal Garden is the sole MVP bench.


class BenchEntry:
	extends RefCounted
	var id: String = ""
	var title_key: String = ""
	var scene_path: String = ""
	var profile_section: String = ""
	var package_identity: String = ""

	func _init(
		p_id: String = "",
		p_title_key: String = "",
		p_scene_path: String = "",
		p_profile_section: String = "",
		p_package_identity: String = ""
	) -> void:
		id = p_id
		title_key = p_title_key
		scene_path = p_scene_path
		profile_section = p_profile_section
		package_identity = p_package_identity


const SIGNAL_GARDEN_ID: String = "signal_garden"
const SIGNAL_GARDEN_TITLE_KEY: String = "SG_BENCH_SIGNAL_GARDEN_TITLE"
const SIGNAL_GARDEN_SCENE_PATH: String = "res://games/signal_garden/ui/play_scene.tscn"
const SIGNAL_GARDEN_PROFILE_SECTION: String = "games.signal_garden"
const SIGNAL_GARDEN_PACKAGE_IDENTITY: String = "com.mansyar.pocketworkshop.signal_garden"


static func entries() -> Array[BenchEntry]:
	var result: Array[BenchEntry] = []
	result.append(signal_garden_entry())
	return result


static func signal_garden_entry() -> BenchEntry:
	return BenchEntry.new(
		SIGNAL_GARDEN_ID,
		SIGNAL_GARDEN_TITLE_KEY,
		SIGNAL_GARDEN_SCENE_PATH,
		SIGNAL_GARDEN_PROFILE_SECTION,
		SIGNAL_GARDEN_PACKAGE_IDENTITY
	)


static func resolve(bench_id: String) -> BenchEntry:
	var wanted: String = bench_id.strip_edges()
	if wanted.is_empty():
		return null
	for entry: BenchEntry in entries():
		if entry.id == wanted:
			return entry
	return null
