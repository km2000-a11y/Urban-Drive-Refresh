extends Node

const LAN_LAPS_TO_WIN := 2
const TrafficDirectorScript := preload("res://Race/traffic_director.gd")
const SolidWalls := preload("res://Race/solid_walls.gd")

var lan_laps := 0
var lan_finished := false
var lan_winner_id := 0
var lan_lap_cooldown := false
var lan_ready_ids := {}
var lan_countdown_started := false
var lan_begin_received := false

var mode: String
var win_screen_radar: Node
var player_car: CarController
var race_started: bool = false
var is_lan := false
var career_progress: Dictionary = {}  # cup_id -> { "normal":false, "duel":false, "elimination":false, "radar":false }

var track_traffic := {
	"BogotaAirport": [
		"res://Cars/Traffic/lincoln_town_car.tscn",
		"res://Cars/Traffic/astro.tscn",
		"res://Cars/Traffic/nissan_micra.tscn",
		"res://Cars/Traffic/toyota_camry.tscn",
		"res://Cars/Traffic/corolla.tscn"
	],
	"Chernobyl": [
		"res://Cars/Traffic/c250_turbodiesel.tscn",
		"res://Cars/Traffic/lada_2107.tscn",
		"res://Cars/Traffic/niva.tscn",
		"res://Cars/Traffic/audi_100.tscn"
	],
	"AbuDhabi": [
		"res://Cars/Traffic/patrol.tscn",
		"res://Cars/Traffic/corolla.tscn",
		"res://Cars/Traffic/es350.tscn",
		"res://Cars/Traffic/toyota_camry.tscn"
	],
	"Split": [
		"res://Cars/Traffic/audi_100.tscn",
		"res://Cars/Traffic/volvo_940.tscn",
		"res://Cars/Traffic/c250_turbodiesel.tscn",
		"res://Cars/Traffic/corolla.tscn"
	],
	"NewYork": [
		"res://Cars/Traffic/lincoln_town_car.tscn",
		"res://Cars/Traffic/toyota_camry.tscn",
		"res://Cars/Traffic/es350.tscn",
		"res://Cars/Traffic/corolla.tscn"
	],
	"LasVegas": [
		"res://Cars/Traffic/sl500.tscn",
		"res://Cars/Traffic/es350.tscn",
		"res://Cars/Traffic/toyota_camry.tscn",
		"res://Cars/Traffic/lincoln_town_car.tscn"
	]
}

@onready var finish_flash := $FinishFlash
@onready var start_countdown :=$Start
@onready var leaderboard := $Leaderboard if has_node("Leaderboard") else null
@onready var normal_hud := $HUD
@onready var elimination_hud := $EliminationHud
@onready var cop_chase_hud := $CopChaseHud
@onready var cop_chase_ui := $CopChaseHud/Control
@onready var radar_target_label := $HUD/Control/RadarTargetLabel

func safe_get(node: Node, path: String) -> Node:
	if node and node.has_node(path):
		return node.get_node(path)
	return null

