extends SceneTree
func _init():
	var cs: Node = (load("res://UI/car_select.gd") as GDScript).new()
	var cars: Node = (load("res://Autoload/cars.gd") as GDScript).new()
	var cups: Node = (load("res://Autoload/club_cups.gd") as GDScript).new()
	var out := {}
	for k in ["car_prices","car_sell_prices","car_colors","car_scene_paths","suv_list","muscle_list","compact_list","urban_list","sedans_list","torque_monsters_list","sports_roadster_list","sport_list","sport_racing_list","supercars_list","track_cars_list","suv","compact","muscle","torque_monsters","sedans","urban_racers","sports_roadster","sport","sport_racing","supercars","track_cars"]:
		out["cs." + k] = cs.get(k)
	for k in ["class_lists","car_scene_paths","radar_target_speeds","car_colors"]:
		out["cars." + k] = cars.get(k)
	for k in ["class_lists","cups","cup_titles","cash_rewards","cup_rewards","career_order"]:
		out["cups." + k] = cups.get(k)
	var bc: Node = (load("res://Cars/base_car.gd") as GDScript).new()
	for k in ["torque_character_values","stability_values","oversteer_values","engine_type_values","layout_values"]:
		out["bc." + k] = bc.get(k)
	var f := FileAccess.open("user://../survey.json", FileAccess.WRITE)
	print("SURVEY_JSON " + JSON.stringify(out, "", false).replace("\n"," "))
	quit()
