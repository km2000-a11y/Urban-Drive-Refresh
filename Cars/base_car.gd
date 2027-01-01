class_name CarController
extends CharacterBody3D
var wall_recovery_timer := 0.0
var engine_type: EngineType = EngineType.V8_LUXURY
var wall_hit := false
var was_wall_blocked := false
var was_wall_touching := false
var _yaw_start := 0.0
var wall_blocked: bool = false
var launch_boost := 1.0
enum TorqueCharacter {
	HIGH_REV,
	SPORTS,
	NORMAL,
	TORQUEY,
	SUPERCHARGED,
	DIESEL,
	BIG_TURBO,      # lag, then a huge surge in the middle of every gear
	BIG_BLOCK,      # heavy and slow to wake, a big shove in the middle, breathless up top
	DIESEL_PUNCH    # one massive wave of torque from about 60 to 150 km/h
}
var body_kit := 0
var shift_timer := 0.0
var shift_delay := 0.25
var shifting := false
var mechanical := false        # player only: change gear with K and N (see MECHANICAL GEARBOX)

var torque_character_values := {
	# 4x4 SUV
	"Colossus Titan Max": TorqueCharacter.TORQUEY,
	"Colossus Behemoth": TorqueCharacter.TORQUEY,
	"Strandberg Haymaker": TorqueCharacter.TORQUEY,
	"Mir Cars Nightwolf": TorqueCharacter.DIESEL,
	"Schroder Adventurer": TorqueCharacter.DIESEL_PUNCH,
	# Classic
	"Brutus Widowmaker": TorqueCharacter.BIG_BLOCK,
	"Mir Cars Hutch": TorqueCharacter.BIG_BLOCK,
	"Eisenach Margay": TorqueCharacter.HIGH_REV,
	"Berkshire Classico": TorqueCharacter.TORQUEY,
	# Compact Cars
	"Schroder Compaque": TorqueCharacter.SPORTS,
	"Schroder Atrix Q32": TorqueCharacter.TORQUEY,
	"Strandberg Fastback": TorqueCharacter.SPORTS,
	"Kronstadt Kompressor": TorqueCharacter.SUPERCHARGED,
	"Schroder Compaque Turbodiesel": TorqueCharacter.NORMAL,
	# Executive Cars
	"Brutus Miami": TorqueCharacter.TORQUEY,
	"Zenith Centerback": TorqueCharacter.NORMAL,
	"Kuro Vault": TorqueCharacter.NORMAL,
	"Zenith Diplomat": TorqueCharacter.NORMAL,
	"Brutus Hustler": TorqueCharacter.NORMAL,
	"Hoshi Orion": TorqueCharacter.SPORTS,
	# Urban Performance
	"Zenith Trumpet": TorqueCharacter.NORMAL,
	"Mir Cars Sunstrike": TorqueCharacter.BIG_BLOCK,
	"Zenith Horizon": TorqueCharacter.HIGH_REV,
	"Strandberg Brick": TorqueCharacter.BIG_TURBO,
	"Brutus Pillager": TorqueCharacter.TORQUEY,
	"Brutus Haymaker": TorqueCharacter.BIG_BLOCK,
	# Sport Coupe
	"Eisenach Lynx": TorqueCharacter.DIESEL_PUNCH,
	"Kestrel Seabird": TorqueCharacter.HIGH_REV,
	"Kuro Serenity": TorqueCharacter.TORQUEY,
	"Kestrel Speedster": TorqueCharacter.SPORTS,
	"Berkshire Blunt": TorqueCharacter.SUPERCHARGED,
	"Berkshire Panther": TorqueCharacter.TORQUEY,
	# Sport Racing
	"Kronstadt Pillager": TorqueCharacter.TORQUEY,
	"Berkshire L6-S": TorqueCharacter.NORMAL,
	"Bartoli Cruiser": TorqueCharacter.SPORTS,
	"Kestrel Battleaxe": TorqueCharacter.HIGH_REV,
	"Brutus Swinger": TorqueCharacter.TORQUEY,
	"Brutus Supreme": TorqueCharacter.SUPERCHARGED,
	# Supercars
	"Brutus R-1Z": TorqueCharacter.SUPERCHARGED,
	"Linetti Shepherd": TorqueCharacter.HIGH_REV,
	"Linetti Firestorm": TorqueCharacter.HIGH_REV,
	"Mir Cars Raptor": TorqueCharacter.SPORTS,
	# Track Cars
	"Bartoli Track Cruiser": TorqueCharacter.HIGH_REV,
	"Mir Cars Athletic C70": TorqueCharacter.HIGH_REV,
	"Kronstadt LeMans": TorqueCharacter.HIGH_REV,
}

var stability_values := {
	# 4x4 SUV
	"Colossus Titan Max": 12.00,
	"Colossus Behemoth": 8.00,
	"Strandberg Haymaker": 3.00,
	"Mir Cars Nightwolf": 6.00,
	"Schroder Adventurer": 5.50,
	# Classic
	"Brutus Widowmaker": 3.20,
	"Mir Cars Hutch": 3.50,
	"Eisenach Margay": 2.10,
	"Berkshire Classico": 2.60,
	# Compact Cars
	"Schroder Compaque": 2.60,
	"Schroder Atrix Q32": 2.00,
	"Strandberg Fastback": 2.80,
	"Kronstadt Kompressor": 2.80,
	"Schroder Compaque Turbodiesel": 2.80,
	# Executive Cars
	"Brutus Miami": 4.50,
	"Zenith Centerback": 3.50,
	"Kuro Vault": 5.00,
	"Zenith Diplomat": 4.50,
	"Brutus Hustler": 4.00,
	"Hoshi Orion": 2.80,
	# Urban Performance
	"Zenith Trumpet": 2.60,
	"Mir Cars Sunstrike": 2.60,
	"Zenith Horizon": 0.85,
	"Strandberg Brick": 2.80,
	"Brutus Pillager": 3.60,
	"Brutus Haymaker": 2.20,
	# Sport Coupe
	"Eisenach Lynx": 3.20,
	"Kestrel Seabird": 0.15,
	"Kuro Serenity": 2.20,
	"Kestrel Speedster": 0.08,
	"Berkshire Blunt": 1.80,
	"Berkshire Panther": 3.20,
	# Sport Racing
	"Kronstadt Pillager": 2.20,
	"Berkshire L6-S": 1.80,
	"Bartoli Cruiser": 1.00,
	"Kestrel Battleaxe": 0.02,
	"Brutus Swinger": 2.20,
	"Brutus Supreme": 2.00,
	# Supercars
	"Brutus R-1Z": 0.60,
	"Mir Cars Raptor": 0.40,
	# Track Cars
	"Kronstadt LeMans": 0.60,
}
var oversteer_values := {
	# 4x4 SUV
	"Colossus Titan Max": 0.00,
	"Colossus Behemoth": 0.00,
	"Strandberg Haymaker": 3.00,
	"Mir Cars Nightwolf": 0.00,
	"Schroder Adventurer": 0.00,
	# Classic
	"Brutus Widowmaker": 7.00,
	"Mir Cars Hutch": 5.50,
	"Eisenach Margay": 3.20,
	"Berkshire Classico": 4.00,
	# Compact Cars
	"Schroder Compaque": 0.40,
	"Schroder Atrix Q32": 0.40,
	"Strandberg Fastback": 0.50,
	"Kronstadt Kompressor": 1.40,
	"Schroder Compaque Turbodiesel": 0.10,
	# Executive Cars
	"Brutus Miami": 0.25,
	"Zenith Centerback": 3.00,
	"Kuro Vault": 0.01,
	"Zenith Diplomat": 0.10,
	"Brutus Hustler": 1.50,
	"Hoshi Orion": 1.00,
	# Urban Performance
	"Zenith Trumpet": 2.40,
	"Mir Cars Sunstrike": 3.50,
	"Zenith Horizon": 2.00,
	"Strandberg Brick": 0.40,
	"Brutus Pillager": 1.00,
	"Brutus Haymaker": 2.40,
	# Sport Coupe
	"Eisenach Lynx": 2.50,
	"Kestrel Seabird": 10.00,
	"Kuro Serenity": 0.50,
	"Kestrel Speedster": 18.00,
	"Berkshire Blunt": 3.50,
	"Berkshire Panther": 2.50,
	# Sport Racing
	"Kronstadt Pillager": 3.00,
	"Berkshire L6-S": 2.00,
	"Bartoli Cruiser": 1.00,
	"Kestrel Battleaxe": 30.00,
	"Brutus Swinger": 4.50,
	"Brutus Supreme": 4.50,
	# Supercars
	"Brutus R-1Z": 6.00,
	"Linetti Shepherd": 4.00,
	"Linetti Firestorm": 6.00,
	"Mir Cars Raptor": 5.00,
	# Track Cars
	"Bartoli Track Cruiser": 2.00,
	"Mir Cars Athletic C70": 3.00,
	"Kronstadt LeMans": 3.00,
}
enum Layout {
	FFT, # Front engine, front wheel drive, transverse
	FFL, # Front engine, front wheel drive, longitudinal

	FR,   # Front engine, rear wheel drive

	FAT, # Front engine, 4WD, transverse
	FAL, # Front engine, 4WD, longitudinal

	MR,   # Mid engine, rear wheel drive
	MA,   # Mid engine, 4WD

	RR    # Rear engine, rear wheel drive
}
var stability_factor:=1.0
var grip_multiplier := 1.0   # from the Steering upgrade (see apply_stats)
const GRAVITY := 30.0
const ENGINE_BRAKE := 0.5
const DRAG := 0.035
const HARD_LIMIT_KMH := 400.0
const HARD_LIMIT := HARD_LIMIT_KMH / 3.6
var display_hp := 0.0
var display_weight := 0.0
var accel_rate :float = (
			100.0
			/ max(zero_to_hundred, 0.1)
		)
var ai_dodge_timer:=0.0
var ai_dodge_dir:=0.0
var stuck_time := 0.0
var race_finished := false
var clean_drive_timer := 0.0
var oversteer_factor := 1.0
const CLEAN_DRIVE_TIME := 15.0
var unstuck_time := 0.0
var unstucking := false
var nitro_bottles := 4
var max_nitro_bottles := 5


var drift_charge_timer := 0.0
var nitro_burn_timer := 0.0
enum EngineType {
	I4_NA,
	I4_TURBO,

	I5_TURBO,

	I6_NA,
	I6_TURBO,

	V6_NA,
	V6_SUPERCHARGED,

	V8_LUXURY,
	V8_MUSCLE,
	V8_EXOTIC,
	V8_SUPERCHARGED,

	V10_EXOTIC,
	V10_MUSCLE,

	V12_GT,
	V12_EXOTIC,

	DIESEL_I6,
	DIESEL_V6,
	DIESEL_V8
}
# Racing speeds: power fades as a car nears its top speed (air drag), so the last
# stretch takes a long clear straight, and tyres only hold so much cornering force.
# Asking for more runs the car wide and scrubs speed off, drifting included.
const POWER_FADE := [[0.55, 1.0], [0.75, 0.62], [0.85, 0.26], [0.92, 0.06], [1.0, 0.015]]
# Mid-range punch: how hard these torque characters pull, by share of max revs
# (petrol) or by km/h (diesel).
const BIG_TURBO_PULL := [[0.30, 0.45], [0.45, 0.65], [0.55, 2.10], [0.68, 2.10], [0.80, 1.00], [1.0, 0.75]]
const BIG_BLOCK_PULL := [[0.20, 0.60], [0.42, 0.80], [0.52, 1.85], [0.62, 1.85], [0.75, 0.95], [1.0, 0.65]]
const DIESEL_PUNCH_PULL := [[25.0, 0.80], [55.0, 1.30], [75.0, 2.70], [140.0, 2.70], [175.0, 1.50], [215.0, 0.85]]
const TYRE_GRIP := 38.0           # m/s2 of cornering a car with turn_speed 2.5 can hold
const GRIP_OVERSHOOT := 0.30      # how much more the tyres give when pushed far past that
const GRIP_SCRUB := 3.0           # m/s2 lost while cornering right at the limit
const SLIDE_SCRUB := 11.0         # m/s2 lost on top when asking for twice the grip
const NITRO_CHARGE_TIME := 5.0    # 5 sec drift = 1 bottle
const NITRO_ACCEL_BOOST := 1.35    # nitro adds 35% acceleration while active
const DRIFT_MIN_SPEED_KMH := 35.0
# --- STEERING (player only: the racing AI keeps its own, simpler steering) ---
# Gripping and sliding are one model. The car's path turns first, and the body follows at a
# small angle to it (the slip): the tail tracks round behind the nose at low speed and leans
# on its tyres at high speed. A drift is the same thing with a big angle.
const STEER_RATE_SLOW := 7.0          # how fast the front wheels swing over, 1/s, in town ...
const STEER_RATE_FAST := 4.2          # ... and at 220 km/h
const STEER_RETURN := 1.6             # quicker back to the middle, and for opposite lock
const STEER_CIRCLE := 3.2             # tightest circle's radius, in wheelbases: no turning on the spot
const STEER_TURN_MAX := 1.95          # rad/s, for a car with turn_speed 2.5
const STEER_OVERASK := 1.4            # full lock asks for this much of the grip at most, so it washes wide a little
const STEER_BITE := 14.0              # how quickly the path answers the front wheels
const STEER_SETTLE := 13.0            # how quickly the body settles behind it
const FRONT_WHEEL_LOCK := 0.55         # rad the front wheels are seen to turn
const BODY_ROLL_DEG := 5.0            # at the limit of grip
const TYRE_SLIP := 0.045              # rad of slip per rad/s of turning
const TYRE_SLIP_BRAKING := 0.020      # more on the brakes: the tail goes light
const TYRE_SLIP_POWER := 0.007        # more under power with rear-wheel drive, times the car's oversteer
# --- DRIFTING (player only) ---
# Steer and press the button: the tail steps out. From there steering and throttle hold the
# slide, button or not. It ends when you straighten the wheel or lift off, and opposite lock
# catches it, or swings it the other way while the button is down.
# FOR MORE OR LESS DRIFT, CHANGE THIS ONE: 1.0 = as tuned, 0.7 = tamer, 1.2 = wilder.
const DRIFT_AMOUNT := 1.0
const DRIFT_ANGLE_DEG := {"Rear wheel drive": 30.0, "Four wheel drive": 23.0, "Front wheel drive": 16.0}
const DRIFT_ANGLE_TAIL_HAPPY := 5.0   # extra degrees for the wildest cars in oversteer_values
const DRIFT_ANGLE_FAST := 0.7         # share of the angle left at 260 km/h
const DRIFT_BUILD := {"Rear wheel drive": 8.5, "Four wheel drive": 8.0, "Front wheel drive": 7.0}   # how briskly the tail moves
const DRIFT_FWD_PROVOKE := 1.3        # front-wheel drive: that much quicker off the throttle or on the brake
const DRIFT_FWD_MIN_SPEED_KMH := 50.0
const DRIFT_KEEP_SPEED_KMH := 30.0    # a drift dies out below this
const DRIFT_CATCH := 8.5              # how briskly it straightens at the end
const DRIFT_OFF_THROTTLE := 0.55      # share of the angle left off the gas: power holds the slide
const DRIFT_HOLD_ANGLE := 0.60        # share of the full angle held with the wheel straight
const DRIFT_SUSTAIN_STEER := 0.2      # steering that keeps it going without the button ...
const DRIFT_SUSTAIN_THROTTLE := 0.3   # ... together with this much gas
const DRIFT_TURN := 1.0               # cornering in a full drift, as a share of the tyres' grip
const DRIFT_TURN_NEUTRAL := 0.45      # the same with the wheel straight
const DRIFT_TURN_COUNTER := -0.15     # and on full opposite lock (runs wide)
const DRIFT_BITE := 8.0               # how quickly the path answers in a slide
const DRIFT_SCRUB := 9.0              # m/s2 lost at 45 degrees and 100 km/h: sliding is slower than gripping
const DRIFT_EXIT_PULL := 0.9          # how hard the car goes where its nose points when it grips again
const DRIFT_RESPONSE := 12.0          # how fast the slide's effects fade in and out
const DRIFT_OVER_DEG := 5.0           # below this angle the drift is over
# --- What a drift pays ---
const DRIFT_REWARD_ANGLE_DEG := 7.0   # a slide counts from this angle
const DRIFT_COMBO_STEP := 2.0         # s of sliding per extra multiplier
const DRIFT_COMBO_MAX := 5
const DRIFT_COMBO_GRACE := 1.3        # s to link the next drift before the points are banked
const WALL_HIT_SPEED_KEPT := 0.55  # head-on wall hit keeps 55% of speed
const WALL_SCRAPE_SPEED_KEPT := 0.8   # share of speed kept per SECOND of scraping
const WALL_BOUNCE_SPEED := 3.0        # m/s pushed back off a wall after a head-on hit
const WALL_PUSH_OUT_SPEED := 1.5      # m/s a car touching a wall always moves away from it
const WALL_ALIGN_RATE := 2.2          # rad/s the nose turns along a wall you're against
const WALL_OVERLAP_SLOP := 0.01       # m of wall overlap ignored (resting contact)
const RIDE_LIFT := 0.15               # m the body box is raised above the road
const RIDE_RADIUS := 0.3              # m radius of the capsule the car rides on
const NITRO_BURN_TIME := 4.0      # 1 bottle lasts 4 sec
var position_label: Label3D = null
var engine_pitch_smoothed := 1.0
var engine_volume_smoothed := -24.0
var engine_time := 0.0
var race_position: int = 1
# --- ROLE FLAGS ---
var is_ai: bool = false
# Racing AI only. Until the player has driven ai_hold_laps laps this car defends
# its place against them; ai_push (0..1) is how hard it is fighting the player
# right now (see CarAI._fight_push()), which adds this much power and top speed.
var ai_hold_laps := 0.0
var ai_push := 0.0
const AI_PUSH_ACCEL := 0.35
const AI_PUSH_TOP_SPEED := 0.10

