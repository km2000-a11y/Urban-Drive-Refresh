class_name EngineSound
extends Resource
## One car's engine: short loops at a few engine speeds, made by tools/engine_sounds.

@export var on: Array[AudioStreamWAV] = []         # foot down: idle, half way, near the red line
@export var on_rpm := PackedFloat32Array()
@export var off: Array[AudioStreamWAV] = []        # foot off (not on police cars)
@export var off_rpm := PackedFloat32Array()
@export var loud := 0.0                            # dB
@export var turbo := 0.0                           # how loud the whistle is
@export var diesel := false
