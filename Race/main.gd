extends Node

const LAN_LAPS_TO_WIN := 2
const TrafficDirectorScript := preload("res://Race/traffic_director.gd")
const ObstaclesScript := preload("res://Race/obstacles.gd")
const SolidWalls := preload("res://Race/solid_walls.gd")
const StartGrid := preload("res://Race/start_grid.gd")

var lan_laps := 0   # completed laps
var lan_finished := false
var lan_winner_id := 0
var lan_lap_cooldown := false
var lan_ready_ids := {}
var lan_countdown_started := false
var lan_begin_received := false

var mode: String
var player_car: CarController
var race_started: bool = false
var is_lan := false

# Built by tools/car_generator/traffic.py from the designs in traffic_specs.py.
var track_traffic := {
	"BogotaAirport": [
		"res://Cars/Traffic/honda_odyssey_2008.tscn",
		"res://Cars/Traffic/ford_taurus_2001.tscn",
		"res://Cars/Traffic/chevrolet_malibu_2004.tscn",
		"res://Cars/Traffic/lincoln_town_car_2003.tscn",
		"res://Cars/Traffic/gmc_safari_1996.tscn"
	],
	"Chernobyl": [
		"res://Cars/Traffic/lada_2107_1989.tscn",
		"res://Cars/Traffic/mercedes_230e_1982.tscn",
		"res://Cars/Traffic/audi_100_avant_1992.tscn",
		"res://Cars/Traffic/gaz_24_volga_1978.tscn",
		"res://Cars/Traffic/volvo_240_1985.tscn"
	],
	"AbuDhabi": [
		"res://Cars/Traffic/nissan_patrol_2004.tscn",
		"res://Cars/Traffic/toyota_camry_2002.tscn",
		"res://Cars/Traffic/lexus_es_2012.tscn",
		"res://Cars/Traffic/bmw_5_series_2008.tscn",
		"res://Cars/Traffic/toyota_land_cruiser_2009.tscn"
	],
	"Split": [
		"res://Cars/Traffic/vw_passat_2002.tscn",
		"res://Cars/Traffic/vw_golf_1997.tscn",
		"res://Cars/Traffic/audi_a4_1998.tscn",
		"res://Cars/Traffic/bmw_5_touring_2001.tscn",
		"res://Cars/Traffic/mercedes_e_class_1997.tscn"
	],
	"NewYork": [
		"res://Cars/Traffic/ford_fusion_2008.tscn",
		"res://Cars/Traffic/ford_crown_victoria_2002.tscn",
		"res://Cars/Traffic/chevrolet_silverado_2001.tscn",
		"res://Cars/Traffic/lexus_ls_2004.tscn",
		"res://Cars/Traffic/acura_tl_2009.tscn"
	],
	"LasVegas": [
		"res://Cars/Traffic/mercedes_sl_1996.tscn",
		"res://Cars/Traffic/lexus_sc_2003.tscn",
		"res://Cars/Traffic/lincoln_continental_1997.tscn",
		"res://Cars/Traffic/jaguar_x_type_2002.tscn",
		"res://Cars/Traffic/cadillac_deville_1999.tscn"
	],
	"Miami": [
		"res://Cars/Traffic/cadillac_deville_1999.tscn",
		"res://Cars/Traffic/porsche_boxster_1996.tscn",
		"res://Cars/Traffic/mercedes_slk_2001.tscn",
		"res://Cars/Traffic/ford_ranger_1998.tscn",
		"res://Cars/Traffic/toyota_pickup_1991.tscn"
	],
	"Paris": [
		"res://Cars/Traffic/peugeot_306_2002.tscn",
		"res://Cars/Traffic/renault_clio_1998.tscn",
		"res://Cars/Traffic/renault_9_1982.tscn",
		"res://Cars/Traffic/peugeot_607_2003.tscn",
		"res://Cars/Traffic/toyota_yaris_2006.tscn"
	],
	"USASpeedway": [
		"res://Cars/Traffic/nascar_monte_carlo_2005.tscn",
		"res://Cars/Traffic/nascar_taurus_1998.tscn",
		"res://Cars/Traffic/nascar_intrepid_2000.tscn",
		"res://Cars/Traffic/nascar_fusion_2007.tscn",
		"res://Cars/Traffic/nascar_camry_1996.tscn"
	],
	"London": [
		"res://Cars/Traffic/ford_fiesta_2003.tscn",
		"res://Cars/Traffic/rover_75_2001.tscn",
		"res://Cars/Traffic/jaguar_x_type_2002.tscn",
		"res://Cars/Traffic/ford_mondeo_2001.tscn",
		"res://Cars/Traffic/toyota_avensis_2005.tscn",
		"res://Cars/Traffic/audi_a6_1997.tscn"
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

	if has_node("EliminationWinScreen"):
		$EliminationWinScreen.visible = false
	elimination_hud.visible = Modes.mode == "Elimination"
	cop_chase_hud.visible = false   # shown when its countdown ends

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
		# Start grid along the road: the player just past the lap line, already on
		# lap 1, opponents further ahead. Radar Race and free drive keep the track's spot.
		if is_lan:
			StartGrid.arrange(track_instance, 0)
		elif mode == "Duel":
			StartGrid.arrange(track_instance, 1)
		elif mode == "Cop Chase":
			StartGrid.arrange(track_instance, 7, StartGrid.COP_CHASE_GAP, StartGrid.COP_CHASE_GAP)
		elif mode.to_lower() == "normal race" or mode == "Elimination":
			StartGrid.arrange(track_instance)

		await get_tree().process_frame
		await get_tree().process_frame

		# Ramp trucks and things to smash. A radar run is a clean straight: no ramps there.
		var obstacles := ObstaclesScript.new()
		obstacles.name = "Obstacles"
		add_child(obstacles)
		obstacles.setup(track_instance, track_name, Modes.mode != "Radar Race", is_lan)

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

		radar_target_label.visible = true
		normal_hud.info_panel.visible = false   # no laps or places here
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
	DuelManager.player_spawn_basis = psp.global_basis if psp else Basis.IDENTITY
	DuelManager.ai_spawn_basis = asp.global_basis if asp else DuelManager.player_spawn_basis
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
		if success:
			_complete_career_event()
		leaderboard.show_radar_result(success, _format_radar_speed(speed), _format_radar_speed(target_speed))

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
	if player_won:
		_complete_career_event()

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

# A career race was won: record it and, if it decides the championship, show the prizes.
func _complete_career_event() -> void:
	if GameMode.game_mode != "Club Cups" or ChampionshipState.active_cup == "":
		return
	var cup_id := ChampionshipState.active_cup
	if ClubCups.complete_event(cup_id, ChampionshipState.active_event) and leaderboard:
		var text := Localization.translate("championship_completed") + "   ·   "
		if ClubCups.cup_rewards.has(cup_id):
			text += Localization.translate("reward_car") + ": " + ClubCups.cup_rewards[cup_id] + "   ·   "
		text += Localization.translate("cash_reward") + ": " + preload("res://UI/menu_kit.gd").money(ClubCups.cash_rewards.get(cup_id, 0))
		leaderboard.show_reward(text)

func _face_away_from_lap_line(car: CarController, root: Node):
	var lap_line := safe_get(root, "LapLine")
	if lap_line == null:
		print("No LapLine found in track:", TrackName.track_name)
		return

	var forward: Vector3 = lap_line.global_transform.basis.z.normalized()
	var away := -forward

	var target_pos := car.global_position + away
	car.look_at(target_pos, Vector3.UP)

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
	# Keep the whole start grid clear, not just the player's slot.
	var grid := PackedVector3Array()
	for slot in ["SpawnPoint", "AISpawnPoint1", "AISpawnPoint2", "AISpawnPoint3", "AISpawnPoint4",
			"AISpawnPoint5", "AISpawnPoint6", "AISpawnPoint7"]:
		var node := safe_get(track, slot) as Node3D
		if node:
			grid.append(node.global_position)
	if grid.is_empty():
		grid.append(wp_root.global_position)

	var director := TrafficDirectorScript.new()
	director.name = "TrafficDirector"
	add_child(director)
	director.setup(self, wp_root, grid)

func get_random_traffic_path() -> String:
	var track_name := TrackName.track_name

	if not track_traffic.has(track_name):
		return "res://Cars/Traffic/toyota_camry_2002.tscn"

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
	config.add_property(":nos_flow")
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

	if not car.try_register_lap():
		return

	CopChaseManager.player_completed_lap()
