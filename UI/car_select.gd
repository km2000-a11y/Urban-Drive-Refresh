extends CanvasLayer

#Hi
# -------------------------
# CAR SELECT STATE
# -------------------------
var stability_factor := 1.0
var body_kit := 0

var car_class := ""
var car_name := ""
var car_index := 0
var color_index := 0
var upgrade_mode:=false
var top_speed_kmh: float
var zero_to_hundred: float

var unlocked_cars := {}
var car_prices := {
	# Tier 1
	"Colossus Titan Max": 30000,
	"Colossus Behemoth": 0,
	"Mir Cars Nightwolf": 25000,
	"Schroder 4Terrain": 32000,
	"Schroder Smokescreen": 22000,
	"Strandberg Artifact": 20000,
	"Brutus Eurocar": 28000,
	# Tier 2
	"Berkshire Siamese": 42000,
	"Strandberg Fastback": 40000,
	"Schroder Compaque": 36000,
	"Strandberg Brick": 45000,
	"Eisenach Margay": 50000,
	"Schroder Atrix Q32": 52000,
	"Brutus Matador": 38000,
	"Kronstadt Kompressor": 34000,
	"Zenith Centerback": 46000,
	# Tier 3
	"Brutus Viper": 62000,
	"Mir Cars Hutch": 64000,
	"Brutus Pillager": 68000,
	"Brutus Haymaker": 56000,
	"Brutus Haymaker Mini": 58000,
	"Brutus Monstertruck": 75000,
	# Tier 4
	"Brutus Miami": 78000,
	"Zenith Diplomat": 80000,
	"Brutus BR9": 77000,
	"Sochaux Mistral": 76000,
	"Kuro Vault": 82000,
	"Strandberg Colosso": 88000,
	"Brutus Matador II": 95000,
	# Tier 5
	"Zenith Horizon": 106000,
	"Strandberg Turbo": 98000,
	"Hoshi Orion": 104000,
	"Kuro Serenity": 110000,
	"Bartoli Serpent": 100000,
	"Brutus Hustler": 99000,
	"Zenith Trumpet": 108000,
	"Berkshire Blunt": 125000,
	"Kronstadt Atrocity": 130000,
	"Brutus Swinger": 120000,
	# Tier 6
	"Berkshire L6-S": 165000,
	"Eisenach Batwing": 150000,
	"Schroder Comet": 170000,
	"Berkshire Blunt II": 200000,
	"Bartoli Cruiser": 185000,
	"Kestrel Seabird": 155000,
	"Kestrel Speedster": 175000,
	# Tier 7
	"Kronstadt President": 260000,
	"Schroder Predator": 320000,
	"Eisenach Formula": 300000,
	"Kestrel Battleaxe": 360000,
	"Kronstadt Trackster": 450000,
}

# A used car sells for three quarters of its price.
func _sale_price(car: String) -> int:
	return int(car_prices.get(car, 0) * 0.75)


# 3D Preview
@onready var preview_holder: Node3D = $SubViewportContainer/SubViewport/CarPreview/CarHolder
var preview_car: Node3D = null
var rotation_speed := 1.0

# -------------------------
# COLOR DATA
# -------------------------
var car_colors: Dictionary = Cars.car_colors
var car_scene_paths: Dictionary = Cars.car_scene_paths

# -------------------------
# CAR LISTS
# -------------------------