func _ready():
	is_lan = GameMode.game_mode == "Multi-Device"

	# В LAN режим не выбирается через меню, поэтому задаём его сами
	if is_lan and (Modes.mode == null or Modes.mode == ""):
		Modes.mode = "Normal Race"

	if Modes.mode == "Radar Race":
		MusicManager.play_race_music()
	start_countdown.countdown_finished.connect(_on_countdown_finished)

	mode = Modes.mode if Modes.mode != null else ""
	if mode == "":
		mode = "Normal Race"
	
	if not is_lan:
		Cars.load_color()
	career_progress = ClubCups.career_progress

	if has_node("EliminationWinScreen"):
		$EliminationWinScreen.visible = false

	if GameMode.game_mode == "Road Challenge":
		Modes.mode = "Normal Race"

	var track_name := TrackName.track_name

	if not TrackRegistry.tracks.has(track_name):
		push_error("Track not registered: " + track_name)
		return

	var track_file: String = TrackRegistry.tracks[track_name]
	var track_scene := load(track_file)

	if track_scene:
		var track_instance = track_scene.instantiate()
		track_instance.name = track_name
		SolidWalls.solidify(track_instance)   # hollow wall mesh -> solid blocks
		add_child(track_instance)
		_spread_ai_grid(track_instance)

		await get_tree().process_frame
		await get_tree().process_frame

		# Трафик только в одиночной игре: в LAN он не синхронизируется
		if not is_lan and Modes.mode != "Radar Race":
			_spawn_traffic(track_instance)
	else:
		push_error("Track file missing: " + track_file)
		return

	if is_lan:
		_spawn_lan_player()
	elif mode == "Duel":
		_setup_duel()
	elif mode.to_lower() == "normal race":
		_setup_normal_race()
	elif mode == "Elimination":
		_setup_elimination()
	elif mode == "Cop Chase":
		_setup_cop_chase()
	else:
		_spawn_player_free_drive()

	if mode == "Radar Race":
		var target := Cars.get_radar_target_speed()
		var formatted := _format_radar_speed(target)
		radar_target_label.text = "%s: %s" % [Localization.translate("target"), formatted]

		var ws_scene = load("res://UI/win_screen_radar.tscn")
		win_screen_radar = ws_scene.instantiate()
		add_child(win_screen_radar)
		win_screen_radar.visible = false
		radar_target_label.visible = true
	else:
		radar_target_label.visible = false

	finish_flash.visible = false
	if leaderboard:
		leaderboard.visible = false

	# Mini-map, wrong-way warning and the first-races controls card.
	var overlay := CanvasLayer.new()
	overlay.set_script(preload("res://UI/race_overlay.gd"))
	overlay.set("main_scene", self)
	overlay.name = "RaceOverlay"
	add_child(overlay)

func _start_mode_countdown(cars: Array):
	start_countdown.start_countdown(cars)

func _format_radar_speed(speed_kmh: float) -> String:
	var use_mph := SpeedSettings.SPEED_UNIT == "mph"

	if use_mph:
		var mph := speed_kmh * 0.621371
		return "%d mph" % mph
	else:
		return "%d km/h" % speed_kmh

func _process(delta):
	if not race_started:
		return

	match mode:
		"Duel":
			DuelManager.update_duel()

		"Radar Race":
			pass

		_:
			if mode.to_lower() == "normal race":
				if is_lan:
					if player_car and is_instance_valid(player_car):
						NormalRaceManager.update_race()
				else:
					NormalRaceManager.update_race()

			elif mode == "Elimination":
				EliminationManager.update_race()

			elif mode == "Cop Chase":
				CopChaseManager.update_chase(delta)

func _input(event):
	if event.is_action_pressed("pause_menu"):
		if has_node("PauseMenu"):
			$PauseMenu.toggle_pause()

# =========================================================
# SINGLE PLAYER MODES
# =========================================================

# The tracks' AI grid has rows 8 m apart (only ~3 m nose to tail) with the two
# cars of a row side by side, so the pack piled into each other at the start.
# Keep the front of the grid where it is, stretch the rows back towards the
# player (who starts ~36 m behind them), and stagger the second column half a
# row forward: each car is then 8 m behind the one before, in the other lane.
const AI_GRID_STRETCH := 2.0
const AI_GRID_ROW := 8.0   # the tracks' row spacing, before stretching

func _spread_ai_grid(track: Node) -> void:
	var player := track.get_node_or_null("SpawnPoint") as Node3D
	if player == null:
		return
	var fwd := -player.transform.basis.z.normalized()
	var points: Array[Node3D] = []
	var front := -INF
	for i in range(1, 8):
		var p := track.get_node_or_null("AISpawnPoint%d" % i) as Node3D
		if p:
			points.append(p)
			front = maxf(front, (p.position - player.position).dot(fwd))
	if points.is_empty():
		return
	var side := player.transform.basis.x.normalized()
	var lead_side := (points[0].position - player.position).dot(side)
	for p in points:
		var ahead := (p.position - player.position).dot(fwd)
		p.position += fwd * (ahead - front) * (AI_GRID_STRETCH - 1.0)
		if absf((p.position - player.position).dot(side) - lead_side) > 1.0:
			p.position += fwd * AI_GRID_ROW * AI_GRID_STRETCH * 0.5

