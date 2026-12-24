extends CanvasLayer
# Career home: where to go on the left, how the career is going on the right.

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")

func _ready() -> void:
	MusicManager.play_menu_music()
	ClubCups.load_progress()
	GameMode.game_mode = "Club Cups"
	ChampionshipState.reset()

	var root := Kit.screen(self, Kit.tr_key("career_mode"), _on_back_btn_pressed)
	Kit.add_balance(root)

	var menu := Kit.vbox(12)
	root.add_child(menu)
	HudStyle.place(menu, 0.0, 0.0, 440, 300, Kit.MARGIN, 120)
	for entry in [
		["Championships", "championships", _on_championships_pressed],
		["Garage", "garage", _on_garage_pressed],
		["CarDealership", "car_dealership", _on_car_dealership_pressed],
	]:
		var b := Kit.button(Kit.tr_key(entry[1]), entry[2], 26, entry[0] == "Championships")
		b.name = entry[0]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 64
		menu.add_child(b)
	(menu.get_child(0) as Button).grab_focus()

	var card := Kit.card(28)
	root.add_child(card)
	HudStyle.place(card, 0.0, 0.0, 696, 480, 536, 120)
	var info := Kit.vbox(14)
	card.add_child(info)
	var won := ClubCups.career_order.filter(ClubCups.is_cup_completed).size()
	var total := ClubCups.career_order.size()
	info.add_child(_row(Kit.tr_key("championships_won"), "%d / %d" % [won, total], 28, HudStyle.TEXT))
	info.add_child(Kit.progress(float(won) / total))
	info.add_child(_row(Kit.tr_key("cars_owned"), str(Cars.unlocked_cars.size()), 20, HudStyle.TEXT))
	info.add_child(HSeparator.new())
	for tier in ClubCups.TIERS:
		var open := ClubCups.is_tier_open(tier)
		var wins := ClubCups.tier_wins(tier)
		var count: int = ClubCups.TIERS[tier].size()
		info.add_child(_row(Kit.tr_key("tier_" + tier),
			"%d / %d" % [wins, count] if open else Kit.tr_key("locked"), 20,
			HudStyle.TEXT if open else HudStyle.MUTED.darkened(0.3)))
		info.add_child(Kit.progress(float(wins) / count, Kit.GOLD if wins == count else HudStyle.ACCENT))

func _row(left: String, right: String, size: int, color: Color) -> HBoxContainer:
	var h := Kit.hbox()
	h.add_child(Kit.stretch(Kit.label(left, size, color)))
	h.add_child(Kit.label(right, size, color))
	return h

func _on_car_dealership_pressed() -> void:
	Cars.enable_dealership_mode()
	Cars.garage_mode = false
	get_tree().change_scene_to_file("res://UI/car_select.tscn")

func _on_championships_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/championships.tscn")

func _on_garage_pressed() -> void:
	Cars.garage_mode = true
	Cars.dealership_mode = false
	get_tree().change_scene_to_file("res://UI/car_select.tscn")

func _on_back_btn_pressed() -> void:
	Cars.garage_mode = false
	Cars.dealership_mode = false
	GameMode.game_mode = ""
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")