## Spreads the overtaking over a race: the last car on the grid gives way early,
## the front one only near the end. slot 0 = front of the grid.
static func hold_laps_for(slot: int, slots: int, laps: int) -> float:
	var from_back := 1.0 - float(slot) / maxf(float(slots - 1), 1.0)
	return float(laps) * lerpf(0.18, 0.92, from_back)
var waypoint_root: Node3D = null
var waypoints: Array[Node] = []
var current_wp: int = 0
var hard_frozen := false
static var used_ai_names: Array[String] = []

func get_unique_ai_name() -> String:
	if used_ai_names.is_empty():
		used_ai_names.assign(ai_names)   # assign(): ai_names is an untyped Array

	var idx := randi() % used_ai_names.size()
	var name := used_ai_names[idx]
	used_ai_names.remove_at(idx)

	return name
var speed_samples := []
var avg_speed := 0.0
var distance_travelled:=0.0
var finished_time: int = -1
var reversing: bool = false
var reverse_speed_limit := 40.0 / 3.6  # 40 km/h in m/s
var has_turbo := false
# --- ENGINE AUDIO PROFILE VARIABLES ---
@export_category("Engine Audio Profile")
@export var audio_base_pitch: float = 1.0       # Starting pitch scale for the engine
@export var audio_pitch_range: float = 1.8      # How much the pitch climbs across RPM range
@export var audio_volume_offset: float = 0.0    # Fine-tunes individual car loudness (in dB)
	  # 0 = Normal/Standard, 1 = Deep V8/Diesel Growl, 2 = High-Rev VTEC/Exotic
@onready var front_left := $ModelRoot/WheelHolder
@onready var rear_left := $ModelRoot/WheelHolder3
var engine_type_values = {
	# 4x4 SUV
	"Colossus Titan Max": EngineType.V8_MUSCLE,
	"Colossus Behemoth": EngineType.V8_MUSCLE,
	"Strandberg Haymaker": EngineType.V8_LUXURY,
	"Mir Cars Nightwolf": EngineType.DIESEL_I6,
	"Schroder Adventurer": EngineType.DIESEL_V8,
	# Classic
	"Brutus Widowmaker": EngineType.V8_MUSCLE,
	"Mir Cars Hutch": EngineType.V8_MUSCLE,
	"Eisenach Margay": EngineType.I4_NA,
	"Berkshire Classico": EngineType.V12_GT,
	# Compact Cars
	"Schroder Compaque": EngineType.I4_TURBO,
	"Schroder Atrix Q32": EngineType.V6_NA,
	"Strandberg Fastback": EngineType.I4_TURBO,
	"Kronstadt Kompressor": EngineType.I4_TURBO,
	"Schroder Compaque Turbodiesel": EngineType.DIESEL_I6,
	# Executive Cars
	"Brutus Miami": EngineType.V8_LUXURY,
	"Zenith Centerback": EngineType.V6_NA,
	"Kuro Vault": EngineType.V8_LUXURY,
	"Zenith Diplomat": EngineType.V8_LUXURY,
	"Brutus Hustler": EngineType.V8_LUXURY,
	"Hoshi Orion": EngineType.I4_TURBO,
	# Urban Performance
	"Zenith Trumpet": EngineType.V6_NA,
	"Mir Cars Sunstrike": EngineType.V8_MUSCLE,
	"Zenith Horizon": EngineType.V6_NA,
	"Strandberg Brick": EngineType.I5_TURBO,
	"Brutus Pillager": EngineType.I6_TURBO,
	"Brutus Haymaker": EngineType.V10_MUSCLE,
	# Sport Coupe
	"Eisenach Lynx": EngineType.DIESEL_I6,
	"Kestrel Seabird": EngineType.I4_TURBO,
	"Kuro Serenity": EngineType.V8_LUXURY,
	"Kestrel Speedster": EngineType.V8_MUSCLE,
	"Berkshire Blunt": EngineType.V8_SUPERCHARGED,
	"Berkshire Panther": EngineType.V8_LUXURY,
	# Sport Racing
	"Kronstadt Pillager": EngineType.V8_SUPERCHARGED,
	"Berkshire L6-S": EngineType.I6_TURBO,
	"Bartoli Cruiser": EngineType.V8_EXOTIC,
	"Kestrel Battleaxe": EngineType.I6_NA,
	"Brutus Swinger": EngineType.V8_MUSCLE,
	"Brutus Supreme": EngineType.V8_SUPERCHARGED,
	# Supercars
	"Brutus R-1Z": EngineType.V8_SUPERCHARGED,
	"Linetti Shepherd": EngineType.V10_EXOTIC,
	"Linetti Firestorm": EngineType.V12_EXOTIC,
	"Mir Cars Raptor": EngineType.V8_SUPERCHARGED,
	# Track Cars
	"Bartoli Track Cruiser": EngineType.V12_EXOTIC,
	"Mir Cars Athletic C70": EngineType.V12_EXOTIC,
	"Kronstadt LeMans": EngineType.V12_EXOTIC,
}

var wheelbase := 2.5
@export var sync_velocity: Vector3
@export var sync_transform: Transform3D
# --- AUDIO NODES ---
@onready var RevPlayer = $RevPlayer
@onready var BrakePlayer = $BrakePlayer
@onready var CrashPlayer = $CrashPlayer
@onready var SkidPlayer = $SkidPlayer
var TurboPlayer: AudioStreamPlayer


# --- SFX PRELOADS ---
const PETROL_AUDIO = preload("res://Audio/SFX/petrol.mp3")
const DIESEL_AUDIO = preload("res://Audio/SFX/diesel.mp3")
const TURBO_AUDIO = preload("res://Audio/SFX/turbo.mp3")
const CRASH_AUDIO = preload("res://Audio/SFX/crash.mp3")

# Assign preloads to streams automatically
var petrol_stream: AudioStream = PETROL_AUDIO
var diesel_stream: AudioStream = DIESEL_AUDIO
var turbo_stream: AudioStream = TURBO_AUDIO
var crash_stream: AudioStream = CRASH_AUDIO


# --- AI INPUT ---
var ai_throttle: float = 0.0
var ai: CarAI = null   # driver AI component (see car_ai.gd)
var ai_brake: float = 0.0
var ai_steer: float = 0.0
static var ai_names := [
	"David", "Takashi", "Ricco", "Chris", "Petar", "Nina",
	"Steve", "Linus", "Jesse", "Dimitri", "Mirko","Jared","Kyle","Victor","Vincent",
	"Abdullah", "Will", "Jimmy M.", "Gandi", "Tiffany", "Hoff", "Jake", "Britney","Laura","Francesca","Looping","Alex","Math","Sam","Gordon"
]

# --- PLAYER INPUT ---
var throttle_input: float = 0.0
var brake_input: float = 0.0
var steer_input: float = 0.0
# --- CAR STATS ---
var mass := 1200.0
var zero_to_hundred := 7.0
var top_speed_kmh := 200.0
var top_speed := 60.0
var turn_speed := 2.5
var brake_strength := 20.0
var lateral_friction := 1.8
var driver_name: String = "Unknown"
var car_name: String = ""
var has_supercharger :=false



var layout_values := {
	# 4x4 SUV
	"Colossus Titan Max": Layout.FAL,
	"Colossus Behemoth": Layout.FAL,
	"Strandberg Haymaker": Layout.FAT,
	"Mir Cars Nightwolf": Layout.FAL,
	"Schroder Adventurer": Layout.FAL,
	# Classic
	"Brutus Widowmaker": Layout.FR,
	"Mir Cars Hutch": Layout.FR,
	"Eisenach Margay": Layout.FR,
	"Berkshire Classico": Layout.FR,
	# Compact Cars
	"Schroder Compaque": Layout.FAT,
	"Schroder Atrix Q32": Layout.FAT,
	"Strandberg Fastback": Layout.FFT,
	"Kronstadt Kompressor": Layout.FR,
	"Schroder Compaque Turbodiesel": Layout.FFT,
	# Executive Cars
	"Brutus Miami": Layout.FFL,
	"Zenith Centerback": Layout.FFL,
	"Kuro Vault": Layout.FFL,
	"Zenith Diplomat": Layout.FFL,
	"Brutus Hustler": Layout.FR,
	"Hoshi Orion": Layout.FAL,
	# Urban Performance
	"Zenith Trumpet": Layout.FR,
	"Mir Cars Sunstrike": Layout.FR,
	"Zenith Horizon": Layout.FR,
	"Strandberg Brick": Layout.FFT,
	"Brutus Pillager": Layout.FAT,
	"Brutus Haymaker": Layout.FR,
	# Sport Coupe
	"Eisenach Lynx": Layout.FR,
	"Kestrel Seabird": Layout.RR,
	"Kuro Serenity": Layout.FR,
	"Kestrel Speedster": Layout.FR,
	"Berkshire Blunt": Layout.FR,
	"Berkshire Panther": Layout.FR,
	# Sport Racing
	"Kronstadt Pillager": Layout.FR,
	"Berkshire L6-S": Layout.FR,
	"Bartoli Cruiser": Layout.FR,
	"Kestrel Battleaxe": Layout.FR,
	"Brutus Swinger": Layout.FR,
	"Brutus Supreme": Layout.FR,
	# Supercars
	"Brutus R-1Z": Layout.FR,
	"Linetti Shepherd": Layout.MR,
	"Linetti Firestorm": Layout.MR,
	"Mir Cars Raptor": Layout.MR,
	# Track Cars
	"Bartoli Track Cruiser": Layout.MR,
	"Mir Cars Athletic C70": Layout.MR,
	"Kronstadt LeMans": Layout.MR,
}

var transmission := "Front wheel drive" # "Front wheel drive", "Rear wheel drive", "Four wheel drive"
var is_diesel := false
# Overpowered front-wheel drive (0 = off; set by the car's own script).
var fwd_wheelspin := 0.0      # how badly the front tyres spin under power, 0..1
var torque_steer := 0.0       # how hard the wheel is wrenched aside, rad/s at worst
var wheelspin := 0.0          # live: 0 = hooked up, 1 = tyres on fire
var _torque_steer_time := 0.0
var _road_rpm := -1.0         # rpm without the wheelspin flare, for the gearbox
const WHEELSPIN_END_KMH := 95.0
const WHEELSPIN_ACCEL_LOSS := 0.60
# Black exhaust smoke on diesels.
var soot_level := 0.6         # 0..1, how thick this car's soot is
var _soot: GPUParticles3D = null
var _tyre_smoke: GPUParticles3D = null
var _soot_puff := 0.0
var _soot_last_accel := 0.0
var _soot_last_gear := 1
var _soot_ref_speed := 0.0
var nitro_time: float = 0.0
var nitro_cooldown: float = 0.0
var nitro_active: bool = false
var ai_dodge_bias: float = 1.0

var horsepower := 150.0
var max_rpm := 6500.0
var idle_rpm := 900.0
var rpm := 900.0
var torque := 0.0

var gear_count := 6
var gear_ratios := [3.5, 2.1, 1.5, 1.2, 1.0, 0.82]
var current_speed: float = 0.0
var current_gear := 1
var shift_up_rpm := 6200
var shift_down_rpm := 2000
var total_race_time: int = 0
var race_time_sec: float = 0.0
var traffic_dodge := 0.0
var traffic_detect_distance := 30.0


var acceleration_calc := 0.0
var steering := 0.0

var drifting := false
var drift_factor := 0.0
var slip_angle := 0.0          # rad, nose left of travel is positive (the chase camera uses it)
var _path_rate := 0.0          # rad/s the car's path turns, left positive (player)
var _slip_rate := 0.0          # rad/s the body swings against it
var _drift_on := false         # sliding on purpose right now
var _rear_axle := 0.5          # m from the middle of the car to its back wheels
var _axle_gap := 1.0           # m between the axles, as modelled
var _front_wheels: Array = []  # [node, its transform with the wheels straight]
var _drift_side := 1.0         # +1 = drifting left, -1 = right
# Drift points, shown by UI/race_overlay.gd.
var drift_points := 0.0
var drift_multiplier := 1
var drift_banked := 0          # points of the last finished run
var drift_result_time := 0.0   # s the last result stays on screen
var drift_lost := false        # the last run ended in a wall
var _combo_time := 0.0
var _combo_grace := 0.0
var _drift_smoke: GPUParticles3D = null
var boost := false
var nitro_top_speed_multiplier := 1.07

var performance_points := 0
var debug_enabled := true
var handling_type := "balanced"

var controls_enabled: bool = true

@export var spawn_yaw_deg: float = 0.0

@onready var car_model := $ModelRoot
@onready var forward_ref := $ForwardRef
@onready var nitro := $Exhaust/GPUParticles3D

# --- OVERTAKING ---
var ai_overtake_offset: float = 0.0
var ai_overtake_side: float = 0.0 # -1 left, +1 right

func apply_stats() -> void:
	var lateral_friction_stock := lateral_friction
	# --- RESET TO RAW STOCK DEFAULTS FIRST ---
	# (Ensure you store or reference raw base values if needed, or rely on inspector values)
	
	# --- CHECK IF WE SHOULD APPLY UPGRADES ---
	# If we are in the Dealership, DO NOT apply upgrades. Use pristine stock values.
	if Cars.dealership_mode:
		# Keep original stock inspector values
		pass
	elif GameMode.game_mode == "Club Cups" and Cars.upgrades.has(car_name):
		Cars.load_upgrades()
		var u = Cars.upgrades[car_name]

		# Weight Reduction → improves acceleration + top speed slightly
		if u["weight"] > 0:
			var w = u["weight"]
			mass *= (1.0 - 0.05 * w)              # lighter car
			zero_to_hundred *= (1.0 - 0.04 * w)     # faster 0–100
			
		# Engine Tune → improves HP + top speed
		if u["engine"] > 0:
			var e = u["engine"]
			horsepower *= (1.0 + 0.06 * e)          # more HP
			top_speed_kmh *= (1.0 + 0.03 * e)       # bigger top speed gain

		# Steering Upgrade → improves handling only
		if u["steering"] > 0:
			var s = u["steering"]
			turn_speed *= (1.0 + 0.08 * s)
			lateral_friction *= (1.0 + 0.05 * s)

		# Brake Upgrade → improves braking only
		if u["brakes"] > 0:
			var b = u["brakes"]
			brake_strength *= (1.0 + 0.10 * b)

	# Grip from upgrades, kept as a multiplier because _drive() resets
	# lateral_friction to its base value every frame.
	grip_multiplier = lateral_friction / maxf(lateral_friction_stock, 0.01)

	# --- ORIGINAL STATS CALC ---
	acceleration_calc = pow(27.78 / zero_to_hundred, 0.875) * 2.8
	torque = (horsepower * 5252.0) / max_rpm



	top_speed = top_speed_kmh / 3.6

	performance_points = round(
		(top_speed_kmh * 1.5)
		+ (100.0 / zero_to_hundred)
		+ ((horsepower / mass) * 700.0)
	)
