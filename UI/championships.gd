extends CanvasLayer
# Championships: class tabs on top, the cups of that class on the left, and the
# chosen cup's races, prizes and eligible cars on the right.

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")
const TrackMap = preload("res://UI/track_map.gd")

var selected_cup := ""
var selected_tier := ""
var tabs: HBoxContainer
var cup_list: VBoxContainer
var cup_scroll: ScrollContainer
var detail: VBoxContainer

func _ready() -> void:
	MusicManager.play_menu_music()
	ClubCups.load_progress()
	GameMode.game_mode = "Club Cups"
	Cars.garage_mode = false
	Cars.dealership_mode = false

	var root := Kit.screen(self, Kit.tr_key("championships"), _on_back_btn_pressed)
	Kit.add_balance(root)
	tabs = Kit.hbox(8)
	root.add_child(tabs)
	HudStyle.place(tabs, 0.0, 0.0, 1184, 50, Kit.MARGIN, 96)
	cup_list = Kit.vbox(6)
	cup_scroll = Kit.scroll(cup_list)
	root.add_child(cup_scroll)
	HudStyle.place(cup_scroll, 0.0, 0.0, 380, 478, Kit.MARGIN, 160)
	var card := Kit.card(16)
	root.add_child(card)
	HudStyle.place(card, 0.0, 0.0, 788, 536, 444, 160)
	detail = Kit.vbox(6)
	card.add_child(detail)

	# Come back to the cup just raced, else to the first one still to win.
	var cup := ChampionshipState.active_cup
	if ClubCups.get_tier(cup) == "":
		cup = _next_cup()
	ChampionshipState.reset()
	selected_cup = cup
	_show_tier(ClubCups.get_tier(cup))

func _next_cup() -> String:
	for cup_id in ClubCups.career_order:
		if ClubCups.is_cup_unlocked(cup_id) and not ClubCups.is_cup_completed(cup_id):
			return cup_id
	return ClubCups.career_order[0]

func _show_tier(tier: String) -> void:
	selected_tier = tier
	Kit.clear(tabs)
	for t in ClubCups.TIERS:
		var b := Kit.button("%s   %d/%d" % [Kit.tr_key("tier_" + t), ClubCups.tier_wins(t), ClubCups.TIERS[t].size()], _show_tier.bind(t), 18)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 46
		Kit.mark_selected(b, t == tier)
		if not ClubCups.is_tier_open(t):
			b.add_theme_color_override("font_color", HudStyle.MUTED.darkened(0.35))
		tabs.add_child(b)
	if not selected_cup in ClubCups.TIERS[tier]:
		selected_cup = ClubCups.TIERS[tier][0]
	_build_cup_list()
	_show_cup(selected_cup)

func _build_cup_list() -> void:
	Kit.clear(cup_list)
	var open := ClubCups.is_tier_open(selected_tier)
	for cup_id: String in ClubCups.TIERS[selected_tier]:
		var b := Kit.button(Kit.tr_key(cup_id), _show_cup.bind(cup_id), 19)
		b.name = cup_id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 44
		# Room for the progress figure on the right.
		for state in ["normal", "hover", "pressed"]:
			b.get_theme_stylebox(state).content_margin_right = 74
		b.add_theme_color_override("font_color", HudStyle.TEXT if open else HudStyle.MUTED.darkened(0.35))
		var won := ClubCups.is_cup_completed(cup_id)
		var note := Kit.label("🏆" if won else "%d/%d" % [ClubCups.events_done(cup_id), ClubCups.get_events(cup_id).size()], 17, Kit.GOLD if won else HudStyle.MUTED)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.add_child(note)
		HudStyle.place(note, 1.0, 0.5, 60, 30, 14, 0)
		cup_list.add_child(b)