# Figures shown beside the car; power, speed and the like come from the car itself.
var car_facts := {
	# Tier 1
	"Colossus Titan Max": [
		"", "Country: USA", "HP: 195", "WEIGHT: 3500 KG",
		"0-100 KM/H: 15.0s", "TOP SPEED: 180 KM/H",
		"ENGINE: V8 6.5L DIESEL", "ASPIRATION: Turbo", "TORQUE: 583 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Colossus Behemoth": [
		"", "Country: USA", "HP: 316", "WEIGHT: 2900 KG",
		"0-100 KM/H: 10.2s", "TOP SPEED: 198 KM/H",
		"ENGINE: V8 6.0L", "ASPIRATION: NA", "TORQUE: 488 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Mir Cars Nightwolf": [
		"", "Country: UAE", "HP: 168", "WEIGHT: 2220 KG",
		"0-100 KM/H: 11.4s", "TOP SPEED: 190 KM/H",
		"ENGINE: L6 4.2L DIESEL", "ASPIRATION: Turbo", "TORQUE: 380 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Schroder 4Terrain": [
		"", "Country: Germany", "HP: 180", "WEIGHT: 1625 KG",
		"0-100 KM/H: 8.6s", "TOP SPEED: 223 KM/H",
		"ENGINE: V6 2.5L DIESEL", "ASPIRATION: Turbo", "TORQUE: 370 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Schroder Smokescreen": [
		"", "Country: Germany", "HP: 150", "WEIGHT: 1300 KG",
		"0-100 KM/H: 8.6s", "TOP SPEED: 216 KM/H",
		"ENGINE: L4 1.9L DIESEL", "ASPIRATION: Turbo", "TORQUE: 320 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Strandberg Artifact": [
		"", "Country: Sweden", "HP: 160", "WEIGHT: 1330 KG",
		"0-100 KM/H: 7.5s", "TOP SPEED: 233 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: Turbo", "TORQUE: 250 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Brutus Eurocar": [
		"", "Country: USA", "HP: 195", "WEIGHT: 1390 KG",
		"0-100 KM/H: 7.5s", "TOP SPEED: 230 KM/H",
		"ENGINE: V6 2.5L", "ASPIRATION: NA", "TORQUE: 224 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	# Tier 2
	"Berkshire Siamese": [
		"", "Country: UK", "HP: 231", "WEIGHT: 1595 KG",
		"0-100 KM/H: 7.0s", "TOP SPEED: 235 KM/H",
		"ENGINE: V6 3.0L", "ASPIRATION: NA", "TORQUE: 284 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Strandberg Fastback": [
		"", "Country: Sweden", "HP: 230", "WEIGHT: 1435 KG",
		"0-100 KM/H: 6.8s", "TOP SPEED: 250 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: Turbo", "TORQUE: 350 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Schroder Compaque": [
		"", "Country: Germany", "HP: 207", "WEIGHT: 1375 KG",
		"0-100 KM/H: 6.9s", "TOP SPEED: 238 KM/H",
		"ENGINE: L4 1.8L", "ASPIRATION: Turbo", "TORQUE: 270 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Strandberg Brick": [
		"", "Country: Sweden", "HP: 250", "WEIGHT: 1540 KG",
		"0-100 KM/H: 6.7s", "TOP SPEED: 254 KM/H",
		"ENGINE: L5 2.3L", "ASPIRATION: Turbo", "TORQUE: 350 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Eisenach Margay": [
		"", "Country: Germany", "HP: 200", "WEIGHT: 1165 KG",
		"0-100 KM/H: 6.7s", "TOP SPEED: 235 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: NA", "TORQUE: 240 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Schroder Atrix Q32": [
		"", "Country: Germany", "HP: 247", "WEIGHT: 1470 KG",
		"0-100 KM/H: 6.4s", "TOP SPEED: 250 KM/H",
		"ENGINE: V6 3.2L", "ASPIRATION: NA", "TORQUE: 320 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Brutus Matador": [
		"", "Country: USA", "HP: 220", "WEIGHT: 1520 KG",
		"0-100 KM/H: 6.8s", "TOP SPEED: 235 KM/H",
		"ENGINE: V6 3.0L", "ASPIRATION: NA", "TORQUE: 271 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Kronstadt Kompressor": [
		"", "Country: Germany", "HP: 193", "WEIGHT: 1390 KG",
		"0-100 KM/H: 7.3s", "TOP SPEED: 239 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: Supercharged", "TORQUE: 280 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Zenith Centerback": [
		"", "Country: Japan", "HP: 265", "WEIGHT: 1475 KG",
		"0-100 KM/H: 5.9s", "TOP SPEED: 253 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: NA", "TORQUE: 340 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	# Tier 3
	"Brutus Viper": [
		"", "Country: USA", "HP: 355", "WEIGHT: 1650 KG",
		"0-100 KM/H: 5.8s", "TOP SPEED: 216 KM/H",
		"ENGINE: V8 7.0L", "ASPIRATION: NA", "TORQUE: 540 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Mir Cars Hutch": [
		"", "Country: UAE", "HP: 372", "WEIGHT: 1780 KG",
		"0-100 KM/H: 5.6s", "TOP SPEED: 221 KM/H",
		"ENGINE: V8 7.4L", "ASPIRATION: NA", "TORQUE: 560 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Brutus Pillager": [
		"", "Country: USA", "HP: 300", "WEIGHT: 1640 KG",
		"0-100 KM/H: 5.6s", "TOP SPEED: 240 KM/H",
		"ENGINE: V8 4.6L", "ASPIRATION: NA", "TORQUE: 434 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Brutus Haymaker": [
		"", "Country: USA", "HP: 345", "WEIGHT: 2390 KG",
		"0-100 KM/H: 6.6s", "TOP SPEED: 233 KM/H",
		"ENGINE: V8 6.0L", "ASPIRATION: NA", "TORQUE: 515 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Brutus Haymaker Mini": [
		"", "Country: USA", "HP: 280", "WEIGHT: 1735 KG",
		"0-100 KM/H: 5.4s", "TOP SPEED: 212 KM/H",
		"ENGINE: V6 4.3L", "ASPIRATION: Turbo", "TORQUE: 475 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Brutus Monstertruck": [
		"", "Country: USA", "HP: 500", "WEIGHT: 2548 KG",
		"0-100 KM/H: 5.6s", "TOP SPEED: 237 KM/H",
		"ENGINE: V10 8.3L", "ASPIRATION: NA", "TORQUE: 712 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	# Tier 4
	"Brutus Miami": [
		"", "Country: USA", "HP: 300", "WEIGHT: 1810 KG",
		"0-100 KM/H: 6.2s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 4.6L", "ASPIRATION: NA", "TORQUE: 400 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Zenith Diplomat": [
		"", "Country: Japan", "HP: 278", "WEIGHT: 1840 KG",
		"0-100 KM/H: 6.7s", "TOP SPEED: 240 KM/H",
		"ENGINE: V8 4.1L", "ASPIRATION: NA", "TORQUE: 400 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Brutus BR9": [
		"", "Country: USA", "HP: 275", "WEIGHT: 1755 KG",
		"0-100 KM/H: 7.1s", "TOP SPEED: 228 KM/H",
		"ENGINE: V8 4.6L", "ASPIRATION: NA", "TORQUE: 373 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Sochaux Mistral": [
		"", "Country: France", "HP: 204", "WEIGHT: 1795 KG",
		"0-100 KM/H: 8.7s", "TOP SPEED: 230 KM/H",
		"ENGINE: V6 2.7L DIESEL", "ASPIRATION: Twin-Turbo", "TORQUE: 440 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Kuro Vault": [
		"", "Country: Japan", "HP: 290", "WEIGHT: 1760 KG",
		"0-100 KM/H: 6.1s", "TOP SPEED: 256 KM/H",
		"ENGINE: V8 4.0L", "ASPIRATION: NA", "TORQUE: 410 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Strandberg Colosso": [
		"", "Country: Sweden", "HP: 315", "WEIGHT: 2180 KG",
		"0-100 KM/H: 6.9s", "TOP SPEED: 235 KM/H",
		"ENGINE: V8 4.4L", "ASPIRATION: NA", "TORQUE: 440 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Brutus Matador II": [
		"", "Country: USA", "HP: 365", "WEIGHT: 1980 KG",
		"0-100 KM/H: 5.6s", "TOP SPEED: 250 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: Twin-Turbo", "TORQUE: 475 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	# Tier 5
	"Zenith Horizon": [
		"", "Country: Japan", "HP: 287", "WEIGHT: 1460 KG",
		"0-100 KM/H: 6.4s", "TOP SPEED: 250 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: NA", "TORQUE: 340 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Strandberg Turbo": [
		"", "Country: Sweden", "HP: 250", "WEIGHT: 1560 KG",
		"0-100 KM/H: 6.9s", "TOP SPEED: 250 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: Turbo", "TORQUE: 350 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Hoshi Orion": [
		"", "Country: Japan", "HP: 276", "WEIGHT: 1430 KG",
		"0-100 KM/H: 5.9s", "TOP SPEED: 240 KM/H",
		"ENGINE: H4 2.0L", "ASPIRATION: Turbo", "TORQUE: 343 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Kuro Serenity": [
		"", "Country: Japan", "HP: 290", "WEIGHT: 1640 KG",
		"0-100 KM/H: 6.4s", "TOP SPEED: 253 KM/H",
		"ENGINE: V8 4.0L", "ASPIRATION: NA", "TORQUE: 407 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Bartoli Serpent": [
		"", "Country: Italy", "HP: 240", "WEIGHT: 1410 KG",
		"0-100 KM/H: 6.7s", "TOP SPEED: 244 KM/H",
		"ENGINE: V6 3.2L", "ASPIRATION: NA", "TORQUE: 300 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Brutus Hustler": [
		"", "Country: USA", "HP: 280", "WEIGHT: 1711 KG",
		"0-100 KM/H: 6.6s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 3.9L", "ASPIRATION: NA", "TORQUE: 388 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Zenith Trumpet": [
		"", "Country: Japan", "HP: 260", "WEIGHT: 1540 KG",
		"0-100 KM/H: 6.3s", "TOP SPEED: 240 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: NA", "TORQUE: 353 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Berkshire Blunt": [
		"", "Country: UK", "HP: 406", "WEIGHT: 1785 KG",
		"0-100 KM/H: 5.3s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 4.2L", "ASPIRATION: Supercharged", "TORQUE: 553 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kronstadt Atrocity": [
		"", "Country: Germany", "HP: 354", "WEIGHT: 1680 KG",
		"0-100 KM/H: 5.5s", "TOP SPEED: 262 KM/H",
		"ENGINE: V8 5.4L", "ASPIRATION: NA", "TORQUE: 530 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Brutus Swinger": [
		"", "Country: USA", "HP: 400", "WEIGHT: 1690 KG",
		"0-100 KM/H: 5.0s", "TOP SPEED: 255 KM/H",
		"ENGINE: V8 6.0L", "ASPIRATION: NA", "TORQUE: 542 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	# Tier 6
	"Berkshire L6-S": [
		"", "Country: UK", "HP: 335", "WEIGHT: 1700 KG",
		"0-100 KM/H: 5.8s", "TOP SPEED: 266 KM/H",
		"ENGINE: L6 3.2L", "ASPIRATION: Supercharged", "TORQUE: 490 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Eisenach Batwing": [
		"", "Country: Germany", "HP: 326", "WEIGHT: 1855 KG",
		"0-100 KM/H: 6.1s", "TOP SPEED: 262 KM/H",
		"ENGINE: V12 5.4L", "ASPIRATION: NA", "TORQUE: 490 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Schroder Comet": [
		"", "Country: Germany", "HP: 285", "WEIGHT: 1400 KG",
		"0-100 KM/H: 5.5s", "TOP SPEED: 267 KM/H",
		"ENGINE: H6 3.6L", "ASPIRATION: NA", "TORQUE: 340 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Berkshire Blunt II": [
		"", "Country: UK", "HP: 503", "WEIGHT: 1891 KG",
		"0-100 KM/H: 4.9s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 5.0L", "ASPIRATION: Supercharged", "TORQUE: 625 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Bartoli Cruiser": [
		"", "Country: Italy", "HP: 385", "WEIGHT: 1720 KG",
		"0-100 KM/H: 5.3s", "TOP SPEED: 283 KM/H",
		"ENGINE: V8 4.2L", "ASPIRATION: NA", "TORQUE: 451 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kestrel Seabird": [
		"", "Country: UK", "HP: 192", "WEIGHT: 875 KG",
		"0-100 KM/H: 5.2s", "TOP SPEED: 246 KM/H",
		"ENGINE: L4 1.8L", "ASPIRATION: NA", "TORQUE: 181 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kestrel Speedster": [
		"", "Country: UK", "HP: 286", "WEIGHT: 1145 KG",
		"0-100 KM/H: 5.0s", "TOP SPEED: 257 KM/H",
		"ENGINE: V8 4.4L", "ASPIRATION: NA", "TORQUE: 440 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	# Tier 7
	"Kronstadt President": [
		"", "Country: Germany", "HP: 500", "WEIGHT: 1990 KG",
		"0-100 KM/H: 4.8s", "TOP SPEED: 292 KM/H",
		"ENGINE: V12 5.5L", "ASPIRATION: Twin-Turbo", "TORQUE: 800 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Schroder Predator": [
		"", "Country: Germany", "HP: 420", "WEIGHT: 1540 KG",
		"0-100 KM/H: 4.2s", "TOP SPEED: 305 KM/H",
		"ENGINE: H6 3.6L", "ASPIRATION: Twin-Turbo", "TORQUE: 560 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Eisenach Formula": [
		"", "Country: Germany", "HP: 507", "WEIGHT: 1755 KG",
		"0-100 KM/H: 4.7s", "TOP SPEED: 305 KM/H",
		"ENGINE: V10 5.0L", "ASPIRATION: NA", "TORQUE: 520 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kestrel Battleaxe": [
		"", "Country: UK", "HP: 406", "WEIGHT: 1078 KG",
		"0-100 KM/H: 3.9s", "TOP SPEED: 293 KM/H",
		"ENGINE: L6 4.0L", "ASPIRATION: NA", "TORQUE: 475 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kronstadt Trackster": [
		"", "Country: Germany", "HP: 670", "WEIGHT: 1870 KG",
		"0-100 KM/H: 3.9s", "TOP SPEED: 320 KM/H",
		"ENGINE: V12 6.0L", "ASPIRATION: Twin-Turbo", "TORQUE: 1000 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
}



# -------------------------
# SCENE PATHS
# -------------------------

func _ready():

	Localization.language_changed.connect(
		_on_language_changed
	)

	_build_stat_bars()
	_build_car_arrows()
	_restyle()

	RoadChallengeSave.load_progress()

	MusicManager.play_menu_music()

	unlocked_cars = Cars.unlocked_cars

	# -------------------------
	# DEFAULT UI
	# -------------------------

	$UpgradeMenu.hide()
	$MoneyLabel.visible = GameMode.game_mode == "Club Cups"
	_show_balance()
	$Control/GarageInfo.hide()
	$Control/UpgradesButton.hide()

	$Control/BodyKit1Button.visible = false
	$Control/BodyKit2Button.visible = false
	$StockBtn.visible = false

	# -------------------------
	# GARAGE MODE
	# -------------------------

	if Cars.garage_mode:

		$Select.hide()

		var owned_cars := Cars.unlocked_cars.size()

		$Control/GarageInfo.text = \
			Localization.translate(
				"you_have_cars"
			) % owned_cars

		$Control/GarageInfo.show()

		if GameMode.game_mode == "Club Cups":
			$Control/UpgradesButton.show()

	# -------------------------
	# DEALERSHIP MODE
	# -------------------------

	elif Cars.dealership_mode:

		_apply_dealership_ui()

	# -------------------------
	# NORMAL CAR SELECT
	# -------------------------

	else:

		$Select.show()

	if upgrade_mode:
		$Select.hide()

	_update_class_locks()

	# -------------------------
	# CLUB CUPS LOCKS
	# -------------------------

	if GameMode.game_mode == "Club Cups":

		for class_id: String in CLASS_BUTTONS:
			$Control/ClassList.get_node(CLASS_BUTTONS[class_id]).disabled = \
				not _class_has_eligible(get_list_for_class(class_id))

	_open_first_class()

# Open on the car used last, or on the first class with something in it.
func _open_first_class() -> void:
	await get_tree().process_frame
	await get_tree().process_frame   # Road Challenge sets its class locks a frame late
	if not is_inside_tree() or car_class != "":
		return
	var last := Cars.selected_car_name
	var last_button := $Control/ClassList.get_node_or_null(CLASS_BUTTONS.get(Cars.get_class_of_car(last), "-")) as Button
	if last_button and not last_button.disabled and not Cars.dealership_mode:
		last_button.pressed.emit()
		var list := _get_filtered_list(get_list_for_class(car_class))
		if list.has(last) and list[car_index] != last:
			switch_car(list.find(last))
		return
	for b in $Control/ClassList.get_children():
		if b.visible and not b.disabled:
			b.pressed.emit()
			return

func _apply_dealership_ui():
	$MoneyLabel.show()
	$Control/CarStats/PriceLabel.show()
	$Select.show()

	$Select.text = "BUY"
	$Select.disabled = false
	$Control/UpgradesButton.hide()

	# Update balance + price
	if GameMode.game_mode=="Club Cups":
		_show_balance()
	

# -------------------------
# UI UPDATE
# -------------------------
func _get_filtered_list(raw_list: Array) -> Array:

	# Dealership -> show everything except starter H2
	if Cars.dealership_mode:
		var filtered := []

		for car_name in raw_list:
			if car_name != "Colossus Behemoth":
				filtered.append(car_name)

		return filtered

	# Garage -> owned cars only
	if Cars.garage_mode:
		var filtered := []

		for car_name in raw_list:
			if Cars.unlocked_cars.has(car_name) and Cars.unlocked_cars[car_name]["unlocked"]:
				filtered.append(car_name)

		return filtered

	# rest of function...
	# Free Race -> all cars available
	if GameMode.game_mode == "Free Race":
		return raw_list

	# Club Cups -> only unlocked + eligible cars
	if GameMode.game_mode == "Club Cups" and ChampionshipState.championship_mode:
		var allowed := ClubCups.get_available_cars(ChampionshipState.active_cup)
		var filtered := []

		for car_name in raw_list:
			if allowed.has(car_name) and unlocked_cars.has(car_name) and unlocked_cars[car_name]["unlocked"]:
				filtered.append(car_name)

		return filtered

	# Road Challenge
	if GameMode.game_mode == "Road Challenge":
		var filtered := []

		for car_name in raw_list:
			if RoadChallengeSave.unlocked.get(car_class, false):
				filtered.append(car_name)

		return filtered

	return raw_list
	
func find_car_controller(node: Node) -> Node:
	if node == null:
		return null

	var script :GDScript= node.get_script()
	if script != null:
		var base := script
		while base != null:
			if base == CarController:
				return node
			base = base.get_base_script()

	for child in node.get_children():
		var found = find_car_controller(child)
		if found != null:
			return found

	return null

func get_base_stats_for(name: String) -> Array:
	return car_facts.get(name, [])

func update_car_ui(stats: Array, name: String):

	var final_stats = stats.duplicate()

	$Control/Cars/CarName.text = name

	$Control/CarStats/CountryLabel.text = \
	localize_stat_line(final_stats[1])

	var engine_value = final_stats[6].split(":")[1].strip_edges()
	$Control/CarStats/EngineLabel.text = \
		Localization.translate("engine") + ": " + engine_value

	var torque_value = final_stats[8].split(":")[1].strip_edges()
	$Control/CarStats/TorqueLabel.text = \
		Localization.translate("torque") + ": " + torque_value

	$Control/CarStats/AspirationLabel.text = \
		localize_stat_line(final_stats[7])
	var zero_value = final_stats[4].split(":")[1].strip_edges()

	$Control/CarStats/ZeroToHundredLabel.text = \
		Localization.translate("zero_to_hundred") + ": " + zero_value

	$Control/CarStats/TransmissionLabel.text = \
		localize_stat_line(final_stats[9])

	# Default / stock values
	$Control/CarStats/HPLabel.text = final_stats[2]
	$Control/CarStats/WeightLabel.text = final_stats[3]

	var zero_text = final_stats[4]
	var top_text = final_stats[5]

	var zero_val = float(zero_text.split(" ")[2].replace("s", ""))
	var top_val = float(top_text.split(" ")[2])

	if SpeedSettings.SPEED_UNIT == "mph":
		$Control/CarStats/ZeroToHundredLabel.text = \
			"0-62 MPH: %.2fs" % zero_val

		$Control/CarStats/TopSpeedLabel.text = \
			"TOP SPEED: %d MPH" % int(top_val * 0.621371)
	else:
		$Control/CarStats/ZeroToHundredLabel.text = \
			"0-100 KM/H: %.2fs" % zero_val

		$Control/CarStats/TopSpeedLabel.text = \
			"TOP SPEED: %d KM/H" % int(top_val)

	# Show ACTUAL upgraded stats whenever available
	# Show upgraded stats only outside dealership
	if preview_car != null:
			var cc = find_car_controller(preview_car)

			if cc != null:
				_update_live_stats(cc)

	# Dealership pricing
	if Cars.dealership_mode:

		var price: int = car_prices.get(name, 0)
		var sale_price: int = _sale_price(name)

		_show_balance()

		$Control/Label.text = ""
		$Control/Label.modulate = Color.WHITE

		if Cars.unlocked_cars.has(name) and Cars.unlocked_cars[name]["unlocked"]:

			$Control/CarStats/PriceLabel.text = \
				Localization.translate("sale_price") + ": " + Kit.money(sale_price)

			$Select.text = Localization.translate("sell")
			$Select.disabled = false

		else:

			$Control/CarStats/PriceLabel.text = \
				Localization.translate("price") + ": " + Kit.money(price)

			$Select.text = Localization.translate("buy")
			$Select.disabled = false

			if Cars.player_money < price:
				$Control/Label.text = Localization.translate("insufficient_cash")
				$Control/Label.modulate = Color.RED
				$Select.disabled = true
	# 3D PREVIEW LOADING
# -------------------------
func load_preview_car(path: String):

	if preview_car:
		preview_car.queue_free()
		preview_car = null

	var car_scene: PackedScene = load(path)

	if car_scene == null:
		return

	var car = car_scene.instantiate()

	if car == null:
		return

	preview_holder.add_child(car)

	preview_car = car
	_frame_preview.call_deferred(car)

	car.set_physics_process(false)   # there is no ground here to stand on
	car.car_name = car_name

	if car.has_method("apply_stats"):
		car.apply_stats()

	var model_root: Node3D

	if car.has_node("ModelRoot"):
		model_root = car.get_node("ModelRoot")
	else:
		model_root = car

	model_root.scale = Vector3.ONE * 1.5
	model_root.position = Vector3.ZERO

	# -------------------------
	# BODY KIT SUPPORT
	# -------------------------

	var supports_kits := car_has_bodykits()

	var show_bodykit_buttons := supports_kits \
		and Cars.garage_mode \
		and not Cars.dealership_mode

	$Control/BodyKit1Button.visible = show_bodykit_buttons
	$Control/BodyKit2Button.visible = show_bodykit_buttons
	$StockBtn.visible = show_bodykit_buttons

	if not supports_kits:
		body_kit = 0
	else:

		var saved_kit := 0

		if Cars.unlocked_cars.has(car_name):
			saved_kit = Cars.unlocked_cars[car_name].get(
				"body_kit",
				0
			)

		body_kit = saved_kit

		var kit1 = car.get_node_or_null("ModelRoot/BodyKit1")
		var kit2 = car.get_node_or_null("ModelRoot/BodyKit2")

		if kit1:
			kit1.visible = (saved_kit == 1)

		if kit2:
			kit2.visible = (saved_kit == 2)

		if saved_kit == 2:
			color_index = 0
			apply_color_to_preview(Color.WHITE)
			$Control/ColorSelector.hide()
		else:
			$Control/ColorSelector.show()
	var cc = find_car_controller(car)

	if cc != null:
		_update_live_stats(cc)
func _process(delta):
	if Cars.dealership_mode:
		if not $MoneyLabel.visible:
			_apply_dealership_ui()

	if _car_arrows:
		_car_arrows.visible = car_class != "" and not upgrade_mode

	if preview_car == null:
		return

	var model_root: Node3D = null
	if preview_car.has_node("ModelRoot"):
		model_root = preview_car.get_node("ModelRoot")
	else:
		model_root = preview_car

	model_root.rotate_y(rotation_speed * delta)
	model_root.position = -(model_root.transform.basis * preview_centre)   # turn on its own middle

# -------------------------
# CLASS BUTTONS
# -------------------------

func _open_tier(tier: String) -> void:
	car_class = tier
	var list := _get_filtered_list(get_list_for_class(tier))
	car_index = 0
	if list.is_empty():
		return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()


# -------------------------
# INPUT
# -------------------------

func _input(event):
	# Ignore color inputs when no car class is selected (main menu)
	if upgrade_mode or is_instance_valid(_compare):
		return
	if car_class == "":
		if event.is_action_pressed("car_select_left") or event.is_action_pressed("car_select_right"):
			return
		if event.is_action_pressed("color_select_up") or event.is_action_pressed("color_select_down"):
			return

	# Normal behavior inside car select
	if event.is_action_pressed("car_select_left"):
		switch_car(-1)
	if event.is_action_pressed("car_select_right"):
		switch_car(1)

	if event.is_action_pressed("color_select_up"):
		change_color(-1)
	if event.is_action_pressed("color_select_down"):
		change_color(1)
		
	# CHEAT: Unlock all classes with F9
	if OS.is_debug_build() and event.is_action_pressed("ui_debug"):   # key "2", debug builds only
		RoadChallengeSave.unlocked["suv"] = true
		RoadChallengeSave.unlocked["compact"] = true
		RoadChallengeSave.unlocked["muscle"] = true
		RoadChallengeSave.unlocked["urban"] = true
		RoadChallengeSave.unlocked["sedans"] = true
		RoadChallengeSave.unlocked["everyman"] = true
		RoadChallengeSave.unlocked["sport"] = true
		RoadChallengeSave.unlocked["sport_racing"] = true
		RoadChallengeSave.unlocked["supercars"] = true
		RoadChallengeSave.unlocked["track_cars"] = true
		RoadChallengeSave.save_progress()

		print("CHEAT ACTIVATED: All classes unlocked!")
		_update_class_locks()

		


# -------------------------
## Tappable ◀ ▶ over the car preview, so cars can be browsed without arrow keys.
var _car_arrows: Control = null

func _build_car_arrows() -> void:
	_car_arrows = Control.new()
	_car_arrows.name = "CarArrows"
	_car_arrows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_car_arrows.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_car_arrows)
	# Over the left and right edges of the 3D preview.
	for d in [-1, 1]:
		var b := Button.new()
		b.text = "‹" if d < 0 else "›"   # the game font has no ◀ ▶
		b.add_theme_font_size_override("font_size", 34)
		b.focus_mode = Control.FOCUS_NONE
		b.size = Vector2(48, 90)
		b.position = Vector2(_preview_rect().position.x if d < 0 else _preview_rect().end.x - 48, _preview_rect().get_center().y - 45)
		b.pressed.connect(switch_car.bind(d))
		_car_arrows.add_child(b)
	_car_arrows.visible = false

func switch_car(direction: int):
	if upgrade_mode:
		return

	var list = _get_filtered_list(get_list_for_class(car_class))
	if list.is_empty():
		return

	car_index = (car_index + direction) % list.size()
	car_name = list[car_index]

	update_car_ui(get_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()

# -------------------------
# COLOR SYSTEM
# -------------------------


func _reset_color():
	color_index = 0

	if Cars.dealership_mode:
		$Control/ColorSelector.hide()
		return

	$Control/ColorSelector.show()
	apply_color_to_preview(car_colors[car_name][0])
	update_color_ui()

func change_color(direction: int) -> void:
	if body_kit == 2:
		return  
	var colors: Array = car_colors.get(car_name, [])  
	if colors.is_empty():  
		return  
	color_index = posmod(color_index + direction, colors.size())  
	var chosen_color: Color = colors[color_index]  
	Cars.selected_color = chosen_color  
	apply_color_to_preview(chosen_color)  
	update_color_ui()  
	if multiplayer.multiplayer_peer != null:  
		LanManager.rpc(  
			"sync_my_color",  
			chosen_color.r,  
			chosen_color.g,  
			chosen_color.b  
		)
func apply_color_to_preview(color: Color):
	if preview_car == null:
		return

	if preview_car.has_node("ModelRoot/Body"):
		var body: Node3D = preview_car.get_node("ModelRoot/Body")
		for child in body.get_children():
			if child is MeshInstance3D:
				var mat = child.get_active_material(0)
				if mat:
					mat.albedo_color = color

func update_color_ui():

	if Cars.dealership_mode:
		return

	var colors: Array = car_colors.get(car_name, [])
	var selector: Container = $Control/ColorSelector

	# remove_child first so old swatches don't sit in the row for a frame
	for child in selector.get_children():
		selector.remove_child(child)
		child.queue_free()

	# One horizontal row of swatches under the car name, so it never
	# grows down into the stat bars however many colours a car has.
	for i in range(colors.size()):

		var style := StyleBoxFlat.new()
		style.bg_color = colors[i]
		style.set_corner_radius_all(3)

		if i == color_index:
			style.border_color = Color.WHITE
			style.set_border_width_all(3)
		else:
			style.border_color = Color(0, 0, 0, 0.6)
			style.set_border_width_all(1)

		# Tappable / clickable: picking a swatch works without the arrow keys (phones).
		var swatch := Button.new()
		swatch.custom_minimum_size = Vector2(32, 28)
		swatch.focus_mode = Control.FOCUS_NONE
		swatch.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "focus"]:
			swatch.add_theme_stylebox_override(state, style)
		swatch.pressed.connect(func(): change_color(i - color_index))

		selector.add_child(swatch)
# -------------------------
# SELECT BUTTON
# -------------------------

# -------------------------
# SELECT BUTTON (LAN FIX)
# -------------------------
func _on_select_pressed() -> void:
	if upgrade_mode or car_name == "":
		return

	if Cars.dealership_mode:

		var price: int = car_prices.get(car_name, 0)
		var sale_price: int = _sale_price(car_name)

		# =========================
		# SELL CAR
		# =========================
		if Cars.unlocked_cars.has(car_name) and Cars.unlocked_cars[car_name]["unlocked"]:

			if car_name == "Colossus Behemoth":
				$Control/Label.text = Localization.translate("starter_car")
				$Control/Label.modulate = Color.RED
				return

			Cars.add_money(sale_price)

			Cars.unlocked_cars.erase(car_name)

			# Remove upgrades
			if Cars.upgrades.has(car_name):
				Cars.upgrades.erase(car_name)
				Cars.save_upgrades()

			Cars.save_unlocked_cars()

			$Control/Label.text = Localization.translate("sold")
			$Control/Label.modulate = Color.GREEN

			_show_balance()

			update_car_ui(get_stats_for(car_name), car_name)
			return

		# =========================
		# BUY CAR
		# =========================

		if Cars.player_money < price:
			$Control/Label.text = Localization.translate("insufficient_cash")
			$Control/Label.modulate = Color.RED
			return

		Cars.spend_money(price)
		Cars.unlock_car(car_name, "dealership")

		# Fresh stock upgrades
		Cars.upgrades[car_name] = {
			"engine": 0,
			"weight": 0,
			"steering": 0,
			"brakes": 0
		}

		Cars.save_upgrades()

		$Control/Label.text = Localization.translate("purchased")
		$Control/Label.modulate = Color.GREEN

		_show_balance()

		update_car_ui(get_stats_for(car_name), car_name)
		return

	# =========================
	# NORMAL CAR SELECT
	# =========================

	Cars.on_car_selected(car_name)
	Cars.selected_car_name = car_name
	Cars.selected_car = Cars.car_scene_paths.get(car_name, "")
	Cars.selected_color = car_colors.get(car_name, [])[color_index]

	Cars.save_color()
	Cars.selected_body_kit = body_kit
	# A championship race already has its track.
	if ChampionshipState.championship_mode:
		get_tree().change_scene_to_file("res://Race/main.tscn")
		return
	get_tree().change_scene_to_file("res://UI/track_select.tscn")
func _on_back_btn_pressed() -> void:

	if Cars.dealership_mode:
		Cars.dealership_mode = false
		Cars.garage_mode = false
		get_tree().change_scene_to_file("res://UI/career.tscn")
		return

	if upgrade_mode:
		upgrade_mode = false
		$Control.show()
		$UpgradeMenu.hide()
		_place_preview()
		switch_car(0)   # show the figures with the new parts
		return

	if GameMode.game_mode == "Road Challenge":
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

	elif ChampionshipState.championship_mode:
		get_tree().change_scene_to_file("res://UI/championships.tscn")
	elif GameMode.game_mode == "Club Cups":
		get_tree().change_scene_to_file("res://UI/career.tscn")

	else:
		get_tree().change_scene_to_file("res://UI/mode_select.tscn")

	Cars.garage_mode = false
	Cars.dealership_mode = false
func _update_class_locks():
	# Free Race and Road Challenge share unlocks
	RoadChallengeSave.load_progress()
	if GameMode.game_mode == "Road Challenge":
		await get_tree().process_frame
		for tier: String in CLASS_BUTTONS:
			$Control/ClassList.get_node(CLASS_BUTTONS[tier]).disabled = not RoadChallengeSave.unlocked.get(tier, false)
		return

	# Normal modes → unlock everything
	for btn in $Control/ClassList.get_children():
		btn.disabled = false
func attempt_purchase(car_name: String):
	var price = car_prices.get(car_name, 0)

	if Cars.unlocked_cars.has(car_name) and Cars.unlocked_cars[car_name]["unlocked"]:
		print("Already owned:", car_name)
		return

	if Cars.player_money < price:
		print("Not enough money! Balance:", Cars.player_money)
		return

	# Deduct money and unlock car
	Cars.spend_money(price)
	Cars.unlock_car(car_name, "dealership")

	print("Purchased:", car_name, "for $", price)

	# Refresh UI
	_show_balance()
	$Control/PriceLabel.text = "Price: $" + str(price)


func _on_upgrades_pressed() -> void:
	if GameMode.game_mode != "Club Cups" or car_name == "":
		return  # upgrades disabled outside Club Cups
	upgrade_mode = true
	$Control.hide()
	$UpgradeMenu.show()
	_place_preview()
	_update_upgrade_menu()

# key in Cars.upgrades -> [text key, price of stage 1]. What they do: apply_stats() in Cars/base_car.gd.
const UPGRADES := {
	"engine": ["engine_tune", 2500],
	"weight": ["weight_reduction", 2000],
	"steering": ["steering", 1500],
	"brakes": ["brakes", 1800],
	"gears": ["gear_ratios", 2200],
	"gearbox": ["racing_gearbox", 3000],
	"suspension": ["sport_suspension", 2000],
}
const MAX_STAGE := 3

func _update_upgrade_menu() -> void:
	# Prize cars arrive without an entry.
	if not Cars.upgrades.has(car_name):
		Cars.upgrades[car_name] = {"engine": 0, "weight": 0, "steering": 0, "brakes": 0}
	var fitted: Dictionary = Cars.upgrades[car_name]
	var menu: Control = $UpgradeMenu
	Kit.clear(menu)
	var box := Kit.vbox(6)
	menu.add_child(box)
	box.position = Vector2(Kit.MARGIN, 84)
	box.size = Vector2(620, 540)
	box.add_child(Kit.label(car_name, 28, HudStyle.TEXT, true))
	for key: String in UPGRADES:
		var stage := int(fitted.get(key, 0))
		var cost: int = UPGRADES[key][1] * (stage + 1)
		var pips := []
		for i in MAX_STAGE:
			pips.append(i < stage)
		var row := _upgrade_row(box, UPGRADES[key][0], pips)
		if stage >= MAX_STAGE:
			row.add_child(Kit.label("MAX", 20, Kit.GOLD, true))
			continue
		row.add_child(Kit.label(Kit.money(cost), 20, Kit.GOLD if Cars.player_money >= cost else HudStyle.MUTED, true))
		var buy := Kit.button(Localization.translate("buy"), _buy_upgrade.bind(key), 17, true)
		buy.name = "Buy_" + key
		buy.custom_minimum_size = Vector2(120, 38)
		buy.disabled = Cars.player_money < cost
		row.add_child(buy)

	# Stiffness is a free setting that comes with the suspension.
	var stiff := clampi(int(fitted.get("stiffness", 0)), -MAX_STIFFNESS, MAX_STIFFNESS)
	var springs := int(fitted.get("suspension", 0)) > 0
	var marks := []
	for i in range(-MAX_STIFFNESS, MAX_STIFFNESS + 1):
		marks.append(springs and i == stiff)
	var tune := _upgrade_row(box, "stiffness", marks, "stiffness_info" if springs else "stiffness_locked")
	for step: int in [-1, 1]:
		var b := Kit.button(Localization.translate("softer" if step < 0 else "harder"), _set_stiffness.bind(stiff + step), 17)
		b.name = "Softer" if step < 0 else "Harder"
		b.custom_minimum_size = Vector2(104, 38)
		b.disabled = not springs or absi(stiff + step) > MAX_STIFFNESS
		tune.add_child(b)

# One line of the upgrade shop: name, what it does, a bar per stage. Returns the row, for its buttons.
func _upgrade_row(box: Control, title: String, pips: Array, info := "") -> HBoxContainer:
	var card := Kit.card(8)
	box.add_child(card)
	var row := Kit.hbox(12)
	card.add_child(row)
	var text := Kit.vbox(0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var head := Kit.hbox(12)
	text.add_child(head)
	var caption := Kit.label(Localization.translate(title), 18)
	caption.custom_minimum_size.x = 210   # the bars line up
	head.add_child(caption)
	var bars := Kit.hbox(5)
	bars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(bars)
	for on: bool in pips:
		var pip := ColorRect.new()
		pip.color = HudStyle.ACCENT if on else Kit.BORDER
		pip.custom_minimum_size = Vector2(22, 7)
		bars.add_child(pip)
	var what := Kit.label(Localization.translate(info if info else title + "_info"), 13, HudStyle.MUTED)
	what.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.add_child(what)
	return row

const MAX_STIFFNESS := 2

func _set_stiffness(value: int) -> void:
	var button := "Harder" if value > int(Cars.upgrades[car_name].get("stiffness", 0)) else "Softer"
	Cars.upgrades[car_name]["stiffness"] = clampi(value, -MAX_STIFFNESS, MAX_STIFFNESS)
	Cars.save_upgrades()
	_update_upgrade_menu()
	# The menu was rebuilt: keep a gamepad on the same button.
	for name_: String in [button, "Softer", "Harder"]:
		var b := $UpgradeMenu.find_child(name_, true, false) as Button
		if b and not b.disabled:
			b.grab_focus()
			return

func get_list_for_class(class_id: String) -> Array:
	return Cars.class_lists[class_id] if CLASS_BUTTONS.has(class_id) else []

func get_stats_for(name: String) -> Array:
	return get_base_stats_for(name)


func _buy_upgrade(key: String) -> void:
	var fitted: Dictionary = Cars.upgrades[car_name]
	var stage := int(fitted.get(key, 0))
	if stage >= MAX_STAGE or not Cars.spend_money(UPGRADES[key][1] * (stage + 1)):
		return
	fitted[key] = stage + 1
	Cars.save_upgrades()
	_show_balance()
	_update_upgrade_menu()

func _class_has_eligible(raw_list: Array) -> bool:
	var filtered := _get_filtered_list(raw_list)
	return not filtered.is_empty()
func _kmh_to_mph(kmh: float) -> float:
	return kmh * 0.621371

func _zero_to_hundred_to_mph(time: float) -> float:
	# 0–100 km/h → 0–62 mph
	return time  # acceleration time stays the SAME

func _apply_speed_unit_to_ui():

	var zero_label = $Control/CarStats/ZeroToHundredLabel
	var top_label = $Control/CarStats/TopSpeedLabel

	var zero_text = zero_label.text
	var top_text = top_label.text

	var zero_val := 0.0
	var top_val := 0.0

	if ":" in zero_text:
		zero_val = float(
			zero_text.split(":")[1]
			.strip_edges()
			.replace("s", "")
		)

	if ":" in top_text:
		var speed_part = top_text.split(":")[1].strip_edges()
		top_val = float(speed_part.split(" ")[0])

	if SpeedSettings.SPEED_UNIT == "mph":

		zero_label.text = \
			"0-62 MPH: %.2fs" % zero_val

		top_label.text = \
			Localization.translate("top_speed") + ": " \
			+ str(int(top_val * 0.621371)) \
			+ " MPH"

	else:

		zero_label.text = \
			Localization.translate("zero_to_hundred") + ": " \
			+ ("%.2fs" % zero_val)

		top_label.text = \
			Localization.translate("top_speed") + ": " \
			+ str(int(top_val)) \
			+ " " \
			+ Localization.translate("kmh")
# =========================================================
# LAYOUT
# Classes on the left, the car in the middle, its figures and the main button on
# the right. The upgrade shop uses the left half and keeps the car on the right.
# =========================================================
const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")
const TrackMap = preload("res://UI/track_map.gd")

const PREVIEW := Rect2(340, 184, 568, 440)
const PREVIEW_GARAGE := Rect2(340, 184, 568, 340)   # leaves room for the garage buttons
const PREVIEW_UPGRADES := Rect2(690, 150, 560, 420)
# class id in Cars.class_lists -> button in ClassList
const CLASS_BUTTONS := {
	"tier1": "Tier1", "tier2": "Tier2", "tier3": "Tier3", "tier4": "Tier4",
	"tier5": "Tier5", "tier6": "Tier6", "tier7": "Tier7",
}
# The stripe on each tier's button.
const TIER_COLORS := {
	"tier1": Color8(67, 176, 92), "tier2": Color8(58, 134, 226), "tier3": Color8(150, 98, 62), "tier4": Color8(240, 205, 62),
	"tier5": Color8(242, 142, 44), "tier6": Color8(222, 58, 58), "tier7": Color8(158, 88, 214),
}

func _set_rect(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	c.position = Vector2(x, y)
	c.size = Vector2(w, h)

func _show_balance() -> void:
	$MoneyLabel.text = Localization.translate("balance") + "  " + Kit.money(Cars.player_money)

func _restyle() -> void:
	var backdrop := Control.new()
	add_child(backdrop)
	move_child(backdrop, 0)
	HudStyle.fill_screen(backdrop)
	Kit.add_background(backdrop)
	var title := "select_car"
	if Cars.garage_mode:
		title = "garage"
	elif Cars.dealership_mode:
		title = "car_dealership"
	Kit.add_title(backdrop, Localization.translate(title))
	if ChampionshipState.championship_mode and not Cars.garage_mode and not Cars.dealership_mode:
		var cup := ChampionshipState.active_cup
		var event: Array = ClubCups.get_events(cup)[ChampionshipState.active_event]
		var info := Kit.label("%s  ·  %s  ·  %s" % [Localization.translate(cup), Kit.mode_name(event[0]), TrackMap.display_name(event[1])], 18, HudStyle.MUTED)
		backdrop.add_child(info)
		Kit.stretch(info)
		_set_rect(info, 380, 22, 520, 40)

	for l: Label in [$MoneyLabel, $Control/CarStats/PriceLabel, $Control/Label, $Control/Cars/CarName]:
		l.set_meta("no_auto_translate", true)
		l.add_theme_font_override("font", HudStyle.display_font())
	_set_rect($MoneyLabel, 912, 5, 320, 72)
	$MoneyLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	$MoneyLabel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	$MoneyLabel.add_theme_font_size_override("font_size", 26)
	$MoneyLabel.add_theme_color_override("font_color", Kit.GOLD)

	var classes: VBoxContainer = $Control/ClassList
	classes.add_theme_constant_override("separation", 6)
	_set_rect.call_deferred(classes, Kit.MARGIN, 100, 272, 528)   # once the buttons have their new width
	for tier: String in CLASS_BUTTONS:
		var b: Button = classes.get_node(CLASS_BUTTONS[tier])
		b.clip_text = true
		b.text = Localization.translate(tier)
		b.set_meta("no_auto_translate", true)
		Kit.style_button(b, 19, false, 4)
		b.custom_minimum_size = Vector2(272, 42)
		b.pressed.connect(_open_tier.bind(tier))
		b.pressed.connect(_mark_class.bind(b))
		var stripe := ColorRect.new()
		stripe.color = TIER_COLORS[tier]
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stripe.position = Vector2(8, 9)
		stripe.size = Vector2(6, 24)
		b.add_child(stripe)

	_set_rect($Control/Cars, 340, 74, 568, 50)
	$Control/Cars/CarName.add_theme_font_size_override("font_size", 38)
	$Control/Cars/CarName.add_theme_color_override("font_color", HudStyle.TEXT)
	_set_rect($Control/ColorSelector, 340, 148, 568, 28)
	_place_preview()

	# Garage: body kits and upgrades under the car.
	var x := 340.0
	for b: Button in [$StockBtn, $Control/BodyKit1Button, $Control/BodyKit2Button, $Control/UpgradesButton]:
		b.text = b.text.strip_edges()
		Kit.style_button(b, 17, b == $Control/UpgradesButton)
		_set_rect(b, x, 534, 136, 46)
		x += 144
	_set_rect($Control/GarageInfo, 340, 592, 568, 30)
	$Control/GarageInfo.add_theme_color_override("font_color", HudStyle.MUTED)

	var card := Panel.new()
	card.add_theme_stylebox_override("panel", Kit.box(Kit.CARD, Kit.BORDER))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Control.add_child(card)
	$Control.move_child(card, 0)
	_set_rect(card, 924, 100, 308, 484)
	_set_rect($Control/CarStats, 942, 112, 272, 460)
	$Control/CarStats.add_theme_constant_override("separation", 0)
	for l in $Control/CarStats.get_children():
		if l is Label:
			l.add_theme_font_size_override("font_size", 16)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	$Control/CarStats/PriceLabel.add_theme_font_size_override("font_size", 24)
	$Control/CarStats/PriceLabel.add_theme_color_override("font_color", Kit.GOLD)
	_set_rect($Control/Label, 924, 592, 308, 40)
	$Control/Label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	$Select.text = $Select.text.strip_edges()
	Kit.style_button($Select, 24, true)
	_set_rect($Select, 924, 642, 308, 54)
	Kit.style_button($BackBtn, 20)
	_set_rect($BackBtn, Kit.MARGIN, 642, 272, 54)
	var compare := Kit.button(Localization.translate("compare_cars"), _open_compare, 20)
	compare.name = "CompareButton"
	$Control.add_child(compare)
	_set_rect(compare, 340, 642, 568, 54)

	var camera: Camera3D = $SubViewportContainer/SubViewport/CarPreview/PreviewCamera
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.8, 0.9)
	env.ambient_light_energy = 0.6
	camera.environment = env

func _preview_rect() -> Rect2:
	if upgrade_mode:
		return PREVIEW_UPGRADES
	return PREVIEW_GARAGE if Cars.garage_mode else PREVIEW

func _place_preview() -> void:
	var r := _preview_rect()
	$SubViewportContainer.stretch = true
	_set_rect($SubViewportContainer, r.position.x, r.position.y, r.size.x, r.size.y)
	if preview_car:
		_frame_preview(preview_car)

func _mark_class(button: Button) -> void:
	for b: Button in $Control/ClassList.get_children():
		Kit.mark_selected(b, b == button)

const PREVIEW_FILL := 0.76   # share of the preview's width the car takes; lower = smaller car
var preview_centre := Vector3.ZERO   # middle of the model on the ground plane, in its own space

# Point the camera so every car, from a roadster to an H1, fills the frame while it turns.
func _frame_preview(car: Node3D) -> void:
	if not is_instance_valid(car) or not car.is_inside_tree():
		return
	var model: Node3D = car.get_node_or_null("ModelRoot")
	if model == null:
		model = car
	var to_model := model.global_transform.affine_inverse()
	var bounds := AABB()
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree() and mesh.mesh:
			var b := to_model * mesh.global_transform * mesh.get_aabb()
			bounds = bounds.merge(b) if bounds.has_surface() else b
	if not bounds.has_surface():
		return
	var centre := bounds.get_center()
	preview_centre = Vector3(centre.x, 0, centre.z)
	model.position = -(model.transform.basis * preview_centre)
	var size_scale := model.global_transform.basis.get_scale().x
	var reach := Vector2(bounds.size.x, bounds.size.z).length() / 2.0 * size_scale
	var middle := preview_holder.global_position + Vector3.UP * centre.y * size_scale
	var camera: Camera3D = $SubViewportContainer/SubViewport/CarPreview/PreviewCamera
	var view := _preview_rect().size
	var distance := reach / (tan(deg_to_rad(camera.fov / 2.0)) * view.x / view.y * PREVIEW_FILL)
	camera.global_position = middle + Vector3(0, distance * 0.3, distance)
	camera.look_at(middle)
	camera.make_current()

# =========================================================
# STAT BARS
# Speed / Acceleration / Handling / Braking as bars at the top of the stat
# column, so cars can be compared at a glance, with the spec sheet below. Ranges cover every car in the game.
# =========================================================
const STAT_RANGES := {
	"speed": [160.0, 350.0],        # top speed, km/h
	"acceleration": [14.0, 3.0],    # 0-100 time, s (lower is better)
	"handling": [1.3, 3.8],         # turn_speed
	"braking": [8.0, 24.0],         # brake_strength
}
var stat_bars := {}

func _build_stat_bars() -> void:
	# Let the 3D car preview sit on the dark background instead of a grey box.
	var preview_vp := get_node_or_null("SubViewportContainer/SubViewport") as SubViewport
	if preview_vp:
		preview_vp.transparent_bg = true

	var stats_box: VBoxContainer = $Control/CarStats
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("#FF5A1F")
	bar_fill.set_corner_radius_all(4)
	var bars := VBoxContainer.new()
	bars.name = "StatBars"
	bars.add_theme_constant_override("separation", 4)
	stats_box.add_child(bars)
	stats_box.move_child(bars, 0)

	for key in ["speed", "acceleration", "handling", "braking"]:
		var row := HBoxContainer.new()
		var name_label := Label.new()
		name_label.text = Localization.translate("stat_" + key)
		name_label.custom_minimum_size.x = 124
		name_label.add_theme_font_size_override("font_size", 16)
		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 1.0
		bar.step = 0.001
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(110, 10)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.add_theme_stylebox_override("fill", bar_fill)
		bar.add_theme_stylebox_override("background", Kit.box(Kit.BORDER, Color.TRANSPARENT, Color.TRANSPARENT, 0))
		row.add_child(name_label)
		row.add_child(bar)
		bars.add_child(row)
		stat_bars[key] = bar

func _stat_ratio(key: String, value: float) -> float:
	var r: Array = STAT_RANGES[key]
	return clampf((value - r[0]) / (r[1] - r[0]), 0.04, 1.0)

func _stat_ratios(cc) -> Dictionary:
	var drivetrain := 1.0
	if cc.transmission == "Four wheel drive":
		drivetrain = 1.08
	elif cc.transmission == "Rear wheel drive":
		drivetrain = 0.96
	return {
		"speed": _stat_ratio("speed", cc.top_speed_kmh),
		"acceleration": _stat_ratio("acceleration", cc.zero_to_hundred),
		"handling": _stat_ratio("handling", cc.turn_speed * drivetrain * cc.springs_kind.grip),
		"braking": _stat_ratio("braking", cc.brake_strength),
	}

func _update_stat_bars(cc) -> void:
	if cc == null or stat_bars.is_empty():
		return
	var ratios := _stat_ratios(cc)
	for key in stat_bars:
		stat_bars[key].value = ratios[key]

# =========================================================
# COMPARE
# A table of the cars on offer (UI/car_compare.gd). Choosing one shows it here.
# =========================================================
const CarCompare = preload("res://UI/car_compare.gd")
var _compare: Control = null

func _open_compare() -> void:
	if car_class == "" or is_instance_valid(_compare):
		return
	_compare = CarCompare.new()
	_compare.setup(_compare_entries, car_name)
	_compare.picked.connect(_on_compare_picked)
	_compare.tree_exited.connect(func(): if is_inside_tree(): $Control/CompareButton.grab_focus())
	add_child(_compare)

func _on_compare_picked(entry: Dictionary) -> void:
	_compare.queue_free()
	if entry.class_id != car_class:
		$Control/ClassList.get_node(CLASS_BUTTONS[entry.class_id]).pressed.emit()
	var index := _get_filtered_list(get_list_for_class(car_class)).find(entry.name)
	if index >= 0:
		switch_car(index - car_index)

func _compare_entries(all_classes: bool) -> Array:
	var entries := []
	var seen := {}
	var open_class := car_class   # _get_filtered_list() reads it
	for class_id: String in (CLASS_BUTTONS.keys() if all_classes else [open_class]):
		var button: Button = $Control/ClassList.get_node_or_null(CLASS_BUTTONS.get(class_id, "-"))
		if all_classes and (button == null or button.disabled or not button.visible):
			continue
		car_class = class_id
		for car: String in _get_filtered_list(get_list_for_class(class_id)):
			var cc: CarController = null if seen.has(car) else _car_stats(car)
			if cc == null:
				continue
			seen[car] = true
			var e := _stat_ratios(cc)
			e["overall"] = (e.speed + e.acceleration + e.handling + e.braking) / 4.0
			var mph: bool = SpeedSettings.SPEED_UNIT == "mph"
			e["text"] = {
				"overall": "%.1f" % (e.overall * 10.0),
				"speed": "%d MPH" % int(_kmh_to_mph(cc.top_speed_kmh)) if mph else "%d %s" % [int(cc.top_speed_kmh), Localization.translate("kmh")],
				"acceleration": "%.1f s" % cc.zero_to_hundred,
				"handling": "%.1f" % (e.handling * 10.0),
				"braking": "%.1f" % (e.braking * 10.0),
			}
			e["name"] = car
			e["class_id"] = class_id
			e["class_label"] = button.text if button else ""
			entries.append(e)
			cc.free()
	car_class = open_class
	return entries

# Nodes base_car.gd looks up with @onready; empty stand-ins are enough to read the figures.
const CAR_NODES := [
	"ModelRoot/WheelHolder", "ModelRoot/WheelHolder3", "RevPlayer", "BrakePlayer",
	"CrashPlayer", "SkidPlayer", "ForwardRef",
]

# A car's figures, upgrades included, without loading its 3D model. Free it after use.
func _car_stats(car: String) -> CarController:
	for dependency in ResourceLoader.get_dependencies(car_scene_paths.get(car, "")):
		var path := dependency.get_slice("::", dependency.get_slice_count("::") - 1)
		if not path.ends_with(".gd"):
			continue
		var script := load(path) as GDScript
		var base := script.get_base_script() if script else null
		if base != CarController:
			continue
		var cc: CarController = script.new()
		for node_path in CAR_NODES:
			var parent: Node = cc
			for part: String in node_path.split("/"):
				var child := parent.get_node_or_null(part)
				if child == null:
					child = Node.new()
					child.name = part
					parent.add_child(child)
				parent = child
		cc._ready()          # only the car's own _ready(), which sets its figures
		cc.car_name = car
		cc.apply_stats()
		return cc
	return null

func _update_live_stats(cc):

	if cc == null:
		return

	_update_stat_bars(cc)

	$Control/CarStats/SuspensionLabel.text = \
		Localization.translate("suspension") + ": " + \
		Localization.translate("springs_" + Localization.normalize_key(cc.suspension))

	$Control/CarStats/GearboxLabel.text = \
		Localization.translate("gearbox") + ": " + \
		Localization.translate("speed_" + cc.gearbox.to_lower()) % cc.gear_count

	$Control/CarStats/HPLabel.text = \
		Localization.translate("hp") + ": " + str(int(cc.horsepower))

	$Control/CarStats/WeightLabel.text = \
		Localization.translate("weight") + ": " + str(int(cc.mass)) + " KG"

	if SpeedSettings.SPEED_UNIT == "mph":

		$Control/CarStats/ZeroToHundredLabel.text = \
			"0-62 MPH: %.2fs" % cc.zero_to_hundred

		$Control/CarStats/TopSpeedLabel.text = \
			Localization.translate("top_speed") + ": " \
			+ str(int(cc.top_speed_kmh * 0.621371)) \
			+ " MPH"

	else:

		$Control/CarStats/ZeroToHundredLabel.text = \
			Localization.translate("zero_to_hundred") + ": " \
			+ ("%.2fs" % cc.zero_to_hundred)

		$Control/CarStats/TopSpeedLabel.text = \
			Localization.translate("top_speed") + ": " \
			+ str(int(cc.top_speed_kmh)) \
			+ " " \
			+ Localization.translate("kmh")
func _on_language_changed():
	if car_name != "":
		update_car_ui(get_stats_for(car_name), car_name)
func localize_stat_line(line: String) -> String:
	var parts = line.split(":")

	if parts.size() != 2:
		return line

	var left = Localization.normalize_key(parts[0])
	var right = Localization.normalize_key(parts[1].strip_edges())

	return Localization.translate(left) + ": " + \
		Localization.translate(right)


func _on_body_kit_1_button_pressed() -> void:

	if not car_has_bodykits():
		return

	var kit1 = preview_car.get_node_or_null("ModelRoot/BodyKit1")
	var kit2 = preview_car.get_node_or_null("ModelRoot/BodyKit2")

	if body_kit != 1:

		if Cars.player_money < 3000:
			$Control/Label.text = "NEED $3000"
			$Control/Label.modulate = Color.RED
			return

		Cars.spend_money(3000)

	body_kit = 1

	if kit1:
		kit1.visible = true

	if kit2:
		kit2.visible = false

	$Control/ColorSelector.show()

	if Cars.unlocked_cars.has(car_name) and Cars.garage_mode:
		Cars.unlocked_cars[car_name]["body_kit"] = body_kit
		Cars.save_unlocked_cars()
func _on_body_kit_2_button_pressed() -> void:
	if not car_has_bodykits():
		return

	var kit1 = preview_car.get_node_or_null("ModelRoot/BodyKit1")
	var kit2 = preview_car.get_node_or_null("ModelRoot/BodyKit2")

	if body_kit != 2:

		if Cars.player_money < 8000:
			$Control/Label.text = "NEED $8000"
			$Control/Label.modulate = Color.RED
			return

		Cars.spend_money(8000)

	body_kit = 2

	if kit1:
		kit1.visible = false

	if kit2:
		kit2.visible = true

	color_index = 0
	apply_color_to_preview(Color.WHITE)

	$Control/ColorSelector.hide()

	if GameMode.game_mode == "Club Cups":
		Cars.unlocked_cars[car_name]["body_kit"] = 2
		Cars.save_unlocked_cars()
func _on_stock_btn_pressed() -> void:
	body_kit = 0

	var kit1 = preview_car.get_node_or_null("ModelRoot/BodyKit1")
	var kit2 = preview_car.get_node_or_null("ModelRoot/BodyKit2")

	if kit1:
		kit1.visible = false

	if kit2:
		kit2.visible = false

	$Control/ColorSelector.show()

	Cars.unlocked_cars[car_name]["body_kit"] = 0
	Cars.save_unlocked_cars()
func car_has_bodykits() -> bool:
	return car_name in [
		"Schroder 4Terrain",
		"Schroder Smokescreen",
		"Strandberg Artifact",
		"Brutus Eurocar",
		"Berkshire Siamese",
		"Strandberg Fastback",
		"Schroder Compaque",
		"Strandberg Brick",
		"Eisenach Margay",
		"Schroder Atrix Q32",
		"Brutus Matador",
		"Kronstadt Kompressor",
		"Brutus Viper",
		"Mir Cars Hutch",
		"Brutus Pillager",
		"Brutus Haymaker",
		"Brutus Haymaker Mini",
		"Brutus Monstertruck",
		"Brutus BR9",
		"Sochaux Mistral",
		"Strandberg Colosso",
		"Brutus Matador II",
		"Zenith Horizon",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Bartoli Serpent",
		"Zenith Trumpet",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Brutus Swinger",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Kestrel Speedster",
		"Kronstadt President",
		"Schroder Predator",
		"Eisenach Formula",
		"Kronstadt Trackster"
	]