func _spawn_player_free_drive():
	var path := Cars.selected_car
	if path == "":
		push_error("No player car selected!")
		return

	var scene := load(path)
	if scene == null:
		push_error("Player car scene missing: " + path)
		return

	player_car = scene.instantiate()
	add_child(player_car)

	if has_node("Speedometer"):
		get_node("Speedometer").target_car = player_car

	_apply_color_to_car(player_car, Cars.selected_color)

	var root := get_node(TrackName.track_name)

	var spawn := safe_get(root, "SpawnPoint")
	if spawn:
		player_car.global_transform = spawn.global_transform
	else:
		print("WARNING: Track has no SpawnPoint, using origin")
		player_car.global_transform.origin = Vector3.ZERO

	var radar_trap := safe_get(root, "RadarTrap")
	if radar_trap:
		if not radar_trap.is_connected("body_entered", Callable(self, "_on_radar_trap_body_entered")):
			radar_trap.body_entered.connect(_on_radar_trap_body_entered)
		print("RadarTrap connected from:", TrackName.track_name)
	else:
		print("No RadarTrap found in:", TrackName.track_name)

	_force_player_camera()

func _setup_duel():
	var root := get_node(TrackName.track_name)

	var psp := safe_get(root, "SpawnPoint")
	# The tracks name their AI grid slots AISpawnPoint1..7 (as normal race uses);
	# looking for a plain "AISpawnPoint" found nothing, so the opponent was
	# spawned on top of the player.
	var asp := safe_get(root, "AISpawnPoint1")
	if asp == null:
		asp = safe_get(root, "AISpawnPoint")

	DuelManager.player_spawn = psp.global_position if psp else Vector3.ZERO
	if asp:
		DuelManager.ai_spawn = asp.global_position
	elif psp:
		# No AI slot on this track: put the opponent in the next lane over.
		DuelManager.ai_spawn = psp.global_position + psp.global_transform.basis.x.normalized() * 6.4
	else:
		DuelManager.ai_spawn = Vector3(6.4, 0.0, 0.0)

	DuelManager.player_car_path = Cars.selected_car

	if GameMode.game_mode == "Club Cups":
		Cars.apply_championship_class(ChampionshipState.active_cup)

		var cup_id := ChampionshipState.active_cup
		var filtered := ClubCups.get_available_cars(cup_id)

		if filtered.size() > 0:
			var chosen := filtered[randi() % filtered.size()]
			DuelManager.ai_car_path = Cars.car_scene_paths[chosen]
			Cars.selected_ai_car_name = chosen
		else:
			DuelManager.ai_car_path = Cars.selected_car
	else:
		DuelManager.ai_car_path = Cars.selected_ai_car if Cars.selected_ai_car != "" else Cars.selected_car

	DuelManager.main_scene = self
	# spawn_duel() awaits frames and starts the countdown itself,
	# so wait for it instead of reading a car that doesn't exist yet.
	await DuelManager.spawn_duel(self)

	player_car = DuelManager.player_car
	var model_root := player_car.get_node_or_null("ModelRoot")

	if model_root and (
		model_root.has_node("BodyKit1")
		or model_root.has_node("BodyKit2")
	):
		_apply_bodykit_to_car(player_car)
	_force_player_camera()

func _setup_normal_race():
	if not is_lan:
		if player_car:
			player_car.queue_free()
		player_car = null

	var root := get_node(TrackName.track_name)

	var spawn := safe_get(root, "SpawnPoint")
	NormalRaceManager.player_spawn = spawn.global_position if spawn else Vector3.ZERO
	NormalRaceManager.player_car_path = Cars.selected_car

	NormalRaceManager.ai_spawns = []
	for i in range(1, 8):
		var ai_sp := safe_get(root, "AISpawnPoint" + str(i))
		NormalRaceManager.ai_spawns.append(ai_sp.global_position if ai_sp else NormalRaceManager.player_spawn)

	Cars.apply_championship_class(ChampionshipState.active_cup)
	print("Selected class for championship:", Cars.selected_class)

	if GameMode.game_mode == "Club Cups":
		var filtered_names = ClubCups.get_available_cars(ChampionshipState.active_cup)
		var filtered_paths = []

		for name in filtered_names:
			if Cars.car_scene_paths.has(name):
				filtered_paths.append(Cars.car_scene_paths[name])
			else:
				print("WARNING: No scene path for:", name)

		NormalRaceManager.ai_car_paths = filtered_paths
	else:
		NormalRaceManager.ai_car_paths = Cars.get_ai_paths_for_class(Cars.selected_class)

	if not start_countdown.countdown_finished.is_connected(NormalRaceManager.on_countdown_finished):
		start_countdown.countdown_finished.connect(NormalRaceManager.on_countdown_finished)

	# spawn_race() awaits frames and starts the countdown itself.
	await NormalRaceManager.spawn_race(self)

	player_car = NormalRaceManager.player_car
	if player_car and (
		player_car.find_child("BodyKit1", true, false)
		or player_car.find_child("BodyKit2", true, false)
	):
		_apply_bodykit_to_car(player_car)

	_force_player_camera()