## Reads a table of [x, value] points, blending between them.
static func _on_curve(points: Array, x: float) -> float:
	for i in range(1, points.size()):
		if x <= points[i][0]:
			var a: Array = points[i - 1]
			var b: Array = points[i]
			return lerpf(a[1], b[1], clampf((x - a[0]) / (b[0] - a[0]), 0.0, 1.0))
	return points[-1][1]


## Share of full power left at this share of the car's top speed.
static func power_left(ratio: float) -> float:
	return _on_curve(POWER_FADE, ratio)


## Most cornering force (m/s2) the tyres hold. The racing AI plans its corners with it too.
func corner_grip() -> float:
	return TYRE_GRIP * grip_multiplier * clampf(turn_speed / 2.5, 0.80, 1.12)


## Speed lost (m/s2) to a turn that asks for `grip_load` times the grip there is.
func _corner_scrub(grip_load: float) -> float:
	return GRIP_SCRUB * minf(grip_load * grip_load, 1.0) + SLIDE_SCRUB * clampf(grip_load - 1.0, 0.0, 1.0)


func apply_handling_profile() -> void:
	match handling_type:
		"light_sport":
			turn_speed *= 1.25
			lateral_friction *= 1.15
			brake_strength *= 1.1
			mass *= 0.95
		"heavy_muscle":
			turn_speed *= 0.75
			lateral_friction *= 0.85
			brake_strength *= 0.9
			mass *= 1.15
		"luxury_boat":
			turn_speed *= 0.65
			lateral_friction *= 0.8
			brake_strength *= 0.85
			mass *= 1.2
		"awd_grip":
			turn_speed *= 1.05
			lateral_friction *= 1.2
			brake_strength *= 1.1
		"fwd_hot_hatch":
			turn_speed *= 1.15
			lateral_friction *= 1.05
		"supercar":
			turn_speed *= 1.2
			lateral_friction *= 1.3
			brake_strength *= 1.25
			mass *= 0.9
		"balanced":
			pass
var generator_playback: AudioStreamGeneratorPlayback = null
var procedural_generator: AudioStreamGenerator = null
var phase: float = 0.0
# Change this at the top if your old RevPlayer was a node variable, 
# we will now override it safely as a standard AudioStreamPlayer object:

func _ready() -> void:
	var bus_index := AudioServer.get_bus_index("Engine")

	if bus_index != -1:
		RevPlayer.bus = "Engine"
	# Add this so cars don't block each other via Godot's rigid physics walls
	# --- CAR-TO-CAR COLLISION EXCEPTION ---
	# Automatically tell Godot's physics engine to ignore default solid-wall blocking 
	# between all CarControllers so our custom script can handle the speed math instead
	apply_material_recursive($ModelRoot/Body)
	if Modes.mode != "Cop Chase":

		var root := get_tree().current_scene

		if root:
			_find_and_add_car_exceptions(root)
	wheelbase = front_left.global_position.distance_to(
	rear_left.global_position
)
	oversteer_factor = oversteer_values.get(
		car_name,
		1.0
	)
	# SUVs
	
	# --- REV PLAYER SETUP ---
	# --- REV PLAYER SETUP ---
	if RevPlayer:
		# Choose the correct bus for this car's engine type.
		# Set the engine recording.
		RevPlayer.stream = diesel_stream if is_diesel else petrol_stream

		# Start the engine.
		RevPlayer.play()

	# --- TURBO PLAYER SETUP ---
	if turbo_stream:
		TurboPlayer = AudioStreamPlayer.new()
		TurboPlayer.name = "TurboPlayer"
		TurboPlayer.stream = turbo_stream
		TurboPlayer.bus = "Master"
		add_child(TurboPlayer)

	# --- CRASH SETUP ---
	if crash_stream and CrashPlayer: 
		CrashPlayer.stream = crash_stream

	apply_stats()
	apply_handling_profile()

	nitro.hide()
	floor_stop_on_slope = false
	_round_collision_bottom()

	if is_ai:
		if used_ai_names.is_empty():
			used_ai_names = ai_names.duplicate()
		var idx := randi() % used_ai_names.size()
		driver_name = used_ai_names[idx]
		used_ai_names.remove_at(idx)
	else:
		driver_name = "Player"
		# The player doesn't get a floating position label (AI cars create
		# theirs lazily in ensure_position_label()).
				
# --- BULLETPROOF RESTART HANDLER ---
func _on_rev_finished() -> void:
	if RevPlayer and RevPlayer.stream:
		RevPlayer.play()	
## Too much power for the front tyres: they spin, and the wheel gets wrenched
## left and right while they do. Lift off or counter-steer to keep it straight.
func _update_wheelspin(delta: float, accel: float, speed_kmh: float) -> void:
	var target := 0.0
	var power := clampf((accel - 0.35) / 0.65, 0.0, 1.0)
	if is_on_floor() and not reversing and not shifting:
		var fade := clampf((WHEELSPIN_END_KMH - speed_kmh) / 70.0, 0.0, 1.0)
		# Cornering unloads the inside tyre, so it lights up again at higher speeds.
		if speed_kmh < 140.0:
			fade = maxf(fade, absf(steering) * 0.45)
		target = fwd_wheelspin * power * fade
	# AI drivers know their car: less spin and less fight, so they stay on the road.
	var pull := torque_steer
	if is_ai:
		target *= 0.5
		pull *= 0.3
	wheelspin = move_toward(wheelspin, target, delta * (5.0 if target > wheelspin else 3.0))

	if speed_kmh < 3.0 or reversing or not is_on_floor():
		return
	_torque_steer_time += delta
	var t := _torque_steer_time
	var tug := (sin(t * 2.3) + 0.6 * sin(t * 5.1 + 1.3)) / 1.6
	tug = clampf(tug + steering * 0.4, -1.0, 1.0)
	var grip_fade := clampf((170.0 - speed_kmh) / 110.0, 0.0, 1.0)
	rotation.y += tug * pull * power * grip_fade * (0.55 + 0.45 * wheelspin) * delta

static var _puff_texture: GradientTexture2D = null

## A smoke emitter that leaves its puffs behind in the world.
func _make_smoke(color: Color, amount: int, life: float, puff_size: float, spread_box: Vector3) -> GPUParticles3D:
	if _puff_texture == null:
		var fall := Gradient.new()
		fall.set_color(0, Color.WHITE)
		fall.set_color(1, Color(1, 1, 1, 0))
		_puff_texture = GradientTexture2D.new()
		_puff_texture.gradient = fall
		_puff_texture.fill = GradientTexture2D.FILL_RADIAL
		_puff_texture.fill_from = Vector2(0.5, 0.5)
		_puff_texture.fill_to = Vector2(0.5, 0.0)
		_puff_texture.width = 64
		_puff_texture.height = 64
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = _puff_texture
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * puff_size
	quad.material = mat
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.3))
	grow.add_point(Vector2(1.0, 1.0))
	var grow_tex := CurveTexture.new()
	grow_tex.curve = grow
	var fade := Gradient.new()
	fade.set_color(0, color)
	fade.set_color(1, Color(color.r, color.g, color.b, 0.0))
	var fade_tex := GradientTexture1D.new()
	fade_tex.gradient = fade
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = spread_box
	pm.direction = Vector3(0.0, 0.35, 1.0)
	pm.spread = 18.0
	pm.initial_velocity_min = 0.6
	pm.initial_velocity_max = 1.8
	pm.gravity = Vector3(0.0, 0.7, 0.0)
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	pm.scale_curve = grow_tex
	pm.color_ramp = fade_tex
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.local_coords = false
	p.process_material = pm
	p.draw_pass_1 = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-6, -3, -6), Vector3(12, 8, 80))
	p.emitting = false
	return p

func _setup_smoke() -> void:
	# Most diesels are only marked by the engine sound picked in their scene.
	if is_diesel or (RevPlayer and RevPlayer.stream == DIESEL_AUDIO):
		_soot = _make_smoke(Color(0.02, 0.02, 0.02, 0.85), 56, 1.2, 0.55, Vector3(0.04, 0.02, 0.02))
		$Exhaust.add_child(_soot)
		_soot.position = nitro.position
	if fwd_wheelspin > 0.0:
		_tyre_smoke = _make_smoke(Color(0.85, 0.85, 0.87, 0.45), 32, 0.8, 0.5, Vector3(0.3, 0.02, 0.05))
		add_child(_tyre_smoke)
		# Between the front wheels, at the road.
		var front := Vector3(0.0, 0.0, INF)
		for holder in $ModelRoot.get_children():
			if holder.name.begins_with("WheelHolder") and holder.get_child_count() > 0:
				var at: Vector3 = to_local((holder.get_child(0) as Node3D).global_position)
				if at.z < front.z:
					front = at
		if front.z < INF:
			_tyre_smoke.position = Vector3(0.0, front.y - 0.08, front.z + 0.1)

func _setup_drift_smoke() -> void:
	_drift_smoke = _make_smoke(Color(0.88, 0.88, 0.9, 0.5), 48, 1.1, 0.95, Vector3(0.75, 0.02, 0.1))
	add_child(_drift_smoke)
	# Between the back wheels, at the road.
	var rear := Vector3(0.0, 0.0, -INF)
	for holder in $ModelRoot.get_children():
		if holder.name.begins_with("WheelHolder") and holder.get_child_count() > 0:
			var at: Vector3 = to_local((holder.get_child(0) as Node3D).global_position)
			if at.z > rear.z:
				rear = at
	if rear.z > -INF:
		_drift_smoke.position = Vector3(0.0, rear.y - 0.08, rear.z)

## Soot comes when a diesel gets more fuel than air: flooring it, pulling away
## and picking up after a gear change. Holding full throttle at speed burns clean.
func _update_smoke(delta: float, accel: float) -> void:
	if _tyre_smoke:
		_tyre_smoke.emitting = wheelspin > 0.3
	if _drift_smoke:
		_drift_smoke.emitting = drifting and absf(slip_angle) > 0.12
	if _soot == null:
		return
	if accel > 0.5 and _soot_last_accel <= 0.5:
		_soot_puff = 1.0
	elif accel > 0.5 and current_gear != _soot_last_gear:
		_soot_puff = maxf(_soot_puff, 0.8)
	_soot_last_accel = accel
	_soot_last_gear = current_gear
	_soot_puff = maxf(_soot_puff - delta * 1.1, 0.0)
	var haze := 0.0
	if accel > 0.5:
		haze = wheelspin if current_speed > 60.0 else maxf(0.55, wheelspin)
	var thick := maxf(_soot_puff, haze) * soot_level
	_soot.emitting = accel > 0.5 and thick > 0.02
	if _soot.emitting:
		_soot.amount_ratio = clampf(thick, 0.05, 1.0)

# =========================================================
# MECHANICAL GEARBOX
# K changes up, N changes down. The first press takes over from the automatic for this
# race; the pause menu makes it the standard. Every gear has its own reach: hold one too
# long and the engine hits the limiter, change up too early and it bogs down.
# =========================================================
const LIMITER_FADE := 0.04           # share of the revs over which the limiter bites
const LUGGING_REVS := 0.38           # below this share of the revs a high gear pulls poorly
const LUGGING_PULL := 0.40
const OVERREV_ALLOWED := 1.03        # a change down that would rev past this is refused
const MECHANICAL_SHIFT_TIME := 0.16  # s without drive during a change

func _read_gear_keys() -> void:
	var step := int(Input.is_action_just_pressed("gear_up")) - int(Input.is_action_just_pressed("gear_down"))
	if step == 0:
		return
	mechanical = true
	if reversing or shifting:
		return
	var wanted := clampi(current_gear + step, 1, gear_count)
	if wanted == current_gear or (step < 0 and _gear_revs(current_speed, wanted) > OVERREV_ALLOWED):
		return
	current_gear = wanted
	shifting = true
	shift_timer = MECHANICAL_SHIFT_TIME


## Engine revs at this speed in this gear, as a share of the maximum. The ratios are stretched
## where needed so that top gear reaches the car's top speed.
func _gear_revs(speed_kmh: float, gear: int) -> float:
	var top_ratio: float = gear_ratios[mini(gear_count, gear_ratios.size()) - 1]
	var stretch := maxf(1.0, top_speed_kmh * 1.05 * top_ratio * 35.0 / max_rpm)
	return speed_kmh * float(gear_ratios[clampi(gear - 1, 0, gear_ratios.size() - 1)]) * 35.0 / stretch / max_rpm


## Share of the engine's push that reaches the road in the gear you picked.
func _gear_pull(speed_kmh: float) -> float:
	if not mechanical or reversing:
		return 1.0
	var revs := _gear_revs(speed_kmh, current_gear)
	if current_gear < gear_count and revs > 1.0 - LIMITER_FADE:
		return clampf((1.0 - revs) / LIMITER_FADE, 0.0, 1.0)
	if current_gear > 1 and revs < LUGGING_REVS:
		return lerpf(LUGGING_PULL, 1.0, revs / LUGGING_REVS)
	return 1.0


func update_gears(speed_kmh: float) -> void:

	if mechanical:
		if not reversing and speed_kmh < 3.0:
			current_gear = 1               # standing still: ready to pull away
		current_gear = clampi(current_gear, 1, gear_count)
		return

	if shifting:
		return

	if rpm > shift_up_rpm and current_gear < gear_count:

		shifting = true
		shift_timer = shift_delay

		current_gear += 1
		rpm *= 0.60

	elif rpm < shift_down_rpm and current_gear > 1:

		shifting = true
		shift_timer = shift_delay

		# Nearly stopped: straight into first instead of one slow change after another.
		current_gear = 1 if speed_kmh < 15.0 else current_gear - 1
		rpm *= 1.30

	current_gear = clamp(current_gear, 1, gear_count)
var _spawn_init_done := false

