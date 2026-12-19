extends Node
var t := 0.0
var samples := []
var phys := 0.0
var track := "NewYork"
func _ready():
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: track = args[0]
	GameMode.game_mode = "Quick Race"
	Modes.mode = "Normal Race"
	Cars.selected_car = "res://Cars/ml_55.tscn"
	Cars.selected_car_name = "Kronstadt Atrocity"
	Cars.selected_class = "urban"
	TrackName.track_name = track
	add_child(load("res://Race/main.tscn").instantiate())
	Input.action_press("accelerate")
func _process(d):
	t += d
	if t > 6.0:
		samples.append(d * 1000.0)
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	if t > 24.0:
		var n := samples.size(); var a := 0.0
		for s in samples: a += s / n
		samples.sort(); samples.reverse()
		printerr("PROF %s fps=%.0f 1%%low=%.0f worst=%.0fms physics=%.1fms traffic=%d" % [track, 1000.0/a, 1000.0/samples[int(n*0.01)], samples[0], phys / n, get_tree().get_nodes_in_group("traffic").size()])
		get_viewport().get_texture().get_image().save_png("C:/Users/admin/AppData/Local/Temp/claude/s/351629187272/scratchpad/lowspec_%s.png" % track)
		get_tree().quit()