func _setup_elimination():
	if player_car:
		player_car.queue_free()
	player_car = null

	normal_hud.visible = false

	var root := get_node(TrackName.track_name)

	var spawn := safe_get(root, "SpawnPoint")
	EliminationManager.player_spawn = spawn.global_position if spawn else Vector3.ZERO

	EliminationManager.ai_spawns = []
	for i in range(1, 8):
		var ai_sp := safe_get(root, "AISpawnPoint" + str(i))
		EliminationManager.ai_spawns.append(ai_sp.global_position if ai_sp else EliminationManager.player_spawn)

	EliminationManager.player_car_path = Cars.selected_car

	if GameMode.game_mode == "Club Cups":
		Cars.apply_championship_class(ChampionshipState.active_cup)

		var cup_id := ChampionshipState.active_cup
		EliminationManager.ai_car_paths = ClubCups.get_available_cars(cup_id)
	else:
		EliminationManager.ai_car_paths = Cars.get_ai_paths_for_class(Cars.selected_class)

	var hud_scene := load("res://UI/elimination_hud.tscn")
	var hud: CanvasLayer = hud_scene.instantiate()
	hud.visible = false
	add_child(hud)

	EliminationManager.hud = hud
	EliminationManager.main_scene = self

	EliminationManager.connect("player_eliminated", _on_player_eliminated)
	EliminationManager.connect("elimination_win", _on_elimination_win)

	if not start_countdown.countdown_finished.is_connected(EliminationManager.on_countdown_finished):
		start_countdown.countdown_finished.connect(EliminationManager.on_countdown_finished)

	# spawn_race() awaits frames and starts the countdown itself.
	await EliminationManager.spawn_race(self)

	player_car = EliminationManager.player_car
	
	if player_car and (
		player_car.find_child("BodyKit1", true, false)
		or player_car.find_child("BodyKit2", true, false)
	):
		_apply_bodykit_to_car(player_car)
	_force_player_camera()

func _on_elimination_countdown_finished():
	if EliminationManager.hud:
		EliminationManager.hud.visible = true

func _on_player_eliminated():
	show_finish(false)

func _on_elimination_win(car):
	show_finish(true)
var _cop_chase_ready_for_win := false


func _setup_cop_chase() -> void:
	_cop_chase_ready_for_win = false

	if player_car:
		player_car.queue_free()
	player_car = null

	normal_hud.visible = false
	elimination_hud.visible = false
	cop_chase_hud.visible = false

	CopChaseManager.player_car_path = Cars.selected_car
	CopChaseManager.main_scene = self
	CopChaseManager.hud = cop_chase_hud

	if not CopChaseManager.chase_failed.is_connected(_on_chase_failed):
		CopChaseManager.chase_failed.connect(_on_chase_failed)

	if not CopChaseManager.chase_completed.is_connected(_on_chase_completed):
		CopChaseManager.chase_completed.connect(_on_chase_completed)

	if not CopChaseManager.time_left_updated.is_connected(_on_chase_timer_updated):
		CopChaseManager.time_left_updated.connect(_on_chase_timer_updated)

	if not start_countdown.countdown_finished.is_connected(CopChaseManager.on_countdown_finished):
		start_countdown.countdown_finished.connect(CopChaseManager.on_countdown_finished)

	if not start_countdown.countdown_finished.is_connected(_on_cop_chase_countdown_finished):
		start_countdown.countdown_finished.connect(_on_cop_chase_countdown_finished)

	_connect_cop_chase_lapline()

	await CopChaseManager.spawn_chase(self)

	player_car = CopChaseManager.player_car

	if player_car and (
		player_car.find_child("BodyKit1", true, false)
		or player_car.find_child("BodyKit2", true, false)
	):
		_apply_bodykit_to_car(player_car)

	_force_player_camera()


