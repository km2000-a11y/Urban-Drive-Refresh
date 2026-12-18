extends Node

var player: AudioStreamPlayer
var current_track_index := 0
var user_selected_track := false
var current_race_path := ""

var race_tracks := [
	"res://Audio/Music/After Dark.mp3",
	"res://Audio/Music/Afterlife City.mp3",
	"res://Audio/Music/Electroids.mp3",
	"res://Audio/Music/End of Mankind.mp3",
	"res://Audio/Music/Ephermal Reign.mp3",
	"res://Audio/Music/Incursion.mp3",
	"res://Audio/Music/Infected Euphoria.mp3",
	"res://Audio/Music/Queen of the Night.mp3",
	"res://Audio/Music/MachinimaSound.com_-_Sexergetic.mp3",
	"res://Audio/Music/Skirt Shaker.mp3",
	"res://Audio/Music/Summer Shade.mp3",
	"res://Audio/Music/They Found Us.mp3"
]

## Web builds ship 128 kbps OGG copies of the music (Audio/MusicWeb/) instead of the
## 320 kbps MP3s, to cut the download. Paths elsewhere stay the MP3 ones.
const WEB_MUSIC_DIR := "res://Audio/MusicWeb/"

func _song_path(path: String) -> String:
	if OS.has_feature("web"):
		return WEB_MUSIC_DIR + path.get_file().get_basename() + ".ogg"
	return path

func _load_song(path: String) -> AudioStream:
	var stream: AudioStream = load(_song_path(path))
	if stream is AudioStreamOggVorbis:
		stream.loop = true   # the MP3 imports loop; keep the web copies the same
	return stream

func _is_playing(path: String) -> bool:
	return player.stream != null and player.stream.resource_path == _song_path(path) and player.playing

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

func play_menu_music() -> void:
	var path := "res://Audio/Music/menu_track.mp3"

	if _is_playing(path):
		return

	player.stream = _load_song(path)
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

func play_jukebox_track(path: String) -> void:
	user_selected_track = true
	current_race_path = path

	player.stream = _load_song(path)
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

	player.stream = _load_song(current_race_path)
	player.play()
func previous_track() -> void:

	user_selected_track = true

	current_track_index -= 1

	if current_track_index < 0:
		current_track_index = race_tracks.size() - 1

	current_race_path = race_tracks[current_track_index]

	player.stream = _load_song(current_race_path)
	player.play()
