extends Node

var player: AudioStreamPlayer
var current_track_index := 0
var user_selected_track := false
var current_race_path := ""

## The songs are made by tools/music_generator; a song's file name is its title.
const MENU_TRACK := "res://Audio/Music/Four on the Grid.ogg"
const SETTINGS_SONG := "race_song"   # in Global.SETTINGS_PATH: title of the picked song, "" = shuffle

var race_tracks := [
	"res://Audio/Music/Hot Tarmac.ogg",
	"res://Audio/Music/Mango Boulevard.ogg",
	"res://Audio/Music/Kick the Kerb.ogg",
	"res://Audio/Music/Rattle the Block.ogg",
	"res://Audio/Music/Steel Overpass.ogg",
	"res://Audio/Music/Scrapyard Carnival.ogg",
	"res://Audio/Music/Neon Claws.ogg"
]

func song_title(index: int) -> String:
	return race_tracks[index].get_file().get_basename()

func _load_song(path: String) -> AudioStream:
	var stream: AudioStream = load(path)
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	return stream

func _is_playing(path: String) -> bool:
	return player.stream != null and player.stream.resource_path == path and player.playing

func _ready() -> void:
	player = AudioStreamPlayer.new()
	# Stream the music instead of playing it as a Web Audio sample: in web builds a sample
	# is decoded in full before it starts, which froze the game for about a second every
	# time a song began (race start, next track, menu).
	player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	if AudioServer.get_bus_index("Music") != -1:
		player.bus = "Music"   # own volume slider (see Global.ensure_audio_buses)
	add_child(player)
	player.volume_db = -6

	randomize()
	_load_choice()

# The song picked in the pause menu is remembered. One that is no longer in the
# game (an old save, a renamed song) falls back to shuffle.
func _load_choice() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Global.SETTINGS_PATH) != OK:
		return
	var title := str(cfg.get_value("audio", SETTINGS_SONG, ""))
	for i in race_tracks.size():
		if song_title(i) == title:
			current_track_index = i
			current_race_path = race_tracks[i]
			user_selected_track = true

func _save_choice() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Global.SETTINGS_PATH)
	cfg.set_value("audio", SETTINGS_SONG, song_title(current_track_index) if user_selected_track else "")
	cfg.save(Global.SETTINGS_PATH)

func play_menu_music() -> void:
	if _is_playing(MENU_TRACK):
		return

	player.stream = _load_song(MENU_TRACK)
	player.play()

func play_race_music() -> void:

	if not user_selected_track:
		# main.gd and the race managers both call this at the start; the countdown
		# stops the music first, so a race track already playing means this race's
		# song was just picked: don't swap it for another one.
		if current_race_path != "" and _is_playing(current_race_path):
			return

		var new_index := randi() % race_tracks.size()

		while race_tracks.size() > 1 and new_index == current_track_index:
			new_index = randi() % race_tracks.size()

		current_track_index = new_index
		current_race_path = race_tracks[current_track_index]

		player.stream = _load_song(current_race_path)
		player.play()
		return

	if _is_playing(current_race_path):
		return

	player.stream = _load_song(current_race_path)
	player.play()

func play_track(index: int) -> void:
	user_selected_track = true
	current_track_index = wrapi(index, 0, race_tracks.size())
	current_race_path = race_tracks[current_track_index]
	_save_choice()

	player.stream = _load_song(current_race_path)
	player.play()

func next_track() -> void:
	play_track(current_track_index + 1)

func previous_track() -> void:
	play_track(current_track_index - 1)

# A random song each race. The one playing now carries on.
func enable_random_music() -> void:
	user_selected_track = false
	_save_choice()

func stop_music() -> void:
	player.stop()

func start_countdown() -> void:
	player.stop()
	player.stream = null