func _connect_cop_chase_lapline() -> void:
	var root := get_node_or_null(TrackName.track_name)
	if root == null:
		push_warning("Track root not found for LapLine: " + str(TrackName.track_name))
		return

	var lapline := root.find_child("LapLine", true, false)
	if lapline is Area3D:
		if not lapline.body_entered.is_connected(_on_cop_chase_lapline_entered):
			lapline.body_entered.connect(_on_cop_chase_lapline_entered)
	else:
		push_warning("LapLine (Area3D) not found on track: " + str(TrackName.track_name))


func _on_cop_chase_lapline_entered(body: Node) -> void:
	if mode != "Cop Chase" or not _cop_chase_ready_for_win:
		return

	var car := body
	while car != null and not (car is CarController):
		car = car.get_parent()

	if car is CarController and car == player_car:
		_cop_chase_ready_for_win = false
		cop_chase_finish_lap(car)


func _on_cop_chase_countdown_finished() -> void:
	if cop_chase_hud:
		cop_chase_hud.visible = true
	_cop_chase_ready_for_win = false
	await get_tree().create_timer(1.5).timeout
	if mode == "Cop Chase" and CopChaseManager.chase_active:
		_cop_chase_ready_for_win = true
func _on_chase_failed():
	show_finish(false)

func _on_chase_completed():
	show_finish(true)

func _on_chase_timer_updated(time_left):
	if time_left < 10.0:
		cop_chase_ui.modulate = Color(1, 0.3, 0.3)
	else:
		cop_chase_ui.modulate = Color(1, 1, 1)



# =========================================================
# COMMON
# =========================================================

func _force_player_camera():
	if not player_car:
		return

	for node in get_tree().get_nodes_in_group("cars"):
		if node is CarController and node != player_car:
			if node.has_node("Camera3D"):
				node.get_node("Camera3D").current = false

	if player_car.has_node("Camera3D"):
		player_car.get_node("Camera3D").current = true

	# The speedometer needs the car for its RPM bar range.
	if has_node("Speedometer"):
		get_node("Speedometer").target_car = player_car

func _apply_color_to_car(car: Node, color: Color) -> void:  
	var body := car.get_node_or_null("ModelRoot/Body")  
	if body == null:  
		push_warning("Не найден ModelRoot/Body у машины: " + car.name)  
		return  
	_apply_color_recursive(body, color)  
func _apply_color_recursive(node: Node, color: Color) -> void:  
	if node is MeshInstance3D:  
		var mesh_instance := node as MeshInstance3D  
		if mesh_instance.material_override is BaseMaterial3D:  
			var override_copy :=  mesh_instance.material_override.duplicate() as BaseMaterial3D  
			override_copy.albedo_color = color  
			mesh_instance.material_override = override_copy  
		elif mesh_instance.mesh != null:  
			for surface in range(mesh_instance.mesh.get_surface_count()):  
				var active_material := mesh_instance.get_active_material(surface)  
				if active_material is BaseMaterial3D:  
					var surface_copy := active_material.duplicate() as BaseMaterial3D  
					surface_copy.albedo_color = color  
					mesh_instance.set_surface_override_material(surface, surface_copy)  
	for child in node.get_children():  
		_apply_color_recursive(child, color)

func _on_radar_trap_body_entered(body):
	if mode != "Radar Race":
		return

	var car = body
	while car and not (car is CarController):
		car = car.get_parent()

	if car is CarController:
		var speed := int(round(car.velocity.length() * 3.6))
		var target_speed: int = Cars.get_radar_target_speed()
		var success := speed >= target_speed

		player_car.controls_enabled = false
		player_car.race_finished = true
		win_screen_radar.show_win(success)

		if success and GameMode.game_mode == "Club Cups":
			_update_career_progress()
			ClubCups.save_progress()

		MusicManager.stop_music()

	finish_flash.flash()