func _physics_process(delta: float) -> void:
	# Car scripts override _ready() without calling super._ready(), so the base
	# _ready() never runs. Do the one bit of setup the race needs here.
	if not _spawn_init_done:
		_spawn_init_done = true
		if nitro:
			nitro.hide()
		# Race cars were never added to the "cars" group (only police were), so the
		# AI's car-ahead check, the finish freeze and the mini-map couldn't see them.
		if not is_in_group("cars"):
			add_to_group("cars")
		# Engine sound on its own bus so it has its own volume slider.
		if RevPlayer and AudioServer.get_bus_index("Engine") != -1:
			RevPlayer.bus = "Engine"
		_setup_smoke()
		if not is_ai:
			_find_axles()
			mechanical = SpeedSettings.MECHANICAL
			Global.mechanical = mechanical
		if not is_ai and is_multiplayer_authority():
			_setup_drift_smoke()
			var horn: Node = preload("res://Cars/horn.gd").new()
			horn.call("setup", mass)
			add_child(horn)
	if shift_timer > 0.0:
		shift_timer -= delta

	if shift_timer <= 0.0:
		shifting = false
	if not waypoints.is_empty():
		_update_race_progress()
	if is_ai:
		update_position_label()
	if race_finished:
		wheelspin = 0.0
		_stop_drift()
		_update_smoke(delta, 0.0)

	# Disable throttle but allow natural rolling
		throttle_input = 0.0
		brake_input = 0.0

		var flat := Vector3(
			velocity.x,
			0.0,
			velocity.z
		)

		var speed_kmh := flat.length() * 3.6

		var finish_drag := 0.15

		if speed_kmh < 120.0:
			finish_drag = 0.35

		if speed_kmh < 60.0:
			finish_drag = 0.75

		flat = flat.move_toward(
			Vector3.ZERO,
			finish_drag * delta * speed_kmh
		)

		velocity.x = flat.x
		velocity.z = flat.z
		if not is_on_floor():              # crossed the line in the air
			velocity.y -= GRAVITY * delta
		_tilt_on_ramp(delta)

		move_and_slide()

		if flat.length() < 1.0:
			velocity = Vector3.ZERO

		return
	if is_multiplayer_authority():
		sync_velocity = velocity
		sync_transform = global_transform
	if not is_multiplayer_authority():
		velocity = sync_velocity
		global_transform = sync_transform
		# The other player's throttle isn't sent, so go by whether they speed up.
		_soot_ref_speed = lerpf(_soot_ref_speed, velocity.length(), clampf(delta * 4.0, 0.0, 1.0))
		_update_smoke(delta, 1.0 if velocity.length() > _soot_ref_speed + 0.4 else 0.0)
		return
	speed_samples.append(current_speed)
	if speed_samples.size() > 60: # last 1 second
		speed_samples.pop_front()

	var sum := 0.0
	for s in speed_samples:
		sum += s
	avg_speed = sum / speed_samples.size()

	if not controls_enabled:
		_stop_drift()
		throttle_input = 0.0
		brake_input = 0.0

		var fake_throttle := 0.0

		if not is_ai:
			fake_throttle = Input.get_action_strength("accelerate")

		if fake_throttle > 0.05:
			rpm = lerp(
				rpm,
				idle_rpm + 5000.0 * fake_throttle,
				delta * 8.0
			)

			if rpm > 5000.0:
				launch_boost = 1.25
			elif rpm > 3500.0:
				launch_boost = 1.10
			else:
				launch_boost = 1.0
		else:
			rpm = lerp(
				rpm,
				idle_rpm,
				delta * 6.0
			)

			launch_boost = 1.0

		_update_smoke(delta, fake_throttle)

		if not is_ai:
			Global.speed = 0
			Global.gear = 1
			Global.speed_unit = SpeedSettings.get_unit_label()
			Global.tachometer = rpm
			Global.nitro_bottles = nitro_bottles
			Global.nitro_active = false

		if not is_on_floor():
			velocity.y -= GRAVITY * delta

		move_and_slide()
		velocity.y = -0.01
		return
	# Heading before this frame's steering/spin; _keep_out_of_walls() reverts
	# to it if turning would swing the car's body into a wall.
	_yaw_start = rotation.y
	# Spin from being hit (police PIT manoeuvres, see apply_impact()).
	if absf(impact_spin) > 0.01:
		rotate_y(impact_spin * delta)
		impact_spin = move_toward(impact_spin, 0.0, IMPACT_SPIN_DECAY * delta)
	else:
		impact_spin = 0.0

	# --- UPDATE WAYPOINT FIRST ---
	update_waypoint()
	# Smooth the distance to prevent jitter


	if is_ai:
		_update_ai_inputs(delta)
		throttle_input = ai_throttle
		brake_input = ai_brake
		steer_input = ai_steer
	else:
		throttle_input = Input.get_action_strength("accelerate")
		brake_input = Input.get_action_strength("brake")
		steer_input = Input.get_action_strength("turn_left") - Input.get_action_strength("turn_right")
	# --- REVERSE TOGGLE ---
		if not is_ai:
			if Input.is_action_just_pressed("reverse"):
				reversing = not reversing
				if reversing:
					current_gear = -1
				else:
					current_gear = 1
			_read_gear_keys()
			# Holding brake at a standstill also reverses (R still works).
			_handle_brake_to_reverse(delta)
			if auto_reverse:
				var held_throttle := throttle_input
				throttle_input = brake_input
				brake_input = held_throttle

	if airborne:
		throttle_input = 0.0               # the wheels have nothing to push against
		brake_input = 0.0
		steer_input *= AIR_STEER
	_drive(delta, throttle_input, brake_input, steer_input)
	# Accumulate in float seconds: int(delta * 1000) dropped ~0.29 ms per tick (about 2%).
	race_time_sec += delta
	total_race_time = int(race_time_sec * 1000.0)
	
	if hard_frozen:
		velocity = Vector3.ZERO
		return
	# Track distance travelled
	distance_travelled += velocity.length() * delta







## May the player start (or keep) a drift right now?
func _can_drift(steer: float) -> bool:
	if reversing or velocity.dot(-transform.basis.z) <= 0.0:
		return false
	if drifting:
		return current_speed > DRIFT_KEEP_SPEED_KMH
	var least := DRIFT_FWD_MIN_SPEED_KMH if transmission == "Front wheel drive" else DRIFT_MIN_SPEED_KMH
	return current_speed > least and absf(steer) > 0.2


## The biggest angle (rad) this car slides at.
func drift_angle_max() -> float:
	var wild: float = clampf(oversteer_values.get(car_name, 1.0) / 10.0, 0.0, 1.0)
	return deg_to_rad(DRIFT_ANGLE_DEG.get(transmission, 33.0) + DRIFT_ANGLE_TAIL_HAPPY * wild) * DRIFT_AMOUNT


