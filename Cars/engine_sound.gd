class_name EngineSound
extends Resource
## One car's engine: short loops recorded at a few speeds, made by tools/engine_generator.

@export var on: Array[AudioStreamWAV] = []         # foot down, slowest first
@export var on_rpm := PackedFloat32Array()
@export var on_db := PackedFloat32Array()          # each loop is stored at full level; this puts it back
@export var off: Array[AudioStreamWAV] = []        # foot off
@export var off_rpm := PackedFloat32Array()
@export var off_db := PackedFloat32Array()
@export var turbo := 0.0                           # how loud the whistle is
@export var dump := 0.0                            # the valve that lets the boost go when you lift
@export var pops := 0.0                            # crackles in the exhaust when you lift
@export var diesel := false
@export var shared: Array[AudioStreamWAV] = []     # in shared.res only: whistle, dump valve, three pops