func _fix_wrong_way(car: CarController, root: Node):
	if car == null:
		print("Cannot fix direction: car is null")
		return

	var wp1 := safe_get(root, "Waypoints/WP1")
	if wp1 == null:
		print("No WP1 in this track, skipping direction fix")
		return

	var dir: Vector3 = (wp1.global_position - car.global_position).normalized()
	if dir.length() < 0.1:
		dir = Vector3.FORWARD

	var up := Vector3.UP
	var right := up.cross(dir).normalized()
	var forward := dir

	var basis := Basis(right, up, forward)
	car.global_transform.basis = basis
	print("AI direction forced using basis")

func disable_all_ai():
	for node in get_tree().get_nodes_in_group("cars"):
		if node is CarController:
			node.is_ai = false

func _screech_to_halt():
	for node in get_tree().get_nodes_in_group("cars"):
		if node is CarController:
			node.controls_enabled = false
			node.hard_frozen = true
			node.velocity = Vector3.ZERO

func show_finish(player_won: bool):
	print("SHOW FINISH CALLED")
	print("PLAYER WON =", player_won)
	print("GAME MODE =", GameMode.game_mode)
	finish_flash.visible = true
	finish_flash.flash()

	_screech_to_halt()
	MusicManager.stop_music()

	# Do NOT override Duel, Elimination, Cop Chase, Club Cups, Radar Race
	if GameMode.game_mode == "Road Challenge":
		if GameMode.game_mode == "Free Race":
			pass  # free race stays free race
		elif Modes.mode == "Normal Race":
			Modes.mode = "Normal Race"  # Road Challenge race
		else:
			# Any other mode should NOT be treated as Road Challenge
			GameMode.game_mode = Modes.mode
	# Club Cups reward logic stays here
	if player_won and GameMode.game_mode == "Club Cups":
		_update_career_progress()
		ClubCups.save_progress()
		var cup_id := ChampionshipState.active_cup
		var cup_data = ClubCups.career_progress.get(cup_id, {})
		var completed = cup_data["normal"] and cup_data["duel"] and cup_data["elimination"] and cup_data["radar"]
		if completed:
			_show_championship_reward(cup_id)
			ClubCups.complete_cup(cup_id)
			ClubCups.save_progress()

	# Let the finish moment land before the results card covers the screen.
	# (Real-time timer, so it isn't affected by pausing physics.)
	await get_tree().create_timer(1.2, true, false, true).timeout

	# Leaderboard ALWAYS shows in Free Race and Normal Race
	if leaderboard:
		leaderboard.visible = true
		leaderboard.show_results(player_won)

		if player_won:
			print("YOU WIN!")
		else:
			print("YOU LOSE!")

func _show_championship_reward(cup_id: String):
	var reward_car := ""
	var reward_cash := 0

	if ClubCups.cup_rewards.has(cup_id):
		reward_car = ClubCups.cup_rewards[cup_id]

	if ClubCups.cash_rewards.has(cup_id):
		reward_cash = ClubCups.cash_rewards[cup_id]

	if leaderboard:
		leaderboard.show_reward(
			Localization.translate("championship_completed") + "\n" +
			Localization.translate("reward_car") + ": " + reward_car + "\n" +
			Localization.translate("cash_reward") + ": $" + str(reward_cash)
		)

func _face_away_from_lap_line(car: CarController, root: Node):
	var lap_line := safe_get(root, "LapLine")
	if lap_line == null:
		print("No LapLine found in track:", TrackName.track_name)
		return

	var forward: Vector3 = lap_line.global_transform.basis.z.normalized()
	var away := -forward

	var target_pos := car.global_position + away
	car.look_at(target_pos, Vector3.UP)

func _update_career_progress():
	print("UPDATE CAREER PROGRESS CALLED")

	var cup_id = ChampionshipState.active_cup

	if not career_progress.has(cup_id):
		career_progress[cup_id] = {
	"normal": false,
	"duel": false,
	"elimination": false,
	"radar": false,
	"cop_chase": false
}

	match mode:
		"Normal Race":
			career_progress[cup_id]["normal"] = true

		"Duel":
			career_progress[cup_id]["duel"] = true

		"Elimination":
			career_progress[cup_id]["elimination"] = true

		"Radar Race":
			career_progress[cup_id]["radar"] = true
		"Cop Chase":
			career_progress[cup_id]["cop_chase"] = true

func _on_countdown_finished():
	race_started = true
	MusicManager.play_race_music()