func _show_cup(cup_id: String) -> void:
	selected_cup = cup_id
	for b in cup_list.get_children():
		Kit.mark_selected(b, b.name == cup_id)
	var current := cup_list.get_node_or_null(cup_id) as Button
	if current:
		current.grab_focus()
		cup_scroll.ensure_control_visible.call_deferred(current)

	Kit.clear(detail)
	var open := ClubCups.is_cup_unlocked(cup_id)
	var eligible := ClubCups.get_available_cars(cup_id)
	var owned := ClubCups.get_owned_cars(cup_id)
	var won := ClubCups.is_cup_completed(cup_id)

	var head := Kit.vbox(-10)
	detail.add_child(head)
	head.add_child(Kit.label(Kit.tr_key(cup_id) + ("  🏆" if won else ""), 34, HudStyle.TEXT, true))
	var prizes := Kit.hbox(28)
	head.add_child(prizes)
	prizes.add_child(_prize("cash_reward", Kit.money(ClubCups.cash_rewards.get(cup_id, 0)), won))
	if ClubCups.cup_rewards.has(cup_id):
		prizes.add_child(_prize("reward_car", ClubCups.cup_rewards[cup_id], won))
	prizes.add_child(_prize("race_win", Kit.money(ClubCups.RACE_WIN_REWARD), false))

	var events := ClubCups.get_events(cup_id)
	for i in events.size():
		detail.add_child(_race_row(i, events[i], open and not owned.is_empty()))

	if not open:
		detail.add_child(Kit.label(Kit.tr_key("wins_to_unlock") % ClubCups.wins_to_open(ClubCups.get_tier(cup_id)), 18, HudStyle.WARNING))
	elif owned.is_empty():
		var shop := Kit.hbox(16)
		shop.add_child(Kit.stretch(Kit.label(Kit.tr_key("no_eligible_car"), 18, HudStyle.WARNING)))
		var go := Kit.button(Kit.tr_key("car_dealership"), _on_dealership_pressed, 18, true)
		go.custom_minimum_size = Vector2(250, 40)
		shop.add_child(go)
		detail.add_child(shop)

	detail.add_child(Kit.label("%s  (%d/%d)" % [Kit.tr_key("eligible_cars"), owned.size(), eligible.size()], 18, HudStyle.MUTED))
	# Owned cars first and bright; the rest are dimmed.
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 2)
	for pass_owned in [true, false]:
		for car: String in eligible:
			if owned.has(car) == pass_owned:
				var l := Kit.label(car, 16, HudStyle.TEXT if pass_owned else HudStyle.MUTED.darkened(0.35))
				Kit.stretch(l).custom_minimum_size.x = 232
				grid.add_child(l)
	var cars := Kit.scroll(grid)
	cars.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(cars)

func _prize(key: String, value: String, taken: bool) -> VBoxContainer:
	var v := Kit.vbox(0)
	v.add_child(Kit.label(Kit.tr_key(key), 15, HudStyle.MUTED))
	v.add_child(Kit.label(value, 21, HudStyle.MUTED if taken else Kit.GOLD, true))
	return v

func _race_row(index: int, event: Array, can_enter: bool) -> Button:
	var done := ClubCups.is_event_done(selected_cup, index)
	var b := Kit.button("", _start_event.bind(index))
	b.name = "Race%d" % (index + 1)
	b.custom_minimum_size.y = 46 if ClubCups.get_events(selected_cup).size() > 4 else 52
	b.disabled = not can_enter
	var row := Kit.hbox(16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 18
	row.offset_right = -18
	var tint := HudStyle.TEXT if can_enter else HudStyle.MUTED.darkened(0.35)
	var number := Kit.label(str(index + 1), 26, HudStyle.ACCENT if can_enter else tint, true)
	number.custom_minimum_size.x = 22
	row.add_child(number)
	row.add_child(Kit.stretch(Kit.label(Kit.mode_name(event[0]), 20, tint)))
	var map := Kit.track_map(event[1], 38, tint, 2.0)
	map.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(map)
	var track := Kit.label("%s  ·  %s" % [TrackMap.display_name(event[1]), TrackMap.length_text(event[1])], 18, tint)
	track.custom_minimum_size.x = 230
	row.add_child(track)
	var mark := Kit.label("🏆" if done else "", 18, Kit.GOLD)
	mark.custom_minimum_size.x = 26
	row.add_child(mark)
	return b

func _start_event(index: int) -> void:
	var event: Array = ClubCups.get_events(selected_cup)[index]
	ChampionshipState.active_cup = selected_cup
	ChampionshipState.active_event = index
	ChampionshipState.championship_mode = true
	Modes.mode = event[0]
	TrackName.track_name = event[1]
	RoadChallengeState.active_track = event[1]
	get_tree().change_scene_to_file("res://UI/car_select.tscn")

func _on_dealership_pressed() -> void:
	Cars.enable_dealership_mode()
	get_tree().change_scene_to_file("res://UI/car_select.tscn")

func _on_back_btn_pressed() -> void:
	ChampionshipState.reset()
	get_tree().change_scene_to_file("res://UI/career.tscn")

func _input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_G: ClubCups.reset_career()
			KEY_M: ClubCups.complete_cup(selected_cup)
			KEY_N: ClubCups.debug_unlock_all_cups()
			_: return
		_show_tier(selected_tier)