## One tick of the player's steering, gripping or sliding: turns the car's path and swings the
## body to its angle across it.
func _steer_car(delta: float, accel: float, brake: float, speed_kmh: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	var speed := flat.length()
	var nose := -transform.basis.z
	nose.y = 0.0
	nose = nose.normalized()
	var rolling := flat.dot(nose)
	var circle := STEER_CIRCLE * _axle_gap * clampf(2.5 / turn_speed, 0.8, 1.3)
	if rolling < 1.0 or absf(rolling) < speed * 0.2:
		# Creeping, reversing, or knocked sideways: the car simply rolls along its wheels,
		# so backing up with the wheel to the left swings the nose to the right.
		var creep := clampf(steering * rolling / circle, -1.3, 1.3) * delta
		var right := transform.basis.x.normalized()
		var side := flat.dot(right) * exp(-8.0 * delta)
		rotate_y(creep)
		var rolled := -transform.basis.z.normalized() * rolling + transform.basis.x.normalized() * side
		velocity = Vector3(rolled.x, velocity.y, rolled.z)
		_path_rate = clampf(steering * maxf(rolling, 0.0) / circle, -1.3, 1.3)
		_slip_rate = 0.0
		slip_angle = move_toward(slip_angle, 0.0, delta * 2.0)
		return
	var slip := flat.signed_angle_to(nose, Vector3.UP)
	var grip := corner_grip()
	var turn_max := STEER_TURN_MAX * clampf(turn_speed / 2.5, 0.75, 1.25)

	# --- What the front wheels ask for, and what the tyres give ---
	var agility := clampf(2.7 / wheelbase, 0.75, 1.40) * lerpf(1.0, 0.45, clampf(speed_kmh / 250.0, 0.0, 1.0))
	if nitro_active:
		agility *= 0.8
	if car_name == "Kestrel Seabird":
		agility *= 1.4
	agility *= 1.0 - 0.45 * wheelspin          # spinning front tyres can't steer
	var ask := steering * minf(turn_speed * agility, minf(speed / circle, turn_max))
	var grip_load := minf(absf(ask) * speed / grip, STEER_OVERASK)
	var turn := signf(ask) * minf(absf(ask), grip / speed * grip_load)
	if grip_load > 1.0:
		turn = signf(ask) * grip / speed * (1.0 + GRIP_OVERSHOOT * (1.0 - 1.0 / grip_load))

	var path_target := turn
	var path_bite := STEER_BITE
	var slip_target := 0.0
	var settle := STEER_SETTLE
	var scrub := _corner_scrub(grip_load)
	if _drift_on:
		# u: 1 = steering into the drift, -1 = full opposite lock.
		var u := steering * _drift_side
		if u < -0.3 and slip * _drift_side < deg_to_rad(8.0):
			_drift_side = -_drift_side         # swung right through: now drifting the other way
			u = -u
		var hold := lerpf(DRIFT_HOLD_ANGLE, 1.0, u) if u >= 0.0 else lerpf(DRIFT_HOLD_ANGLE, -0.2, -u)
		var arc := lerpf(DRIFT_TURN_NEUTRAL, DRIFT_TURN, u) if u >= 0.0 else lerpf(DRIFT_TURN_NEUTRAL, DRIFT_TURN_COUNTER, -u)
		settle = DRIFT_BUILD.get(transmission, 8.0)
		if transmission == "Front wheel drive":
			if accel < 0.3 or brake > 0.1:
				settle *= DRIFT_FWD_PROVOKE    # lift off or dab the brake to throw the tail out
			else:
				hold *= 0.85                   # the driven front wheels pull it straight
		else:
			hold *= lerpf(DRIFT_OFF_THROTTLE, 1.0, clampf(accel, 0.0, 1.0))
		hold *= lerpf(1.0, DRIFT_ANGLE_FAST, clampf((speed_kmh - 140.0) / 120.0, 0.0, 1.0))
		path_target = _drift_side * arc * minf(grip / speed, turn_max)
		path_bite = DRIFT_BITE
		slip_target = _drift_side * hold * drift_angle_max()
		scrub = DRIFT_SCRUB * sqrt(absf(slip) / deg_to_rad(45.0)) * (0.4 + speed / 46.0)
	else:
		var tyres := TYRE_SLIP + TYRE_SLIP_BRAKING * brake
		if transmission == "Rear wheel drive":
			tyres += TYRE_SLIP_POWER * accel * minf(oversteer_factor, 5.0)
		if car_name == "Kestrel Speedster":
			tyres *= 1.4
		slip_target = _path_rate * (tyres - _rear_axle / speed)
		if drifting:
			settle = DRIFT_CATCH
		# Whatever knocked it out of line, the car goes back to where its nose points.
		path_target += clampf((slip - slip_target) * 2.0, -1.0, 1.0) * minf(grip / speed, turn_max) * DRIFT_EXIT_PULL

	_path_rate += (path_target - _path_rate) * (1.0 - exp(-path_bite * delta))
	# Heads for its angle without overshooting it.
	_slip_rate += ((slip_target - slip) * settle * settle - 2.0 * settle * _slip_rate) * delta
	flat = flat.rotated(Vector3.UP, _path_rate * delta).move_toward(Vector3.ZERO, scrub * delta)
	velocity = Vector3(flat.x, velocity.y, flat.z)
	rotate_y((_path_rate + _slip_rate) * delta)
	slip_angle = slip + _slip_rate * delta


## Is the player sliding on purpose this tick? The button starts it; steering into the slide
## with the gas on keeps it going after that.
func _wants_drift(button: bool, steer: float, accel: float) -> bool:
	if not _can_drift(steer):
		return false
	if button:
		return true
	return _drift_on and accel > DRIFT_SUSTAIN_THROTTLE and steer * _drift_side > DRIFT_SUSTAIN_STEER


func _find_axles() -> void:
	var front := INF
	var rear := -INF
	var wheels: Array = []
	for holder in $ModelRoot.get_children():
		if holder.name.begins_with("WheelHolder") and holder.get_child_count() > 0:
			var wheel := holder.get_child(0) as Node3D
			var z := to_local(wheel.global_position).z
			wheels.append([wheel, z])
			front = minf(front, z)
			rear = maxf(rear, z)
	if rear - front < 0.3:
		return
	_rear_axle = maxf(rear, 0.2)
	_axle_gap = rear - front
	for w in wheels:
		if w[1] < (front + rear) * 0.5:
			_front_wheels.append([w[0], w[0].transform.basis])


## The front wheels point where you steer.
func _turn_front_wheels() -> void:
	var angle := steering * lerpf(FRONT_WHEEL_LOCK, FRONT_WHEEL_LOCK * 0.35, clampf(current_speed / 200.0, 0.0, 1.0))
	if drifting:
		angle -= slip_angle * 0.8          # opposite lock in a slide
	for w in _front_wheels:
		var wheel: Node3D = w[0]
		var up: Vector3 = (wheel.get_parent() as Node3D).global_basis.inverse() * global_basis.y
		wheel.basis = Basis(up.normalized(), clampf(angle, -0.65, 0.65)) * (w[1] as Basis)


func _stop_drift() -> void:
	drifting = false
	_drift_on = false
	drift_factor = 0.0
	if _drift_smoke:
		_drift_smoke.emitting = false
	if SkidPlayer and SkidPlayer.playing:
		SkidPlayer.stop()


## Points for angle x speed; the multiplier climbs while you keep linking drifts.
func _update_drift_points(delta: float, sliding: bool) -> void:
	drift_result_time = maxf(drift_result_time - delta, 0.0)
	if sliding:
		drift_points += rad_to_deg(absf(slip_angle)) * current_speed * 0.1 * delta
		_combo_time += delta
		_combo_grace = DRIFT_COMBO_GRACE
		drift_multiplier = mini(1 + int(_combo_time / DRIFT_COMBO_STEP), DRIFT_COMBO_MAX)
	elif drift_points > 0.0:
		_combo_grace -= delta
		if _combo_grace <= 0.0:
			_end_drift_run(false)


func _lose_drift_points() -> void:
	if drift_points > 0.0:
		_end_drift_run(true)


func _end_drift_run(lost: bool) -> void:
	drift_lost = lost
	drift_banked = int(drift_points) * drift_multiplier
	drift_result_time = 1.6 if drift_banked >= 50 else 0.0   # a twitch isn't worth a message
	drift_points = 0.0
	drift_multiplier = 1
	_combo_time = 0.0


func _drive(delta: float, accel: float, brake: float, steer: float) -> void:
	
	var drift_input := false
	var nitrous := false

	if not is_ai:
		if Input.is_action_pressed("drift"):
			drift_input = true

	# BOTTLE-BASED NITRO

	if not is_ai:

		if Input.is_action_just_pressed("nos"):

			# Turn OFF nitro and keep remaining bottle time
			if nitro_active:

				nitro_active = false

			# Turn ON nitro if we have bottles
			elif nitro_bottles > 0:

				nitro_active = true

				# Only start a fresh bottle if not already partially used
				if nitro_burn_timer <= 0.0:
					nitro_burn_timer = NITRO_BURN_TIME

		if nitro_active:

			nitro_burn_timer -= delta

			if nitro_burn_timer <= 0.0:
				nitro_active = false
				nitro_bottles -= 1

	else:
		# AI nitro: same bottles and burn time as the player, used on straights.
		if ai_wants_nitro and not nitro_active and nitro_bottles > 0:
			nitro_active = true
			if nitro_burn_timer <= 0.0:
				nitro_burn_timer = NITRO_BURN_TIME
		elif not ai_wants_nitro and nitro_active:
			nitro_active = false

		if nitro_active:
			nitro_burn_timer -= delta
			if nitro_burn_timer <= 0.0:
				nitro_active = false
				nitro_bottles -= 1
				_ai_nitro_roll = randf()

	var target_drift := 0.0
	# A drift needs some speed and some steering; otherwise the button does nothing.
	if not is_ai:
		var sliding_on := _wants_drift(drift_input, steer, accel)
		if sliding_on and not _drift_on:
			# Steering picks the side; caught again half way out, the slide simply goes on.
			_drift_side = signf(steer) if absf(steer) > 0.2 else signf(slip_angle)
		_drift_on = sliding_on
		target_drift = 1.0 if _drift_on else 0.0
	if not nitro_active and not drifting and accel > 0.1:
		clean_drive_timer += delta

		if clean_drive_timer >= CLEAN_DRIVE_TIME:
			clean_drive_timer = 0.0

			if nitro_bottles < max_nitro_bottles:
				nitro_bottles += 1
	else:
			clean_drive_timer = 0.0
	drift_factor = lerp(drift_factor, target_drift, clampf(delta * DRIFT_RESPONSE, 0.0, 1.0))
	drifting = _drift_on or (drifting and absf(slip_angle) > deg_to_rad(DRIFT_OVER_DEG))
	var sliding := drifting and absf(slip_angle) > deg_to_rad(DRIFT_REWARD_ANGLE_DEG)
	if not is_ai:
		_update_drift_points(delta, sliding)
	# DRIFT TO CHARGE NITRO: only a real slide counts, and a bigger angle fills it faster.
	if sliding and current_speed > 40.0:
		drift_charge_timer += delta * clampf(rad_to_deg(absf(slip_angle)) / 16.0, 0.7, 1.5)

		if drift_charge_timer >= NITRO_CHARGE_TIME:
			drift_charge_timer = 0.0

			if nitro_bottles < max_nitro_bottles:
				nitro_bottles += 1
	else:
		# Optional: keep progress between drifts
		pass
	# Skid sound: play while drifting, stop when the drift ends.
	# (The old else was attached to the inner if, so it stuttered and never stopped.)
	if drifting or wheelspin > 0.35:
		if not SkidPlayer.playing:
			SkidPlayer.play()
	elif SkidPlayer.playing:
		SkidPlayer.stop()

	if is_ai:
		steering = lerp(steering, steer, clampf(delta * 4.0, 0.0, 1.0))
	else:
		var swing := lerpf(STEER_RATE_SLOW, STEER_RATE_FAST, clampf(current_speed / 220.0, 0.0, 1.0))
		if absf(steer) < absf(steering) or steer * steering < 0.0 or drifting:
			swing *= STEER_RETURN
		steering = move_toward(steering, steer, swing * delta)
		_turn_front_wheels()

	var forward := -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var right := transform.basis.x.normalized()

	var sideways_speed := velocity.dot(right)
	sideways_speed = lerp(sideways_speed, 0.0, delta * 8.0)

	var speed := velocity.length()
	var speed_kmh := speed * 3.6
	
	var throttle_steer := 0.0
	var wheelbase_stability :float= clamp(
	wheelbase / 2.7,
	0.80,
	1.35
)

	var wheelbase_agility :float= clamp(
		2.7 / wheelbase,
		0.75,
		1.40
	)
	# --- CAR ORIENTATION ---
	if not is_ai:
		_steer_car(delta, accel, brake, speed_kmh)
	else:
		slip_angle = move_toward(slip_angle, 0.0, delta * 2.0)

		var steering_factor := wheelbase_agility
		if nitro_active:
			steering_factor *= 0.45

		steering_factor *= lerp(
			1.0,
			0.45,
			clamp(
				speed_kmh / 250.0,
				0.0,
				1.0
			)
		)

		if car_name == "Kestrel Battleaxe":
			if speed_kmh > 180.0:
				rotation.y += randf_range(
					-0.0015,
					0.0015
				)


		# (Kestrel Speedster's grip loss is applied below, after the base grip is set.)

		if car_name == "Kestrel Seabird":
			steering_factor *= 1.4

		# Spinning front tyres can't steer.
		steering_factor *= 1.0 - 0.45 * wheelspin

		var yaw_rate := steering * turn_speed * steering_factor
		var grip_load := absf(yaw_rate) * speed / corner_grip()
		if grip_load > 1.0:
			yaw_rate *= (1.0 + GRIP_OVERSHOOT * (1.0 - 1.0 / grip_load)) / grip_load
		rotate_y(yaw_rate * delta)
		velocity = velocity.move_toward(Vector3.ZERO, _corner_scrub(grip_load) * delta)

		# Base grip, scaled by the Steering upgrade (this used to erase it).
		lateral_friction = 1.2 * grip_multiplier
		if car_name == "Kestrel Speedster" and abs(steering) > 0.6:
			lateral_friction *= 0.75

	# The body leans on its springs: outwards, as hard as the tyres are working.
	var turning := _path_rate if not is_ai else wrapf(rotation.y - _yaw_start, -PI, PI) / delta
	var lean := clampf(turning * speed / corner_grip(), -1.2, 1.2)
	car_model.rotation_degrees.z = lerp(car_model.rotation_degrees.z, -lean * BODY_ROLL_DEG, minf(delta * 7.0, 1.0))

	forward = -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	right = transform.basis.x.normalized()
	var forward_speed := velocity.dot(forward)
	if is_on_floor():

		if not is_ai:

			sideways_speed = velocity.dot(right)   # _steer_car() has already set the slip

		else:

			sideways_speed = lerp(
				sideways_speed,
				0.0,
				delta * lateral_friction * 8.0
			)

		velocity = (
			forward * forward_speed
			+ right * sideways_speed
		)
	var wall_block := false
	var wall_scrape := false
	var wall_normal := Vector3.ZERO   # sum of the wall normals we're touching

	# --- UNIFIED COLLISION HANDLING ---
	# --- UNIFIED COLLISION HANDLING ---
	# --- UNIFIED COLLISION HANDLING ---
	# --- UNIFIED COLLISION HANDLING ---
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var other := col.get_collider()
		
		# Check purely by node type
		if other is CarController:
			var other_car := other as CarController
			_on_car_contact(other_car)

			_trade_blows(other_car, col, delta)
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var other := col.get_collider()
		
		# Raw normal
		var n := col.get_normal()
		n.y = 0.0
		n = n.normalized()

		# --- PROP PUSH (RigidBody3D) ---
		if other is RigidBody3D:
			var flat_n := Vector3(n.x, 0.0, n.z).normalized()
			var mass_factor :float= clamp(1200.0 / mass, 0.4, 1.0)
			var push_force :float= clamp(velocity.length() * 0.10, 1.0, 5.0) * mass_factor

			var impulse_pos := global_position
			impulse_pos.y -= 0.45

			# Ignore upward normals (ramps)
			if col.get_normal().y <= 0.25:
				other.apply_impulse(-flat_n * push_force, impulse_pos)

			# Stabilize car
			velocity.y = min(velocity.y, 0.0)
			rotation_degrees.x = lerp(rotation_degrees.x, 0.0, delta * 8.0)
			rotation_degrees.z = lerp(rotation_degrees.z, 0.0, delta * 8.0)

			continue

		# Floors, ramps and seams: judge by the RAW normal. (These checks used to
		# run on the flattened, re-normalised one, so a sloped road could count
		# as a wall.)
		var raw_n := col.get_normal()
		if raw_n.y > 0.55 or Vector2(raw_n.x, raw_n.z).length() < 0.45:
			continue

		# Other cars and traffic are handled in the loop above, not as walls.
		if other is CharacterBody3D:
			continue

		# Any wall we're touching, whichever end or side hit it. Used by
		# _slide_off_wall() so a car can't pin itself, including tail-first.
		wall_normal += n

		# Use the forward/right already computed earlier in _drive()
		var front_dot := forward.dot(n)
		var side_dot := right.dot(n)

		# Speed loss and crash effects only for walls in front of the car.
		if front_dot > -0.45:
			continue

		# Ignore normals not strongly sideways
		if abs(side_dot) < 0.35:
			continue

		# --- REAL WALL DETECTED ---
		if front_dot < -0.85:
			wall_block = true

		if abs(side_dot) > 0.55:
			wall_scrape = true

	# --- RPM & GEARS ---
	# (This used to run twice per frame, which could trigger double shifts.)
	if _road_rpm >= 0.0:
		rpm = _road_rpm
		_road_rpm = -1.0
	if reversing:

		rpm = lerp(
			rpm,
			idle_rpm + (speed_kmh * 60.0),
			delta * 4.0
		)

		rpm = clamp(rpm, idle_rpm, 3500.0)

	elif speed_kmh < 2.0:

		if accel > 0.1:
			rpm = lerp(rpm, idle_rpm + 2500.0, delta * 2.5)
		else:
			rpm = lerp(rpm, idle_rpm, delta * 3.0)

	else:

		var gear_index: int = clamp(current_gear - 1, 0, gear_ratios.size() - 1)
		var wheel_rpm: float = speed_kmh * gear_ratios[gear_index] * 35.0
		if mechanical:
			var revs := _gear_revs(speed_kmh, current_gear)
			wheel_rpm = revs * max_rpm
			if accel > 0.1 and current_gear < gear_count and revs > 1.0 - LIMITER_FADE:
				wheel_rpm = max_rpm * (0.95 + 0.05 * absf(sin(race_time_sec * 38.0)))    # bouncing off the limiter
		rpm = lerp(rpm, wheel_rpm, minf(delta * (12.0 if mechanical else 4.0), 1.0))
	rpm = clamp(rpm, idle_rpm, max_rpm)
	update_gears(speed_kmh)
	if fwd_wheelspin > 0.0:
		_update_wheelspin(delta, accel, speed_kmh)
		if wheelspin > 0.05:
			_road_rpm = rpm
			rpm = lerpf(rpm, max_rpm * 0.97, wheelspin * 0.9)
	_update_smoke(delta, accel)
	var rpm_ratio := rpm / max_rpm

	# UPDATE ENGINE AUDIO HERE
	update_engine_audio(delta, accel, speed_kmh)

	# --- CODE REV PLAYER UPDATE ---
	# --- CODE REV PLAYER UPDATE ---
	# --- REV PLAYER UPDATE ---
	# --- REV PLAYER & TURBO BLEND UPDATE ---
	# --- DYNAMIC VOLUME SCALING (RPM, Gearing, Nitro) ---
	# --- REVPLAYER AUDIO UPDATE (RPM, Gearing, Nitro, Turbo, Supercharger) ---
	# --- REVPLAYER AUDIO UPDATE (Music-Friendly Balance) ---
	# --- REVPLAYER AUDIO UPDATE (Realistic Cruise & Hum) ---
	# --- REVPLAYER AUDIO UPDATE (With Idle Rumble) ---
	# --- REVPLAYER AUDIO UPDATE (Crackling Fixed & True Highway Cruise) ---
	# --- REVPLAYER AUDIO UPDATE (For Idle-to-Rev Audio Files) ---
	# --- REVPLAYER AUDIO UPDATE (Handling Full Throttle at Top Speed) ---
	var torque_factor := (
		0.5
		+ sin(rpm_ratio * PI * 0.5) * 0.5
	)

	# --- DRIVETRAIN ---
	# --- DRIVETRAIN ---

	# --- DRIVETRAIN ---

	var traction_factor := 1.0
	var launch_grip := 1.0

	var twitch_factor := 1.0 / (
	stability_factor * stability_factor
)
	if transmission == "Front wheel drive" and not drifting:

		lateral_friction = lerp(
			lateral_friction,
			1.35,
			delta * 4.0
		)

		# Strong launch grip
		if speed_kmh < 60.0:
			pass  # (removed: accel_rate was never used and grew every frame)

		# Mild torque steer
		if is_ai and accel > 0.90 and speed_kmh < 100.0:

			var steer_strength: float = clamp(
				horsepower / 500.0,
				0.0,
				1.0
			)

			rotation.y += sin(
				Time.get_ticks_msec() * 0.0015
			) * steer_strength * 0.004

		# Gentle understeer
		if accel > 0.70 and speed_kmh > 40.0:

			var understeer: float = lerp(
				0.0,
				0.12,
				accel
			)

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				understeer * delta
			)

			lateral_friction *= 0.97

		# FWD stability bonus
		if speed_kmh > 100.0:

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				0.20 * delta
			)
	if transmission == "Rear wheel drive" and not drifting:

		lateral_friction = lerp(
			lateral_friction,
			0.90,
			delta * 3.0
		)

		# LS400 special case
		if car_name == "Kuro Vault":

			lateral_friction *= 1.30

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				0.80 * delta
			)

		# Launch wheelspin
		if accel > 0.75 and speed_kmh < 50.0:

			var launch_ratio := 1.0 - (speed_kmh / 50.0)

			lateral_friction *= lerp(
				1.0,
				0.45,
				launch_ratio
			)

			pass  # (removed: accel_rate was never used and grew every frame)

		# Power oversteer
		if is_ai and accel > 0.55 and speed_kmh > 20.0:

			var slide_strength :float = (
				accel
				* oversteer_factor
				/ max(stability_factor, 0.5)
			)

			velocity = velocity.rotated(
				Vector3.UP,
				steering
				* slide_strength
				* 0.060
				* delta
			)

			lateral_friction *= lerp(
				1.0,
				0.55,
				accel
			)

		# High-speed stability from stability_factor
		if speed_kmh > 120.0:

			var stability_assist :float= clamp(
				stability_factor * 0.04,
				0.0,
				0.35
			)

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				stability_assist * delta
			)
		if accel > 0.75 and speed_kmh < 50.0:
			
			var launch_ratio := 1.0 - (speed_kmh / 50.0)
			if is_ai:
				rotation.y += steering * launch_ratio * 0.12 * delta

			var wheelspin_factor :float= clamp(
				horsepower / 500.0,
				0.0,
				1.0
			)

			lateral_friction *= lerp(
				1.0,
				1.0 - (0.60 * wheelspin_factor),
				launch_ratio
			)

			pass  # (removed: accel_rate was never used and grew every frame)
	if transmission == "Four wheel drive" and not drifting:

		lateral_friction = lerp(
			lateral_friction,
			1.50,
			delta * 5.0
		)

		# 4WD launch bite
		if speed_kmh < 60.0:
			pass  # (removed: accel_rate was never used and grew every frame)

		# Pull vehicle straight under power
		if accel > 0.30:

			var forward_velocity := (
				forward
				* velocity.dot(forward)
			)

			velocity = velocity.lerp(
				forward_velocity,
				0.80 * delta
			)

		# High-speed stability
		if speed_kmh > 100.0:

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				0.40 * delta
			)

		# Extra corner exit grip
		if accel > 0.60:
			lateral_friction *= 1.20


	if speed_kmh > 140.0 and not drifting:

		var stability_strength :float= clamp(
			(wheelbase - 2.4) * 0.15,
			0.0,
			0.25
		)

		velocity = velocity.lerp(
			forward * velocity.dot(forward),
			stability_strength * delta
		)
	wall_recovery_timer = max(
	0.0,
	wall_recovery_timer - delta
)
	if accel > 0.0:

		# (Wall speed loss is applied once, after move_and_slide, below.)
		# Only on first contact: refreshing this every frame while touching the wall
		# kept acceleration at 45% for as long as you were on it, so you couldn't
		# build speed to get away.
		if (wall_block or wall_scrape) and not was_wall_touching:

				var recovery_time := 0.75

				if wall_block:
					recovery_time = 1.50

				if speed_kmh > 120.0:
					recovery_time += 0.50

				wall_recovery_timer = max(
					wall_recovery_timer,
					recovery_time
				)

		if nitro_active:

			nitro.show()
			nitro_top_speed_multiplier = 1.10

		else:

			nitro.hide()
			nitro_top_speed_multiplier = 1.0

		var target_speed := top_speed_kmh * (1.0 + AI_PUSH_TOP_SPEED * ai_push)

		if nitro_active:
			target_speed *= nitro_top_speed_multiplier

		# Base acceleration from 0-100

		

		# Turbo

		

		# Drivetrain

		if transmission == "Four wheel drive":
			pass  # (removed: accel_rate was never used and grew every frame)

		elif transmission == "Rear wheel drive":
			pass  # (removed: accel_rate was never used and grew every frame)

		# Diesel

		# =========================
# ENGINE PERSONALITY
# =========================

		var engine_multiplier := 1.0

	# DIESEL
		# =========================
# ENGINE PERSONALITY
# =========================