# =========================================================
# TRAFFIC (только одиночная игра)
# =========================================================

# Density and keeping traffic around the player live in Scripts/traffic_director.gd.
func _spawn_traffic(track: Node) -> void:
	var wp_root := safe_get(track, "Waypoints") as Node3D
	if wp_root == null:
		return
	var spawn_point := safe_get(track, "SpawnPoint") as Node3D
	var start_pos := spawn_point.global_position if spawn_point else wp_root.global_position

	var director := TrafficDirectorScript.new()
	director.name = "TrafficDirector"
	add_child(director)
	director.setup(self, wp_root, start_pos)

func get_random_traffic_path() -> String:
	var track_name := TrackName.track_name

	if not track_traffic.has(track_name):
		return "res://Cars/Traffic/toyota_camry.tscn"

	var cars: Array = track_traffic[track_name]

	return cars[randi() % cars.size()]

# =========================================================
# LAN / MULTIPLAYER
# =========================================================

func _spawn_lan_player():
	var path := Cars.selected_car
	var my_id := multiplayer.get_unique_id()
	var scene := load(path)
	if scene == null:
		push_error("Player car scene missing: " + path)
		return

	player_car = scene.instantiate()
	player_car.name = str(my_id)

	setup_multiplayer_sync(player_car)
	player_car.set_multiplayer_authority(my_id)
	add_child(player_car, true)
	_apply_color_to_car(player_car, Cars.selected_color)

	var root := get_node(TrackName.track_name)
	var spawn = safe_get(root, "SpawnPoint")
	if spawn:
		var t: Transform3D = spawn.global_transform
		if my_id == 1:
			t.origin -= spawn.global_transform.basis.x * 3.0
		player_car.global_transform = t

	_force_player_camera()

	var c := Cars.selected_color
	rpc("spawn_remote_player", my_id, path, c.r, c.g, c.b)

	_setup_lan_race(root)
	player_car.controls_enabled = false
	print("Spawned local LAN player:", my_id)
	_send_ready_loop()

# Повторяем "готов", пока не придёт команда начать отсчёт.
func _send_ready_loop():
	while not lan_begin_received:
		if not is_inside_tree():
			return
		rpc_id(1, "lan_player_ready")
		await get_tree().create_timer(1.0).timeout

@rpc("any_peer", "call_local", "reliable")
func lan_player_ready():
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if id == 0:
		id = 1
	lan_ready_ids[id] = true
	var expected := multiplayer.get_peers().size() + 1
	if not lan_countdown_started and lan_ready_ids.size() >= expected:
		lan_countdown_started = true
		rpc("lan_begin_countdown")

@rpc("authority", "call_local", "reliable")
func lan_begin_countdown():
	if lan_begin_received:
		return
	lan_begin_received = true

	if not is_instance_valid(player_car):
		return

	# Повторно объявляем свою машину: к этому моменту все уже загрузились.
	var c := Cars.selected_color
	rpc("spawn_remote_player", multiplayer.get_unique_id(), Cars.selected_car, c.r, c.g, c.b)

	player_car.controls_enabled = false
	if not start_countdown.is_connected("countdown_finished", _on_lan_countdown_finished):
		start_countdown.connect("countdown_finished", _on_lan_countdown_finished)
	start_countdown.start_countdown([player_car])

func _on_lan_countdown_finished():
	print("LAN countdown finished")
	race_started = true
	if is_instance_valid(player_car):
		player_car.controls_enabled = true

func _setup_lan_race(root: Node):
	# Waypoints let the car validate laps (see CarController.try_register_lap).
	var wp_root := root.find_child("Waypoints", true, false)
	if wp_root and is_instance_valid(player_car):
		player_car.set_waypoints(wp_root)

	var lapline := root.find_child("LapLine", true, false)
	if lapline is Area3D:
		lapline.body_entered.connect(_on_lan_lapline_entered)
	else:
		push_warning("LapLine (Area3D) not found on track")

func _on_lan_lapline_entered(body):
	if not race_started or lan_finished or lan_lap_cooldown or body != player_car:
		return
	if not player_car.try_register_lap():
		return
	lan_lap_cooldown = true
	lan_laps += 1
	print("Lap ", lan_laps, "/", LAN_LAPS_TO_WIN)
	if lan_laps >= LAN_LAPS_TO_WIN:
		lan_finished = true
		rpc_id(1, "lan_report_finish")
	await get_tree().create_timer(0.8).timeout
	lan_lap_cooldown = false

