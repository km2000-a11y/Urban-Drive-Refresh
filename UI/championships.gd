extends CanvasLayer

var selected_cup := ""
var cup_buttons := {
	"Colossus": "colossus",
	"StreetTuners": "street_tuners",
	"MuscleHustle": "muscle_hustle",
	"V6Engines": "v6_engines",
	"ZenithCompetition": "zenith_competition",
	"BusinessmanRacers": "businessman_racers",
	"JapaneseCup": "japanese_cup",
	"DieselMasters": "diesel_masters",
	"BoostClub": "boost_club",
	"RallyLegends": "rally_legends",
	"AllWheelGrip": "all_wheel_grip",
	"UrbanPerformanceCars": "urban_performance_cars",
	"EisenachCup": "eisenach_cup",
	"LowDisplacementChallenge": "low_displacement_challenge",
	"ColinTribute": "colin_tribute",
	"SpeedsterTournament": "speedster_tournament",
	"Featherweights": "featherweights",
	"StingrayCompetition": "stingray_competition",
	"DropTopChallenge": "drop_top_challenge",
	"CoupeClash": "coupe_clash",
	"NinetiesHeroes": "nineties_heroes",
	"SleeperShowdown": "sleeper_showdown",
	"JapanVsGermany": "japan_vs_germany",
	"BritishInvasion": "british_invasion",
	"Under400HP": "under_400_hp",
	"GermanCup": "german_cup",
	"SwedishCup": "swedish_cup",
	"AmericanThunder": "american_thunder",
	"EnglandVsItaly": "england_vs_italy",
	"GrandTouring": "grand_touring",
	"GentlemanRacers": "gentleman_racers",
	"KestrelMax": "kestrel_max",
	"V8Fury": "v8_fury",
	"V12Engines": "v12_engines",
	"SportRacing": "sport_racing",
	"Supercars": "supercars",
	"TrackCars": "track_cars"
}
@onready var cups_container := $Control/ScrollContainer/VBoxContainer

func _ready():
	MusicManager.play_menu_music()

	ClubCups.load_progress()

	Localization.set_text(
		$Control/CupInfo/ListBtn,
		"list"
	)

	Localization.set_text(
		$Control/CupInfo/GoBtn,
		"go"
	)

	_build_cup_buttons()


func _build_cup_buttons():

	for child in cups_container.get_children():
		child.queue_free()

	await get_tree().process_frame

	for button_name in cup_buttons.keys():

		var cup_id: String = cup_buttons[button_name]

		# Skip missing championships
		if not ClubCups.class_lists.has(cup_id):
			continue

		var button := Button.new()

		button.name = button_name
		button.custom_minimum_size = Vector2(400, 48)

		if ClubCups.is_cup_completed(cup_id):
			button.text = "🏆 " + Localization.translate(cup_id)
		else:
			button.text = Localization.translate(cup_id)

		button.disabled = not ClubCups.is_cup_unlocked(cup_id)

		button.pressed.connect(
			func():
				_show_cup(cup_id)
		)

		cups_container.add_child(button)

func _show_cup(cup_id: String):

	selected_cup = cup_id

	$Control/CupInfo.visible = true

	var text := ""

	text += Localization.translate(cup_id)
	text += "\n\n"

	text += Localization.translate("reward_car")
	text += ": "

	if ClubCups.cup_rewards.has(cup_id):
		text += ClubCups.cup_rewards[cup_id]
	else:
		text += "-"

	text += "\n"

	text += Localization.translate("cash_reward")
	text += ": $"
	text += str(
		ClubCups.cash_rewards.get(
			cup_id,
			0
		)
	)

	$Control/CupInfo/InfoScroll/Label.text = text
	$Control/CupInfo/InfoScroll.scroll_vertical = 0


func _on_list_btn_pressed():

	var text := ""

	text += Localization.translate(
		"reward_car"
	)

	text += ": "

	text += ClubCups.cup_rewards.get(
		selected_cup,
		"None"
	)

	text += "\n"

	text += Localization.translate(
		"cash_reward"
	)

	text += ": $"

	text += str(
		ClubCups.cash_rewards.get(
			selected_cup,
			0
		)
	)

	text += "\n\n"

	text += Localization.translate(
		"eligible_cars"
	)

	text += ":\n"

	for car in ClubCups.get_available_cars(
		selected_cup
	):
		text += "• " + car + "\n"

	$Control/CupInfo/InfoScroll/Label.text = text
	$Control/CupInfo/InfoScroll.scroll_vertical = 0


func _on_go_pressed():

	if selected_cup == "":
		return

	GameMode.game_mode = "Club Cups"

	ChampionshipState.active_cup = selected_cup

	ChampionshipState.championship_mode = true

	get_tree().change_scene_to_file(
		"res://UI/mode_select.tscn"
	)


func _on_back_btn_pressed():

	ChampionshipState.reset()

	GameMode.game_mode = ""

	get_tree().change_scene_to_file(
		"res://UI/career.tscn"
	)


func _input(event):

	if not OS.is_debug_build():
		return

	if event is InputEventKey \
	and event.pressed \
	and not event.echo:

		if event.keycode == KEY_G:

			ClubCups.debug_reset_career()

			_build_cup_buttons()

		if event.keycode == KEY_M:

			ClubCups.debug_complete_current_cup()

			_build_cup_buttons()

		if event.keycode == KEY_N:

			ClubCups.debug_unlock_all_cups()

			_build_cup_buttons()
func _connect_cup_buttons():

	var vbox := $Control/ScrollContainer/VBoxContainer

	for button_name in cup_buttons:

		if not vbox.has_node(button_name):
			continue

		var button: Button = vbox.get_node(button_name)

		if button.pressed.get_connections().size() == 0:

			var cup_id :String= cup_buttons[button_name]

			button.pressed.connect(
				func():
					_show_cup(cup_id)
			)
			