# -------------------------
# DIESEL
# -------------------------
		
				



		# Desired acceleration from 0-100 stat

		
		var accel_kmh_per_sec : float = (
	100.0 / max(zero_to_hundred, 0.1)
) * torque_factor * 1.6

		var torque_character = torque_character_values.get(
	car_name,
	TorqueCharacter.NORMAL
)

	
		match torque_character:

			TorqueCharacter.HIGH_REV:

				if rpm_ratio < 0.40:
					accel_kmh_per_sec *= 0.80
				elif rpm_ratio < 0.75:
					accel_kmh_per_sec *= 1.00
				else:
					accel_kmh_per_sec *= 1.15

				shift_delay = 0.08
				shift_up_rpm = int(max_rpm * 0.95)

			TorqueCharacter.SPORTS:

				if rpm_ratio < 0.35:
					accel_kmh_per_sec *= 0.90
				elif rpm_ratio < 0.80:
					accel_kmh_per_sec *= 1.05
				else:
					accel_kmh_per_sec *= 1.05

				shift_delay = 0.12
				shift_up_rpm = int(max_rpm * 0.90)

			TorqueCharacter.NORMAL:

				accel_kmh_per_sec *= 1.00

				shift_delay = 0.18
				shift_up_rpm = int(max_rpm * 0.88)

			TorqueCharacter.TORQUEY:

				if rpm_ratio < 0.30:
					accel_kmh_per_sec *= 1.15
				elif rpm_ratio < 0.65:
					accel_kmh_per_sec *= 1.05
				else:
					accel_kmh_per_sec *= 0.85

				shift_delay = 0.25
				shift_up_rpm = int(max_rpm * 0.80)

			TorqueCharacter.SUPERCHARGED:

				if rpm_ratio < 0.80:
					accel_kmh_per_sec *= 1.02
				else:
					accel_kmh_per_sec *= 0.93

				shift_delay = 0.15
				shift_up_rpm = int(max_rpm * 0.87)

			TorqueCharacter.DIESEL:

				if speed_kmh < 30.0:
					accel_kmh_per_sec *= 1.10

				elif speed_kmh < 70.0:
					accel_kmh_per_sec *= 1.25

				elif speed_kmh < 130.0:
					accel_kmh_per_sec *= 1.85

				elif speed_kmh < 180.0:
					accel_kmh_per_sec *= 1.55

				elif speed_kmh < 220.0:
					accel_kmh_per_sec *= 0.95

				else:
					accel_kmh_per_sec *= 0.70

				shift_delay = 0.35
				shift_up_rpm = int(max_rpm * 0.65)

			TorqueCharacter.BIG_TURBO:

				accel_kmh_per_sec *= _on_curve(BIG_TURBO_PULL, rpm_ratio)

				shift_delay = 0.16
				shift_up_rpm = int(max_rpm * 0.82)

			TorqueCharacter.BIG_BLOCK:

				accel_kmh_per_sec *= _on_curve(BIG_BLOCK_PULL, rpm_ratio)

				shift_delay = 0.25
				shift_up_rpm = int(max_rpm * 0.76)

			TorqueCharacter.DIESEL_PUNCH:

				accel_kmh_per_sec *= _on_curve(DIESEL_PUNCH_PULL, speed_kmh)

				shift_delay = 0.30
				shift_up_rpm = int(max_rpm * 0.65)
		# Engine personality modifies WHERE power happens
		accel_kmh_per_sec *= engine_multiplier
		if reversing:
			forward_speed = -current_speed
		else:
			forward_speed = current_speed
		# Near top speed power falls away
		var speed_ratio :float= clamp(
	speed_kmh / target_speed,
	0.0,
	1.0
)

		accel_kmh_per_sec *= power_left(speed_ratio)


		# Convert kmh acceleration to m/s acceleration
		var accel_ms := accel_kmh_per_sec / 3.6
		# Throttle is analog now (it used to be all-or-nothing above 0).
		accel_ms *= clampf(accel, 0.0, 1.0)
		# Nitro gives a real push, not just a higher speed cap.
		if nitro_active and not reversing:
			accel_ms *= NITRO_ACCEL_BOOST
		accel_ms *= 1.0 + AI_PUSH_ACCEL * ai_push
		if shifting:
			accel_ms *= 0.15
		accel_ms *= _gear_pull(speed_kmh)
		accel_ms *= 1.0 - WHEELSPIN_ACCEL_LOSS * wheelspin

		# Apply acceleration directly
		const REVERSE_LIMIT := 48.0 # 30 mph ≈ 48 km/h

		if reversing:

			var reverse_velocity := velocity.dot(forward)

			if reverse_velocity > -REVERSE_LIMIT / 3.6:
				velocity -= forward * accel_ms * delta

		else:

			velocity += forward * accel_ms  * launch_boost * delta

			if speed_kmh > 30.0:
				launch_boost = 1.0
		if nitro_active and not reversing:
			forward_speed += 4.0 * delta

		var desired_speed := forward_speed / 3.6

		var current_forward_speed := velocity.dot(forward)

		var speed_difference := (
			desired_speed
			- current_forward_speed
		)

		var recovery_factor := 0.08

		if wall_recovery_timer > 0.0:

			recovery_factor *= 0.45

		# Not in a drift: it would hand back every bit of speed the slide costs, and more.
		if not drifting:
			velocity += forward * speed_difference * recovery_factor

	else:

		var flat := Vector3(
			velocity.x,
			0.0,
			velocity.z
		)

		var brake_power := ENGINE_BRAKE

		if drifting:
			brake_power *= 0.05

		flat = flat.move_toward(
			Vector3.ZERO,
			brake_power * delta
		)

		velocity.x = flat.x
		velocity.z = flat.z
	if brake > 0.1:
		# --- WALL COLLISION RESPONSE ---

		if wall_block:

			velocity.x *= 0.95
			velocity.z *= 0.95

		if wall_scrape:

			velocity.x *= 0.99
			velocity.z *= 0.99
		# Braking no longer scales up with mass (heavier cars used to brake harder,
		# so Weight Reduction made braking worse). 1.4 keeps the old feel for a 1200 kg car.
		var brake_force := brake_strength * 1.4
		velocity = velocity.move_toward(Vector3.ZERO, brake_force * delta)
		if not BrakePlayer.playing:
			BrakePlayer.play()

	# Scraping a wall costs some speed. Per second, not per tick: 0.985 per tick
	# was ~60% of your speed every second, which sucked the car to a stop.
	if wall_scrape:
		var keep := pow(WALL_SCRAPE_SPEED_KEPT, delta)
		velocity.x *= keep
		velocity.z *= keep


	var flat2 := Vector3(velocity.x, 0, velocity.z)
	var current_top_speed := top_speed * (1.0 + AI_PUSH_TOP_SPEED * ai_push)
	if nitro_active:
		current_top_speed = top_speed * nitro_top_speed_multiplier

	if flat2.length() > current_top_speed:
		flat2 = flat2.normalized() * current_top_speed

	velocity.x = flat2.x
	velocity.z = flat2.z

	if not is_ai and controls_enabled:
			Global.speed = SpeedSettings.convert_speed(speed_kmh)
			Global.gear = current_gear
			Global.mechanical = mechanical
			Global.speed_unit = SpeedSettings.get_unit_label()
			Global.tachometer = rpm # Added digital tachometer tracking
			Global.nitro_bottles = nitro_bottles
			Global.nitro_active = nitro_active
			Global.nitro_timer = nitro_burn_timer

			if reversing:
				Global.gear = -1
			else:
				Global.gear = current_gear

	current_speed = speed_kmh

	if _take_off > 0.0:
		velocity.y = _take_off
		_take_off = 0.0
	elif not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.01

	var flat_safe := Vector3(velocity.x, 0, velocity.z)
	if flat_safe.length() > HARD_LIMIT:
		flat_safe = flat_safe.normalized() * HARD_LIMIT
		velocity.x = flat_safe.x
		velocity.z = flat_safe.z

	velocity.y = clamp(velocity.y, -HARD_LIMIT, HARD_LIMIT)


	_keep_out_of_walls()
	_update_knocked(delta)
	_own_velocity = Vector3(velocity.x, 0.0, velocity.z)
	velocity.x += shove.x
	velocity.z += shove.z
	var intended_flat := Vector3(velocity.x, 0.0, velocity.z)
	_hit_velocity = intended_flat
	var falling := -velocity.y
	move_and_slide()
	_ride_ramp(falling)
	_tilt_on_ramp(delta)
	# If something stopped us, our speed is what we actually moved, not what
	# we wanted. Otherwise a car held by a wall or a road seam keeps "doing"
	# 50 km/h, and the gearbox has to brake that phantom speed away before
	# you can drive off.
	var real := get_real_velocity()
	if get_slide_collision_count() > 0 and Vector2(real.x, real.z).length() < intended_flat.length() * 0.5:
		velocity.x = real.x
		velocity.z = real.z
	_knock_traffic(intended_flat)
	_fade_shove(delta)

	var touching_wall := wall_normal.length_squared() > 0.0001
	var wall_n := wall_normal.normalized() if touching_wall else Vector3.ZERO

	if (wall_block or wall_scrape) and not was_wall_touching:
		_lose_drift_points()
	if wall_block:
		_stop_drift()

	if wall_block and not was_wall_blocked:
		# A head-on wall hit costs speed and bounces you off. It used to point
		# the remaining speed straight forward, i.e. back into the wall.
		var hit_v := Vector3(velocity.x, 0.0, velocity.z)
		take_damage(maxf(-_hit_velocity.dot(wall_n), 0.0), global_position - wall_n * 0.6)
		var along_wall := hit_v - wall_n * hit_v.dot(wall_n)
		var after_hit := along_wall * WALL_HIT_SPEED_KEPT + wall_n * WALL_BOUNCE_SPEED
		velocity.x = after_hit.x
		velocity.z = after_hit.z
		if CrashPlayer and not CrashPlayer.playing:
			CrashPlayer.play()
		if not is_ai:
			camera_shake(0.35)

	if touching_wall:
		_slide_off_wall(wall_n, delta)

	if wall_scrape and not wall_block:
		_scrape_time += delta
		if _scrape_time > 0.25:             # rubbing along a wall wears that side
			_scrape_time = 0.0
			take_damage(minf(Vector2(velocity.x, velocity.z).length() * 0.12, 5.0), global_position - wall_n * 0.3 - global_basis.z * randf_range(-0.6, 0.6), true)
	was_wall_blocked = wall_block
	was_wall_touching = touching_wall
## Turning (steering, spins, drift kicks) rotates the car directly, with no
## collision check. Next to a wall that swings the car's corner INTO the
## wall's thin collision mesh, and Godot can't push it back out: the car is
## stuck in every direction. That was the "stuck to the wall" bug, worst
## tail-first because steering away swings the tail in.
## So: if this frame's turn put us in a wall, keep last frame's heading;
## if we were already in one, push straight back out.
func _keep_out_of_walls() -> void:
	var push := _wall_overlap()
	if push == Vector3.ZERO:
		return
	if not is_equal_approx(rotation.y, _yaw_start):
		var turned := rotation.y
		rotation.y = _yaw_start
		if _wall_overlap() == Vector3.ZERO:
			impact_spin = 0.0
			return
		rotation.y = turned
	global_position += push


# =========================================================
# JUMPS
# The ramp trucks (Race/obstacles.gd) are the only slopes in the game. The car's
# body stays level for the physics and climbs on its nose; only the model tilts.
# =========================================================

const AIR_STEER := 0.35              # share of the steering left in the air
const JUMP_MAX := 10.5               # m/s upwards at most, or a fast car would fly for ever
const JUMP_MIN := 1.0                # slower than this it just drops off the end
const HIGH_WALLS := 16               # collision layer of the walls above the walls (solid_walls.gd)
const TILT_RATE := 14.0

var airborne := false                # from leaving a ramp until the wheels are down again
var _take_off := 0.0                 # m/s upwards, used by the next tick
var _climb := 0.0                    # m/s the car was going up the ramp on the last tick
var _air_ticks := 0
var _tilt := 0.0                     # rad, nose up
var _ride_front := 0.5               # m from the car's middle to where its nose and tail rest
var _ride_back := 0.5
var _model_y := INF                  # the model's own height


## Notices the top of a ramp and turns the climb into a jump. falling: m/s down before the move.
func _ride_ramp(falling: float) -> void:
	if airborne:
		_air_ticks += 1
		if is_on_floor() and _air_ticks > 2:
			airborne = false
			collision_mask &= ~HIGH_WALLS
			camera_shake(clampf(falling * 0.022, 0.05, 0.3))
		return
	var rise := get_real_velocity().y
	if _climb > JUMP_MIN and rise < _climb * 0.5:
		_take_off = minf(_climb, JUMP_MAX)
		_climb = 0.0
		airborne = true
		_air_ticks = 0
		collision_mask |= HIGH_WALLS        # nobody flies out of the track
		return
	_climb = rise if is_on_floor() and get_floor_normal().y < 0.998 else 0.0


## Lays the model along the slope it is on, or along its flight.
func _tilt_on_ramp(delta: float) -> void:
	var nose := -global_basis.z
	var wanted := 0.0
	if not is_on_floor():
		if airborne:
			wanted = clampf(atan2(velocity.y, maxf(velocity.dot(nose), 8.0)) * 0.8, -0.3, 0.3)
	elif get_floor_normal().y < 0.998:
		wanted = clampf(asin(clampf(-get_floor_normal().dot(nose), -1.0, 1.0)), -0.4, 0.4)
	if wanted == 0.0 and absf(_tilt) < 0.002:
		if _tilt != 0.0:
			_tilt = 0.0
			car_model.rotation.x = 0.0
			car_model.position.y = _model_y
		return
	if _model_y == INF:
		_model_y = car_model.position.y
	_tilt = lerpf(_tilt, wanted, 1.0 - exp(-TILT_RATE * delta))
	car_model.rotation.x = -_tilt             # the models are turned to face -Z
	# On a slope the level body rests on its nose (or tail), so its middle hangs above it.
	var gap := tan(absf(_tilt)) * (_ride_front if _tilt > 0.0 else _ride_back) if is_on_floor() else 0.0
	car_model.position.y = lerpf(car_model.position.y, _model_y - gap, 1.0 - exp(-TILT_RATE * 2.0 * delta))


## The car scenes use one flat-bottomed box for collision. Its bottom edges
## wedge into the seams between road triangles, and Godot then blocks the car
## in every direction. Split it into: the same box raised a little (it still
## takes wall and car hits) plus a capsule along the car underneath (it rides
## on the road, and being round it rolls over seams instead of catching).
## The car sits at exactly the same height as before.
func _round_collision_bottom() -> void:
	for child in get_children():
		var cs := child as CollisionShape3D
		if cs == null or cs.name == "RideCapsule":
			continue
		var box := cs.shape as BoxShape3D
		if box == null or not cs.transform.basis.is_equal_approx(Basis.IDENTITY):
			continue
		var size := box.size
		var centre := cs.position
		var lift := minf(RIDE_LIFT, size.y * 0.3)
		var body_box := BoxShape3D.new()        # new resource: scenes share theirs
		body_box.size = Vector3(size.x, size.y - lift, size.z)
		cs.shape = body_box
		cs.position = centre + Vector3.UP * lift * 0.5

		var radius := minf(RIDE_RADIUS, size.x * 0.5)
		var capsule := CapsuleShape3D.new()
		capsule.radius = radius
		capsule.height = maxf(size.z, radius * 2.0)
		var ride := CollisionShape3D.new()
		ride.name = "RideCapsule"
		ride.shape = capsule
		ride.transform = Transform3D(
			Basis(Vector3.RIGHT, PI * 0.5),     # lie it along the car
			Vector3(centre.x, centre.y - size.y * 0.5 + radius, centre.z))
		add_child(ride)
		_ride_front = maxf(size.z * 0.5 - radius, 0.0) - centre.z
		_ride_back = maxf(size.z * 0.5 - radius, 0.0) + centre.z
		return


## How far, and which way, to move the car to get it out of a wall it is
## overlapping (ignores floors, ceilings and other cars). ZERO if it isn't.
func _wall_overlap() -> Vector3:
	var kc := move_and_collide(Vector3.ZERO, true, safe_margin, true, 6)
	if kc == null or kc.get_depth() < WALL_OVERLAP_SLOP:
		return Vector3.ZERO
	var dir := Vector3.ZERO
	for i in kc.get_collision_count():
		if kc.get_collider(i) is CharacterBody3D:
			continue
		var n := kc.get_normal(i)
		if absf(n.y) > 0.7:
			continue
		n.y = 0.0
		dir += n.normalized()
	if dir.length_squared() < 0.0001:
		return Vector3.ZERO
	return dir.normalized() * (kc.get_depth() + 0.01)


## Keeps a car that's touching a wall from pinning itself to it:
## takes away any speed still pushing into the wall, nudges the car off
## it, and turns the nose along the wall so driving on slides you free
## instead of grinding you to a stop.
func _slide_off_wall(n: Vector3, delta: float) -> void:
	# No speed into the wall, and always at least a little moving away from it,
	# so a car wedged against it (nose, side or tail) separates on its own.
	var flat_v := Vector3(velocity.x, 0.0, velocity.z)
	var away := flat_v.dot(n)
	if away < WALL_PUSH_OUT_SPEED:
		flat_v += n * (WALL_PUSH_OUT_SPEED - away)
	velocity.x = flat_v.x
	velocity.z = flat_v.z

	# Turn whichever end is pointing into the wall (nose or tail) along it.
	var fwd := -global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return
	fwd = fwd.normalized()
	var end_dir := fwd if fwd.dot(n) < 0.0 else -fwd
	var facing_in := -end_dir.dot(n)          # 1 = that end straight into the wall
	if facing_in < 0.05:
		return                                 # already parallel to the wall
	var tangent := end_dir - n * end_dir.dot(n)
	if tangent.length_squared() < 0.0001:
		tangent = n.cross(Vector3.UP)          # dead square-on: pick a side
	tangent = tangent.normalized()
	var angle := end_dir.signed_angle_to(tangent, Vector3.UP)
	var max_turn := WALL_ALIGN_RATE * delta * clampf(facing_in * 2.0, 0.3, 1.0)
	var turn := clampf(angle, -max_turn, max_turn)
	rotate_y(turn)
	if _wall_overlap() != Vector3.ZERO:
		rotate_y(-turn)                        # would swing a corner into the wall