@rpc("any_peer", "call_local", "reliable")
func lan_report_finish():
	if not multiplayer.is_server() or lan_winner_id != 0:
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	lan_winner_id = sender
	rpc("lan_race_over", sender)

@rpc("authority", "call_local", "reliable")
func lan_race_over(winner_id: int):
	lan_finished = true
	lan_winner_id = winner_id
	if player_car and is_instance_valid(player_car):
		player_car.controls_enabled = false

	var label := Label.new()
	if winner_id == multiplayer.get_unique_id():
		label.text = "YOU WIN!"
	else:
		label.text = "YOU LOSE (winner: %d)" % winner_id
	label.add_theme_font_size_override("font_size", 64)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var layer := CanvasLayer.new()
	layer.add_child(label)
	add_child(layer)

@rpc("any_peer", "reliable")
func spawn_remote_player(id: int, car_path: String, cr: float, cg: float, cb: float):
	if has_node(str(id)):
		_apply_color_to_car(get_node(str(id)), Color(cr, cg, cb))
		return

	var scene := load(car_path)

	if scene == null:
		push_error("Remote car scene missing: " + car_path)
		return

	var car = scene.instantiate()
	car.name = str(id)

	setup_multiplayer_sync(car)
	car.set_multiplayer_authority(id)

	var root := get_node(TrackName.track_name)
	var spawn = safe_get(root, "SpawnPoint")
	var t := Transform3D.IDENTITY

	if spawn:
		t = spawn.global_transform

		if id == 1:
			t.origin -= spawn.global_transform.basis.x * 3.0

	add_child(car, true)

	car.global_transform = t

	# WAIT UNTIL THE CAR FINISHES ITS OWN READY CODE
	await get_tree().process_frame
	await get_tree().process_frame

	_apply_color_to_car(
		car,
		Color(cr, cg, cb)
	)

	var cam := car.get_node_or_null("Camera3D") as Camera3D

	if cam:
		cam.current = false

	_force_player_camera()

	print("Applied LAN color:",
		Color(cr, cg, cb),
		"to",
		id
	)
func setup_multiplayer_sync(car_node: Node3D):
	if car_node.has_node("MultiplayerSynchronizer"):
		return
	var sync = MultiplayerSynchronizer.new()
	sync.name = "MultiplayerSynchronizer"
	var config = SceneReplicationConfig.new()
	config.add_property(":sync_transform")
	config.add_property(":sync_velocity")
	sync.replication_config = config
	car_node.add_child(sync)
func _apply_bodykit_to_car(car: Node) -> void:
	if car == null or not is_instance_valid(car):
		return

	var model_root := car.get_node_or_null("ModelRoot")
	if model_root == null:
		return

	if not model_root.has_node("BodyKit1") and not model_root.has_node("BodyKit2"):
		return

	var kit1 := model_root.get_node_or_null("BodyKit1") as Node3D
	var kit2 := model_root.get_node_or_null("BodyKit2") as Node3D

	if kit1 != null:
		kit1.visible = false
	if kit2 != null:
		kit2.visible = false

	var car_name: String = Cars.selected_car_name
	if car_name == "":
		return

	var active_kit: int = 0
	if Cars.unlocked_cars.has(car_name):
		var entry = Cars.unlocked_cars[car_name]
		if entry is Dictionary:
			active_kit = int(entry.get("body_kit", 0))
		elif entry != null and "body_kit" in entry:
			active_kit = int(entry.body_kit)

	if active_kit == 1 and kit1 != null:
		kit1.visible = true
	elif active_kit == 2 and kit2 != null:
		kit2.visible = true
func show_results(player_won: bool):

	if leaderboard:
		leaderboard.visible = true
		leaderboard.show_results(player_won)
func cop_chase_finish_lap(car: CarController) -> void:

	if mode != "Cop Chase":
		return

	if not CopChaseManager.chase_active:
		return

	if car != player_car:
		return

	# The chase needs a real lap, even for the first crossing.
	if not car.try_register_lap(false):
		return

	CopChaseManager.player_completed_lap()
