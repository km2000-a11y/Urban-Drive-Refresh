extends AudioStreamPlayer
## The player's car horn: hold the "horn" action to sound it. CarController adds one to
## the player's car. The sound is made in code (two notes, like a real pair of horns),
## and heavier cars sound deeper.

const RATE := 22050
const LOOP := 4410                # samples = 0.2 s, a whole number of waves of both notes
const NOTES := [400.0, 500.0]     # Hz
const LOUD_DB := -5.0
const FADE := 30.0                # per second: quick, but no click

static var _sound: AudioStreamWAV = null
var _level := 0.0


func setup(car_mass: float) -> void:
	name = "Horn"
	if _sound == null:
		_sound = _make_sound()
	stream = _sound
	pitch_scale = clampf(remap(car_mass, 1000.0, 2600.0, 1.15, 0.72), 0.65, 1.2)
	if AudioServer.get_bus_index("Engine") != -1:
		bus = "Engine"            # follows the car-sound volume slider


func _process(delta: float) -> void:
	var on := Input.is_action_pressed("horn")
	_level = move_toward(_level, 1.0 if on else 0.0, delta * FADE)
	if _level <= 0.0:
		if playing:
			stop()
		return
	volume_db = LOUD_DB + linear_to_db(_level)
	if not playing:
		play()


static func _make_sound() -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(LOOP * 2)
	for i in LOOP:
		var v := 0.0
		for f in NOTES:
			for h in range(1, 13):
				v += sin(TAU * f * h * i / RATE) / pow(h, 0.75)
		data.encode_s16(i * 2, int(tanh(v * 0.55) * 26000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = LOOP
	wav.data = data
	return wav