var auto_reverse := false
var reverse_hold := 0.0
const REVERSE_HOLD_TIME := 0.35

func _handle_brake_to_reverse(delta: float) -> void:
	var raw_throttle := Input.get_action_strength("accelerate")
	var raw_brake := Input.get_action_strength("brake")

	if not auto_reverse:
		if not reversing and current_speed < 3.0 and raw_brake > 0.5 and raw_throttle < 0.1:
			reverse_hold += delta
			if reverse_hold >= REVERSE_HOLD_TIME:
				auto_reverse = true
				reversing = true
				current_gear = -1
				reverse_hold = 0.0
		else:
			reverse_hold = 0.0
	else:
		if not reversing:
			# Reverse was switched off with R.
			auto_reverse = false
		elif raw_throttle > 0.1 and current_speed < 3.0:
			auto_reverse = false
			reversing = false
			current_gear = 1


# --- Damage you can see: scuffed paint and a cracked windshield. The car drives the same. ---
const CarDamage = preload("res://Cars/damage.gd")
var damage: Node = null
var _scrape_time := 0.0

## speed: m/s lost in the hit. at: where it landed, in the world.
func take_damage(speed: float, at: Vector3, scrape := false) -> void:
	if speed < CarDamage.LEAST_HIT:
		return
	if damage == null:
		damage = CarDamage.new()
		damage.name = "Damage"
		add_child(damage)
	damage.hit(speed, at, scrape)


func camera_shake(amount: float) -> void:
	var cam := get_node_or_null("Camera3D")
	if cam and cam.has_method("add_impact_shake"):
		cam.add_impact_shake(amount)


# =========================================================
# IMPACTS
# Car-on-car hits normally only scrub speed: the grip code erases
# sideways shoves within a few frames. apply_impact() adds a yaw
# spin instead, so a hit on the rear quarter really turns the car
# (a PIT manoeuvre) and the driver has to catch it.
# =========================================================

const IMPACT_SPIN_DECAY := 6.0       # rad/s² — how fast a spin dies out
const IMPACT_SPIN_MAX := 4.5         # rad/s cap so hits can't stack into a helicopter

var impact_spin := 0.0

## spin: rad/s added to the car's yaw (sign = direction).
## speed_kept: share of horizontal speed left after the hit.
func apply_impact(spin: float, speed_kept: float) -> void:
	impact_spin = clampf(impact_spin + spin, -IMPACT_SPIN_MAX, IMPACT_SPIN_MAX)
	velocity.x *= speed_kept
	velocity.z *= speed_kept
	camera_shake(clampf(absf(spin) * 0.25 + (1.0 - speed_kept), 0.15, 1.0))


# --- Car against car: the heavier one wins ---
const BULLY_POWER := 2.0       # 1 = real momentum; higher favours the heavier car more
const SHOVE_FADE := 3.5        # per second; a shove moves a car about shove / this metres
const SHOVE_MAX := 12.0        # m/s
const SHOVE_LEAN := 1.5        # m/s: least closing speed, so a heavy car can lean on a light one
const SHOVE_SPIN := 0.12       # rad/s of spin per m/s, for a hit away from the middle
const SHOVE_SPIN_MAX := 1.5
const BUMP_INTERVAL := 0.2     # s before the same two cars trade blows again
const RUB_KEPT_LIGHT := 0.90   # speed along the other car kept per blow, against a far heavier car
const RUB_KEPT_HEAVY := 0.99   # ... and against a far lighter one

var shove := Vector3.ZERO           # sideways push from other cars, on top of the car's own speed
var _hit_velocity := Vector3.ZERO   # speed going into the last move; contact cancels it afterwards
var _own_velocity := Vector3.ZERO   # the same without the shove
var _next_bump := {}                # other car's instance id -> time of the next blow (ms)


## How much of a hit the other car takes: 0.5 at equal weight, about 0.8 when
## this car is twice as heavy, 0.2 when it is half as heavy.
func _hit_share(other: CarController) -> float:
	var mine := pow(maxf(mass, 1.0), BULLY_POWER)
	return mine / (mine + pow(maxf(other.mass, 1.0), BULLY_POWER))


## Any contact between two cars: split the closing speed by weight.
func _trade_blows(other: CarController, col: KinematicCollision3D, delta: float) -> void:
	var into := -col.get_normal()
	into.y = 0.0
	if into.length_squared() < 0.1:
		return
	into = into.normalized()
	var own := _own_velocity.dot(into)
	var along := _own_velocity - into * own
	var now := int(Engine.get_physics_frames() * 1000.0 / Engine.physics_ticks_per_second)
	if now >= int(_next_bump.get(other.get_instance_id(), 0)):
		# One blow for the pair, whichever of them noticed the contact first.
		_next_bump[other.get_instance_id()] = now + int(BUMP_INTERVAL * 1000.0)
		other._next_bump[get_instance_id()] = _next_bump[other.get_instance_id()]

		var closing := maxf((_hit_velocity - other._hit_velocity).dot(into), SHOVE_LEAN)
		var share := _hit_share(other)
		var at := col.get_position()
		take_damage(closing * (1.0 - share) * 1.6, at)
		other.take_damage(closing * share * 1.6, at)
		var other_forward := -other.global_basis.z
		if absf(into.dot(other_forward)) > 0.7:
			# Nose to tail (or head-on): the car in front is pushed along the road ...
			other.velocity += into * closing * share
			other.camera_shake(clampf(closing * share * 0.05, 0.0, 0.6))
			# ... and a clearly heavier car also muscles it aside.
			if share > 0.6:
				var right := into.cross(Vector3.UP)
				var side := signf((other.global_position - global_position).dot(right))
				other.take_shove(right * side * minf(closing * (share - 0.5) * 2.0, 6.0), other.global_position)
		else:
			other.take_shove(into * closing * share, at)
		own -= closing * (1.0 - share)
		along *= lerpf(RUB_KEPT_LIGHT, RUB_KEPT_HEAVY, share)
		camera_shake(clampf(closing * (1.0 - share) * 0.05, 0.0, 0.6))
	else:
		own = minf(own, maxf(other._hit_velocity.dot(into), 0.0))
		along *= pow(WALL_SCRAPE_SPEED_KEPT, delta)
	# The contact cancelled our speed; carry on with what our weight earns. Not
	# when also against a wall: then we really are stopped.
	if not was_wall_touching:
		velocity.x = along.x + into.x * own
		velocity.z = along.z + into.z * own
		sync_velocity = velocity


## push: m/s. at: where the hit landed; away from the middle it turns the car too.
func take_shove(push: Vector3, at: Vector3) -> void:
	shove = (shove + push).limit_length(SHOVE_MAX)
	var arm := at - global_position
	arm.y = 0.0
	if arm.length_squared() > 0.25:
		var turn := arm.normalized().cross(push).y * SHOVE_SPIN
		impact_spin = clampf(impact_spin + clampf(turn, -SHOVE_SPIN_MAX, SHOVE_SPIN_MAX), -IMPACT_SPIN_MAX, IMPACT_SPIN_MAX)
	camera_shake(clampf(push.length() * 0.05, 0.0, 0.6))


## Takes the shove back out of the car's own speed after the move, and lets it die away.
func _fade_shove(delta: float) -> void:
	if shove == Vector3.ZERO:
		return
	if is_on_wall():
		shove = Vector3.ZERO               # pushed up against something: that's as far as it goes
		return
	velocity.x -= shove.x
	velocity.z -= shove.z
	shove *= exp(-SHOVE_FADE * delta)
	if shove.length() < 0.1:
		shove = Vector3.ZERO


const KNOCK_CLEAR_DISTANCE := 5.5    # m between centres before the two can touch again
const KNOCK_MAX_TIME := 3.0
const KNOCK_MIN_SPEED := 8.0        # m/s: slower than this a civilian car just blocks you
const TRAFFIC_MASS := 1400.0         # kg, every civilian car
const TRAFFIC_SHOVE_SHARE := 0.55    # from about 1550 kg a car can shove traffic
const TRAFFIC_KEPT_HEAVY := 0.90     # speed kept in a square hit from about 2400 kg up

## Civilian cars this AI has just hit and is driving past: instance id -> seconds left.
var knocked := {}

## A heavy car shoves civilian cars out of its way, whoever drives it; a light
## one still gets stopped by them, unless it is an AI racer:
## an AI racer that hits a civilian car knocks it aside and drives on, minus
## some speed. Hitting one used to stop it dead behind the car, which then sat
## there shaken, so the player passed for free.
func _knock_traffic(before: Vector3) -> void:
	var ai_racer := is_ai and not has_method("take_player_hit")
	if before.length() < (1.0 if ai_racer else KNOCK_MIN_SPEED):
		return
	# Share of the hit the civilian car takes (0.5 at equal weight).
	var mine := pow(maxf(mass, 1.0), BULLY_POWER)
	var share := mine / (mine + pow(TRAFFIC_MASS, BULLY_POWER))
	var kept := TRAFFIC_KEPT_HEAVY * clampf((share - 0.5) / 0.25, 0.0, 1.0)
	if ai_racer:
		kept = maxf(kept, Global.AI_TRAFFIC_HIT_KEPT)
	elif share < TRAFFIC_SHOVE_SHARE:
		return
	var along := before.normalized()
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var other := col.get_collider() as CharacterBody3D
		if other == null or not other.has_method("knock_aside") or knocked.has(other.get_instance_id()):
			continue
		if (other.global_position - global_position).dot(along) < 0.0:
			continue                       # it ran into our tail
		knocked[other.get_instance_id()] = KNOCK_MAX_TIME
		add_collision_exception_with(other)
		other.add_collision_exception_with(self)
		other.knock_aside(global_position, before, share * 2.0)
		# A glancing touch costs less than a square hit.
		var square := clampf(-col.get_normal().dot(along), 0.0, 1.0)
		var after := before * lerpf(1.0, kept, square)
		velocity.x = after.x
		velocity.z = after.z
		camera_shake(clampf((1.0 - kept) * square + 0.15, 0.15, 0.8))
		take_damage(before.length() * (1.0 - share) * square * 1.6, col.get_position())
		if not is_ai and CrashPlayer and not CrashPlayer.playing:
			CrashPlayer.play()


func _update_knocked(delta: float) -> void:
	for id: int in knocked.keys():
		knocked[id] -= delta
		var other := instance_from_id(id) as CharacterBody3D
		if other == null:
			knocked.erase(id)
		elif knocked[id] <= 0.0 or other.global_position.distance_to(global_position) > KNOCK_CLEAR_DISTANCE:
			remove_collision_exception_with(other)
			other.remove_collision_exception_with(self)
			knocked.erase(id)


## Called for every car this car collides with. Police override it.
func _on_car_contact(other_car: CarController) -> void:
	# The player ramming a police car damages it (police_controller.gd).
	if not is_ai and other_car.has_method("take_player_hit"):
		other_car.take_player_hit(self)


func set_waypoints(root: Node3D) -> void:
	waypoint_root = root
	waypoints = root.get_children()
	waypoints.sort_custom(_ai_sort_wp)
	current_wp = 0
	current_wp = _find_closest_waypoint()
	# Reset race progress tracking for the new race.
	progress_idx = -1
	progress_steps = 0
	progress_at_last_lap = 0.0
	lap_crossings = 0


# =========================================================
# RACE PROGRESS
# Tracks how far along the waypoint loop a car really is.
# Used for (1) validating laps, so crossing the line back and
# forth doesn't count, and (2) race positions.
# =========================================================

var progress_idx := -1               # waypoint the car is currently nearest to
var progress_steps := 0              # signed waypoint steps since the race started
var progress_at_last_lap := 0.0      # progress when the last valid lap was counted
var lap_crossings := 0               # valid lap-line crossings so far

const LAP_MIN_FRACTION := 0.6        # share of the loop needed between two crossings
const PROGRESS_SEARCH_WINDOW := 3    # waypoints checked either side of the last one

func _update_race_progress() -> void:
	var n := waypoints.size()
	if n < 2:
		return

	if progress_idx < 0:
		progress_idx = _find_closest_waypoint()
		# Cars that start behind the line sit near the last waypoints:
		# count them as slightly negative progress, not almost a full lap.
		progress_steps = progress_idx if progress_idx <= (n >> 1) else progress_idx - n
		# Lap 1 is measured from the lap line, not from a grid slot far past it.
		progress_at_last_lap = minf(get_race_progress(), 0.0)
		return

	# Only look at nearby waypoints so a track that loops close to
	# itself can't make the car "jump" to another part of the lap.
	var best := progress_idx
	var best_d := INF
	for k in range(-PROGRESS_SEARCH_WINDOW, PROGRESS_SEARCH_WINDOW + 1):
		var i := posmod(progress_idx + k, n)
		var wp_node := waypoints[i] as Node3D
		if wp_node == null:
			continue
		var d := global_position.distance_squared_to(wp_node.global_position)
		if d < best_d:
			best_d = d
			best = i

	# Signed step in the range [-n/2, n/2), so going backwards subtracts.
	var step := posmod(best - progress_idx + (n >> 1), n) - (n >> 1)
	progress_steps += step
	progress_idx = best


func get_race_progress() -> float:
	var n := waypoints.size()
	if n < 2 or progress_idx < 0:
		return 0.0

	var a := (waypoints[progress_idx] as Node3D).global_position
	var b := (waypoints[(progress_idx + 1) % n] as Node3D).global_position
	var prev := (waypoints[(progress_idx - 1 + n) % n] as Node3D).global_position

	var ap := global_position - a
	ap.y = 0.0
	var ab := b - a
	ab.y = 0.0

	var t := 0.0
	if ab.length_squared() > 0.01:
		t = ap.dot(ab) / ab.length_squared()

	# Still before the nearest waypoint: measure along the previous segment.
	if t < 0.0:
		var pa := a - prev
		pa.y = 0.0
		if pa.length_squared() > 0.01:
			t = clampf(ap.dot(pa) / pa.length_squared(), -1.0, 0.0)
		else:
			t = 0.0

	return float(progress_steps) + clampf(t, -1.0, 1.0)


# Call when this car crosses the lap line. Returns true if the lap counts.
# Cars start past the line, already on lap 1, so even the first crossing has to
# come after most of a lap.
func try_register_lap() -> bool:
	var n := waypoints.size()
	var prog := get_race_progress()

	if n < 2:
		lap_crossings += 1
		return true

	if prog - progress_at_last_lap >= float(n) * LAP_MIN_FRACTION:
		lap_crossings += 1
		progress_at_last_lap = prog
		return true

	return false

	

func _ai_sort_wp(a: Node, b: Node) -> bool:
	var na_str := a.name.strip_edges().to_upper()
	var nb_str := b.name.strip_edges().to_upper()

	if na_str.begins_with("WP"):
		na_str = na_str.substr(2)
	if nb_str.begins_with("WP"):
		nb_str = nb_str.substr(2)

	var na := int(na_str) if na_str.is_valid_int() else 99999
	var nb := int(nb_str) if nb_str.is_valid_int() else 99999

	return na < nb
var _ai_smooth_steer := 0.0
var ai_wants_nitro := false
var _ai_nitro_roll := randf()
var _ai_overtake_hold_timer := 0.0


func _update_ai_inputs(delta: float) -> void:
	if ai == null:
		ai = CarAI.new(self)
	ai.update(delta)

func update_waypoint():
	if is_ai:
		_update_ai_waypoint()
	else:
		_update_player_waypoint()

func _find_nearest_car() -> CarController:
	var nearest: CarController = null
	var best_dist := 99999.0

	for body in get_tree().get_nodes_in_group("cars"):
		if body == self:
			continue
		if not (body is CarController):
			continue

		var cc := body as CarController
		var d := cc.global_position.distance_to(global_position)
		if d < best_dist:
			best_dist = d
			nearest = cc

	return nearest


