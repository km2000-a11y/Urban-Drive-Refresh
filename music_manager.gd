extends Node

var player: AudioStreamPlayer
var current_track_index := 0
var user_selected_track := false
var current_race_path := ""

var race_tracks := [
	"res://Songs/After Dark.mp3",
	"res://Songs/Afterlife City.mp3",
	"res://Songs/Electroids.mp3",
	"res://Songs/End of Mankind.mp3",
	"res://Songs/Ephermal Reign.mp3",
	"res://Songs/Incursion.mp3",
	"res://Songs/Infected Euphoria.mp3",
	"res://Songs/Queen of the Night.mp3",
	"res://Scenes/MachinimaSound.com_-_Sexergetic.mp3",
	"res://Songs/Skirt Shaker.mp3",
	"res://Songs/Summer Shade.mp3",
	"res://Songs/They Found Us.mp3"
]

func _ready() -> void:
	player = AudioStreamPlayer.new()
	if AudioServer.get_bus_index("Music") != -1:
		player.bus = "Music"   # own volume slider (see Global.ensure_audio_buses)
	add_child(player)
	player.volume_db = -6

	randomize()

func play_menu_music() -> void:
	var path := "res://Songs/menu_track.mp3"

	if player.stream and player.stream.resource_path == path and player.playing:
		return

	player.stream = load(path)
	player.play()

func play_race_music() -> void:

	if not user_selected_track:

		var new_index := randi() % race_tracks.size()

		while race_tracks.size() > 1 and new_index == current_track_index:
			new_index = randi() % race_tracks.size()

		current_track_index = new_index
		current_race_path = race_tracks[current_track_index]

		player.stream = load(current_race_path)
		player.play()
		return

	if player.stream and player.stream.resource_path == current_race_path and player.playing:
		return

	player.stream = load(current_race_path)
	player.play()

func play_jukebox_track(path: String) -> void:
	user_selected_track = true
	current_race_path = path

	player.stream = load(path)
	player.play()

func enable_random_music() -> void:
	user_selected_track = false

func stop_music() -> void:
	player.stop()

func start_countdown() -> void:
	player.stop()
	player.stream = null
func next_track() -> void:

	user_selected_track = true

	current_track_index += 1

	if current_track_index >= race_tracks.size():
		current_track_index = 0

	current_race_path = race_tracks[current_track_index]

	player.stream = load(current_race_path)
	player.play()
func previous_track() -> void:

	user_selected_track = true

	current_track_index -= 1

	if current_track_index < 0:
		current_track_index = race_tracks.size() - 1

	current_race_path = race_tracks[current_track_index]

	player.stream = load(current_race_path)
	player.play()