func _find_closest_waypoint() -> int:
	var best := 0
	var best_dist := 999999.0
	for i in range(waypoints.size()):
		var d :int= waypoints[i].global_position.distance_to(global_position)
		if d < best_dist:
			best_dist = d
			best = i
	return best

func _update_player_waypoint():
	if waypoints.is_empty():
		return

	var wp := waypoints[current_wp] as Node3D

	var to_wp := wp.global_position - global_position
	to_wp.y = 0.0

	var dist := to_wp.length()

	# Slightly larger than before
	if dist < 25.0:
		current_wp = (current_wp + 1) % waypoints.size()
		return
		
func _update_ai_waypoint():
	# Waypoint advancing for AI cars is handled inside CarAI.update().
	pass

func distance_to_finish_line(lapline: Node3D) -> float:
	return global_position.distance_to(lapline.global_position)
	
func distance_to_next_wp() -> float:
	if waypoints.is_empty():
		return 0.0

	var wp := waypoints[current_wp] as Node3D
	return global_position.distance_to(wp.global_position)
func distance_travelled_in_current_lap() -> float:
	if waypoints.is_empty():
		return 0.0

	# Compute full lap length
	var lap_dist: float = 0.0
	for i in range(waypoints.size()):
		var a: Vector3 = waypoints[i].global_position
		var b: Vector3 = waypoints[(i + 1) % waypoints.size()].global_position
		lap_dist += a.distance_to(b)

	# Distance covered so far in this lap
	var dist: float = 0.0
	for i in range(current_wp):
		var a: Vector3 = waypoints[i].global_position
		var b: Vector3 = waypoints[(i + 1) % waypoints.size()].global_position
		dist += a.distance_to(b)

	# The loop above measured up to the next waypoint; the part the car
	# hasn't driven yet comes off (it used to be added on).
	var next_wp := waypoints[current_wp] as Node3D
	dist -= global_position.distance_to(next_wp.global_position)

	# Clamp to lap length
	return clamp(dist, 0.0, lap_dist)

func update_position_label() -> void:
	if not is_ai:
		return
	ensure_position_label()
	if position_label == null:
		return

	var show_label :bool= (
		Modes.mode == "Normal Race"
		or Modes.mode == "Duel"
		or Modes.mode == "Elimination"
	)

	position_label.visible = show_label

	if not show_label:
		return

	position_label.text = get_position_text()
func get_position_text() -> String:
	match race_position:
		1:
			return "1st"
		2:
			return "2nd"
		3:
			return "3rd"
		_:
			return str(race_position) + "th"
func ensure_position_label():
	if position_label != null:
		return

	position_label = Label3D.new()
	position_label.name = "PositionLabel"
	position_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	position_label.position = Vector3(0, 4.0, 0)
	position_label.pixel_size = 0.02
	position_label.modulate = Color.YELLOW
	position_label.text = "1st"

	add_child(position_label)


func update_engine_audio(delta: float, accel: float, speed_kmh: float) -> void:

	if not is_instance_valid(RevPlayer):
		return

	if not RevPlayer.playing:
		RevPlayer.play()

	engine_time += delta

	var p := get_engine_profile()

	var rpm_ratio: float = clamp((rpm - idle_rpm) / max(max_rpm - idle_rpm, 1.0), 0.0, 1.0)
	var load: float = clamp(accel, 0.0, 1.0)

	var target_pitch: float = audio_base_pitch * (0.55 + pow(rpm_ratio, p["curve"]) * p["pitch_range"])
	var target_db: float = lerp(p["idle_db"], p["load_db"], load)

	var idle_note: float = 0.0
	var combustion_note: float = 0.0
	var intake_note: float = 0.0
	var turbo_note: float = 0.0
	var blower_note: float = 0.0
	var flutter_note: float = 0.0

	var firing_rate: float = (rpm / 60.0) * (p["cylinders"] / 2.0)

	var fire: float = sin(engine_time * TAU * firing_rate)

	fire = sign(fire) * pow(abs(fire), 0.25)

	fire *= p["pulse_strength"]
	fire *= (1.0 - p["smoothness"] * 0.5)

	combustion_note += fire * 0.15

	match engine_type:

		EngineType.I4_NA:

			idle_note += sin(engine_time * 10.0) * 0.03
			intake_note += sin(engine_time * 35.0) * 0.04

		EngineType.I4_TURBO:

			idle_note += sin(engine_time * 12.0) * 0.04

			intake_note += sin(engine_time * 40.0) * 0.06
			intake_note += sin(engine_time * 20.0) * 0.04

		EngineType.I5_TURBO:

			idle_note += sin(engine_time * 11.0) * 0.08

			combustion_note += sin(engine_time * 43.0) * 0.18
			combustion_note += sin(engine_time * 23.0) * 0.15
			combustion_note += sin(engine_time * 11.0) * 0.12

		EngineType.I6_NA:

			idle_note += sin(engine_time * 18.0) * 0.01

			intake_note += sin(engine_time * 55.0) * 0.08
			intake_note += sin(engine_time * 90.0) * 0.04

		EngineType.I6_TURBO:

			intake_note += sin(engine_time * 60.0) * 0.10
			intake_note += sin(engine_time * 30.0) * 0.04

		EngineType.V6_NA:

			idle_note += sin(engine_time * 7.0) * 0.04

		EngineType.V6_SUPERCHARGED:

			idle_note += sin(engine_time * 8.0) * 0.05
			blower_note += rpm_ratio * 0.12

		EngineType.V8_LUXURY:

			idle_note += sin(engine_time * 4.0) * 0.01

		EngineType.V8_MUSCLE:

			idle_note += sin(engine_time * 4.0) * 0.15

			combustion_note += sin(engine_time * 6.0) * 0.25
			combustion_note += sin(engine_time * 3.0) * 0.20

		EngineType.V8_EXOTIC:

			combustion_note += sin(engine_time * 35.0) * 0.10
			combustion_note += sin(engine_time * 70.0) * 0.08

			intake_note += sin(engine_time * 120.0) * 0.05

		EngineType.V8_SUPERCHARGED:

			combustion_note += sin(engine_time * 14.0) * 0.10
			blower_note += rpm_ratio * 0.25

		EngineType.V10_EXOTIC:

			intake_note += sin(engine_time * 100.0) * 0.12
			intake_note += sin(engine_time * 180.0) * 0.08

		EngineType.V10_MUSCLE:

			idle_note += sin(engine_time * 3.5) * 0.20

			combustion_note += sin(engine_time * 5.0) * 0.22
			combustion_note += sin(engine_time * 2.5) * 0.18

		EngineType.V12_GT:

			intake_note += sin(engine_time * 120.0) * 0.02

		EngineType.V12_EXOTIC:

			intake_note += sin(engine_time * 150.0) * 0.06
			intake_note += sin(engine_time * 240.0) * 0.03

		EngineType.DIESEL_I6:

			idle_note += sin(engine_time * 2.8) * 0.12

			combustion_note += sin(engine_time * 2.8) * 0.18

		EngineType.DIESEL_V6:

			idle_note += sin(engine_time * 2.2) * 0.15

			combustion_note += sin(engine_time * 2.2) * 0.22

		EngineType.DIESEL_V8:

			idle_note += sin(engine_time * 1.7) * 0.20

			combustion_note += sin(engine_time * 1.7) * 0.30

	if has_turbo:

		var turbo_factor: float = pow(rpm_ratio, 2.0) * load

		turbo_note += turbo_factor * 0.45

		target_db += turbo_factor * 6.0

		if load < 0.05 and rpm_ratio > 0.60:
			flutter_note += sin(engine_time * 110.0) * 0.10
			flutter_note += sin(engine_time * 170.0) * 0.06

	if has_supercharger:

		var blower_factor: float = rpm_ratio

		blower_note += blower_factor * 0.60
		blower_note += sin(engine_time * 180.0) * blower_factor * 0.08

		target_db += blower_factor * 5.0

	target_pitch += load * p["throttle_response"] * (0.35 + rpm_ratio)

	target_pitch += combustion_note
	target_pitch += idle_note
	target_pitch += intake_note
	target_pitch += turbo_note
	target_pitch += blower_note
	target_pitch += flutter_note

	target_db += abs(combustion_note) * 4.0
	target_db += abs(idle_note) * 2.0
	target_db += abs(intake_note) * 2.0
	target_db += abs(turbo_note) * 2.0
	target_db += abs(blower_note) * 2.0

	if load > 0.90:
		target_pitch += pow(rpm_ratio, 1.5) * 0.20

	if load < 0.05:
		target_pitch -= rpm_ratio * 0.10

	if shifting:
		target_pitch *= 0.85

	if nitro_active:
		target_pitch += 0.35
		target_db += 4.0

	target_pitch = clamp(target_pitch, 0.50, 3.50)

	engine_pitch_smoothed = lerp(engine_pitch_smoothed, target_pitch, 1.0 - exp(-delta * 5.0))
	engine_volume_smoothed = lerp(engine_volume_smoothed, target_db, 1.0 - exp(-delta * 7.0))

	RevPlayer.pitch_scale = engine_pitch_smoothed

	if engine_type == EngineType.DIESEL_I6 or engine_type == EngineType.DIESEL_V6 or engine_type == EngineType.DIESEL_V8:
		RevPlayer.volume_db = clamp(engine_volume_smoothed, -40.0, 8.0)
	else:
		RevPlayer.volume_db = clamp(engine_volume_smoothed, -40.0, 6.0)
func _find_and_add_car_exceptions(node: Node) -> void:

	if Modes.mode == "Cop Chase":
		return

	for child in node.get_children():

		if child is CarController and child != self:
			add_collision_exception_with(child)

		if child.get_child_count() > 0:
			_find_and_add_car_exceptions(child)
func set_body_kit(kit: int) -> void:
	body_kit = kit

	var kit1 := get_node_or_null("ModelRoot/BodyKit1")
	var kit2 := get_node_or_null("ModelRoot/BodyKit2")

	if kit1:
		kit1.visible = false

	if kit2:
		kit2.visible = false

	if kit == 1 and kit1:
		kit1.visible = true

	elif kit == 2 and kit2:
		kit2.visible = true
func apply_material_recursive(node: Node) -> void:

	for child in node.get_children():

		if child is MeshInstance3D:

			if child.mesh == null:
				continue

			for i in range(child.mesh.get_surface_count()):

				var mat :BaseMaterial3D= child.mesh.surface_get_material(i)

				if mat is BaseMaterial3D:

					var new_mat := mat.duplicate()

					new_mat.metallic = 1.0
					new_mat.roughness = 0.05
					new_mat.specular = 1.0

					child.set_surface_override_material(i, new_mat)

		apply_material_recursive(child)
func get_engine_profile() -> Dictionary:

	match engine_type:

		EngineType.I4_NA:
			return {
				"curve": 1.2,
				"pitch_range": 1.2,
				"idle_db": -22.0,
				"load_db": -5.0,
				"throttle_response": 0.45,
				"cylinders": 4,
				"pulse_strength": 0.25,
				"smoothness": 0.70
			}

		EngineType.I4_TURBO:
			return {
				"curve": 1.0,
				"pitch_range": 1.6,
				"idle_db": -20.0,
				"load_db": -2.0,
				"throttle_response": 0.75,
				"cylinders": 4,
				"pulse_strength": 0.40,
				"smoothness": 0.55
			}

		EngineType.I5_TURBO:
			return {
				"curve": 0.9,
				"pitch_range": 1.8,
				"idle_db": -18.0,
				"load_db": 0.0,
				"throttle_response": 0.90,
				"cylinders": 5,
				"pulse_strength": 0.80,
				"smoothness": 0.30
			}

		EngineType.I6_NA:
			return {
				"curve": 1.5,
				"pitch_range": 1.9,
				"idle_db": -22.0,
				"load_db": -3.0,
				"throttle_response": 0.55,
				"cylinders": 6,
				"pulse_strength": 0.05,
				"smoothness": 1.00
			}

		EngineType.I6_TURBO:
			return {
				"curve": 1.3,
				"pitch_range": 2.0,
				"idle_db": -20.0,
				"load_db": -1.0,
				"throttle_response": 0.75,
				"cylinders": 6,
				"pulse_strength": 0.15,
				"smoothness": 0.90
			}

		EngineType.V6_NA:
			return {
				"curve": 1.1,
				"pitch_range": 1.5,
				"idle_db": -20.0,
				"load_db": -2.0,
				"throttle_response": 0.55,
				"cylinders": 6,
				"pulse_strength": 0.25,
				"smoothness": 0.80
			}

		EngineType.V6_SUPERCHARGED:
			return {
				"curve": 1.0,
				"pitch_range": 1.6,
				"idle_db": -18.0,
				"load_db": 1.0,
				"throttle_response": 0.90,
				"cylinders": 6,
				"pulse_strength": 0.25,
				"smoothness": 0.75
			}

		EngineType.V8_LUXURY:
			return {
				"curve": 2.0,
				"pitch_range": 0.40,
				"idle_db": -28.0,
				"load_db": -10.0,
				"throttle_response": 0.10,
				"cylinders": 8,
				"pulse_strength": 0.01,
				"smoothness": 1.00
			}

		EngineType.V8_MUSCLE:
			return {
				"curve": 0.8,
				"pitch_range": 0.9,
				"idle_db": -14.0,
				"load_db": 2.0,
				"throttle_response": 0.35,
				"cylinders": 8,
				"pulse_strength": 1.00,
				"smoothness": 0.15
			}

		EngineType.V8_EXOTIC:
			return {
				"curve": 1.5,
				"pitch_range": 2.4,
				"idle_db": -18.0,
				"load_db": 3.0,
				"throttle_response": 0.80,
				"cylinders": 8,
				"pulse_strength": 0.08,
				"smoothness": 0.95
			}

		EngineType.V8_SUPERCHARGED:
			return {
				"curve": 1.2,
				"pitch_range": 1.8,
				"idle_db": -16.0,
				"load_db": 4.0,
				"throttle_response": 0.90,
				"cylinders": 8,
				"pulse_strength": 0.20,
				"smoothness": 0.70
			}

		EngineType.V10_EXOTIC:
			return {
				"curve": 2.0,
				"pitch_range": 3.0,
				"idle_db": -16.0,
				"load_db": 6.0,
				"throttle_response": 1.00,
				"cylinders": 10,
				"pulse_strength": 0.03,
				"smoothness": 1.00
			}

		EngineType.V10_MUSCLE:
			return {
				"curve": 0.8,
				"pitch_range": 1.1,
				"idle_db": -10.0,
				"load_db": 5.0,
				"throttle_response": 0.40,
				"cylinders": 10,
				"pulse_strength": 1.20,
				"smoothness": 0.15
			}

		EngineType.V12_GT:
			return {
				"curve": 1.8,
				"pitch_range": 1.8,
				"idle_db": -22.0,
				"load_db": -1.0,
				"throttle_response": 0.30,
				"cylinders": 12,
				"pulse_strength": 0.01,
				"smoothness": 1.00
			}

		EngineType.V12_EXOTIC:
			return {
				"curve": 2.2,
				"pitch_range": 3.2,
				"idle_db": -15.0,
				"load_db": 7.0,
				"throttle_response": 0.95,
				"cylinders": 12,
				"pulse_strength": 0.02,
				"smoothness": 1.00
			}

		EngineType.DIESEL_I6:
			return {
				"curve": 0.6,
				"pitch_range": 0.50,
				"idle_db": -10.0,
				"load_db": 2.0,
				"throttle_response": 0.10,
				"cylinders": 6,
				"pulse_strength": 0.80,
				"smoothness": 0.25
			}

		EngineType.DIESEL_V6:
			return {
				"curve": 0.5,
				"pitch_range": 0.45,
				"idle_db": -9.0,
				"load_db": 3.0,
				"throttle_response": 0.10,
				"cylinders": 6,
				"pulse_strength": 1.00,
				"smoothness": 0.15
			}

		EngineType.DIESEL_V8:
			return {
				"curve": 0.4,
				"pitch_range": 0.25,
				"idle_db": -7.0,
				"load_db": 4.0,
				"throttle_response": 0.08,
				"cylinders": 8,
				"pulse_strength": 1.50,
				"smoothness": 0.05
			}

	return {}
