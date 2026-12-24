extends Node

# ============================================================
#  FULL CLASS LIST (LOCAL — SELF-CONTAINED)
# ============================================================
var completed_cups: Array = []
# Cash for winning a single Club Cups race (all race win screens pay this).
const RACE_WIN_REWARD := 7000
var cash_rewards := {
	# Grows steadily through the career order below.
	"colossus": 2500,
	"street_tuners": 3000,
	"muscle_hustle": 3500,
	"v6_engines": 4000,
	"zenith_competition": 4500,
	"businessman_racers": 5000,
	"japanese_cup": 5500,
	"diesel_masters": 6000,
	"boost_club": 6500,
	"rally_legends": 7000,
	"all_wheel_grip": 7500,
	"urban_performance_cars": 8500,
	"eisenach_cup": 9500,
	"low_displacement_challenge": 10500,
	"colin_tribute": 12000,
	"speedster_tournament": 13000,
	"featherweights": 14500,
	"stingray_competition": 16500,
	"drop_top_challenge": 18500,
	"coupe_clash": 20000,
	"nineties_heroes": 23000,
	"sleeper_showdown": 26000,
	"japan_vs_germany": 29000,
	"british_invasion": 32000,
	"under_400_hp": 36000,
	"german_cup": 40000,
	"swedish_cup": 44000,
	"england_vs_italy": 50000,
	"gentleman_racers": 55000,
	"grand_touring": 60000,
	"transatlantic": 70000,
	"american_thunder": 75000,
	"v8_fury": 85000,
	"kestrel_max": 95000,
	"sport_racing": 110000,
	"v12_engines": 120000,
	"supercars": 135000,
	"track_cars": 150000
}
var class_lists: Dictionary = {
	"suv": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Schroder Nomad",
		"Mir Cars Nightwolf"
	],

	"compact": [
		"Straeda Volant",
		"Eisenach Bengal",
		"Schroder Atrix Q32",
		"Berkshire Siamese",
		"Schroder Rally",
		"Strandberg Courier"
	],

	"muscle": [
		"Brutus Widowmaker",
		"Mir Cars Hutch"
	],

	"sedans": [
		"Mir Cars Goblin",
		"Kuro Vault",
		"Strandberg Jetstream",
		"Schroder Prince",
		"Berkshire Mocha",
		"Sochaux Mistral"
	],

	"urban": [
		"Brutus Mammoth",
		"Berkshire Greyhound",
		"Zenith Panther",
		"Zenith Centerback",
		"Kronstadt Atrocity",
		"Brutus Dragster"
	],

	"sport": [
		"Zenith Horizon",
		"Kuro Serenity",
		"Brutus Matador II",
		"Schroder Comet",
		"Berkshire Blunt",
		"Berkshire Ocelot"
	],

	"sport_racing": [
		"Berkshire V12-S",
		"Bartoli Cruiser",
		"Berkshire Tempest",
		"Brutus Venom",
		"Kestrel Battleaxe"
	],

	"supercars": [
		"Linetti Shepherd",
		"Linetti Firestorm",
		"Linetti Terror",
		"Mir Cars Raptor"
	],

	"track_cars": [
		"Kestrel Guillotine",
		"Brutus Thunderbolt",
		"Mir Cars Athletic C70",
		"Bartoli Track Cruiser"
	],

	"special": [
		"Berkshire Sheriff"
	],

	"everyman": [
		"Hoshi Orion",
		"Kaze Typhoon",
		"Zenith Stingray",
		"Brutus Matador",
		"Mir Cars Meridian",
		"Schroder Smokescreen"
	],

	"sports_roadster": [
		"Brutus Sunstrike",
		"Kestrel Speedster",
		"Brutus Stormbird",
		"Eisenach Lynx",
		"Berkshire Falcon",
		"Kronstadt Regent"
	],
	"lightweight_scouts": [
		"Tsubasa Raiden",
		"Kestrel Seabird",
		"Kaze Sprite",
		"Kuro Kitsune",
		"Eisenach Margay"
	],
	"luxury_boat": [
		"Zenith Diplomat",
		"Brutus Miami",
		"Brutus Ambassador",
		"Kronstadt Baron",
		"Schroder Chancellor",
		"Strandberg Admiral"
	],
	"sports_wagon": [
		"Strandberg Predator",
		"Strandberg Slipstream",
		"Brutus Picador",
		"Schroder Blitz",
		"Eisenach Caracal",
		"Kronstadt Viscount"
	],
	"colossus": [
	"Colossus Titan Max",
	"Colossus Behemoth",
	"Schroder Nomad",
	"Mir Cars Nightwolf"
	],

	"street_tuners": [
		"Straeda Volant",
		"Eisenach Bengal",
		"Schroder Atrix Q32",
		"Berkshire Siamese",
		"Schroder Rally",
		"Strandberg Courier"
	],

	"muscle_hustle": [
		"Mir Cars Hutch",
		"Brutus Widowmaker"
	],
	"v6_engines": [
		"Schroder Atrix Q32",
		"Zenith Horizon",
		"Zenith Stingray",
		"Brutus Matador II",
		"Brutus Matador",
		"Sochaux Mistral",
		"Mir Cars Meridian",
		"Berkshire Ocelot",
		"Brutus Picador",
		"Schroder Blitz"
	],

	"zenith_competition": [
		"Zenith Horizon",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Zenith Stingray",
		"Zenith Panther"
	],

	"businessman_racers": [
		"Brutus Miami",
		"Kuro Vault",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Mir Cars Goblin",
		"Zenith Stingray",
		"Berkshire Mocha",
		"Berkshire Siamese",
		"Schroder Prince",
		"Brutus Dragster",
		"Brutus Ambassador",
		"Kronstadt Baron",
		"Berkshire Greyhound",
		"Berkshire Blunt",
		"Sochaux Mistral",
		"Mir Cars Meridian",
		"Berkshire Ocelot",
		"Eisenach Caracal",
		"Kronstadt Viscount",
		"Schroder Chancellor",
		"Strandberg Admiral"
	],

	"japanese_cup": [
		"Zenith Horizon",
		"Mir Cars Nightwolf",
		"Kuro Vault",
		"Kuro Serenity",
		"Zenith Stingray",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Kaze Typhoon",
		"Hoshi Orion",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Zenith Panther",
		"Kuro Kitsune"
	],

	"diesel_masters": [
		"Berkshire Siamese",
		"Strandberg Courier",
		"Colossus Titan Max",
		"Schroder Nomad",
		"Sochaux Mistral",
		"Mir Cars Nightwolf",
		"Eisenach Lynx",
		"Kronstadt Baron",
		"Schroder Smokescreen",
		"Berkshire Ocelot",
		"Eisenach Caracal"
	],

	"all_wheel_grip": [
		"Schroder Atrix Q32",
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Schroder Prince",
		"Mir Cars Nightwolf",
		"Schroder Nomad",
		"Schroder Rally",
		"Brutus Matador II",
		"Kaze Typhoon",
		"Hoshi Orion",
		"Zenith Panther",
		"Kronstadt Atrocity",
		"Schroder Blitz",
		"Schroder Chancellor",
		"Strandberg Admiral"
	],

	"urban_performance_cars": [
		"Brutus Mammoth",
		"Kronstadt Atrocity",
		"Brutus Dragster",
		"Zenith Centerback",
		"Zenith Panther",
		"Berkshire Greyhound"
	],

	"eisenach_cup": [
		"Eisenach Bengal",
		"Eisenach Lynx",
		"Eisenach Caracal",
		"Eisenach Margay"
	],

	"v8_fury": [
		"Mir Cars Hutch",
		"Kuro Vault",
		"Mir Cars Goblin",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Bartoli Cruiser",
		"Kuro Serenity",
		"Brutus Mammoth",
		"Brutus Miami",
		"Kronstadt Atrocity",
		"Berkshire Mocha",
		"Berkshire Blunt",
		"Kestrel Speedster",
		"Brutus Stormbird",
		"Brutus Dragster",
		"Brutus Ambassador",
		"Berkshire Greyhound",
		"Colossus Behemoth",
		"Brutus Venom",
		"Brutus Widowmaker",
		"Berkshire Falcon",
		"Zenith Panther",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Schroder Chancellor"
	],

	"berkshire_cup": [
		"Berkshire Siamese",
		"Berkshire Blunt",
		"Berkshire Mocha",
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Berkshire Greyhound",
		"Berkshire Falcon",
		"Berkshire Ocelot"
	],

	"drop_top_challenge": [
		"Straeda Volant",
		"Schroder Atrix Q32",
		"Kestrel Speedster",
		"Brutus Stormbird",
		"Brutus Sunstrike",
		"Eisenach Lynx",
		"Kaze Sprite",
		"Berkshire Falcon",
		"Kronstadt Regent"
	],

	"under_400_hp": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Nightwolf",
		"Schroder Nomad",
		"Straeda Volant",
		"Zenith Stingray",
		"Schroder Atrix Q32",
		"Eisenach Bengal",
		"Berkshire Siamese",
		"Zenith Horizon",
		"Kuro Serenity",
		"Berkshire Mocha",
		"Mir Cars Goblin",
		"Brutus Miami",
		"Kuro Vault",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Schroder Prince",
		"Brutus Mammoth",
		"Strandberg Predator",
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Schroder Comet",
		"Schroder Rally",
		"Brutus Matador",
		"Brutus Stormbird",
		"Brutus Matador II",
		"Kaze Typhoon",
		"Hoshi Orion",
		"Strandberg Courier",
		"Brutus Sunstrike",
		"Eisenach Lynx",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Brutus Ambassador",
		"Kronstadt Baron",
		"Strandberg Jetstream",
		"Berkshire Greyhound",
		"Mir Cars Hutch",
		"Brutus Dragster",
		"Kronstadt Atrocity",
		"Bartoli Cruiser",
		"Brutus Widowmaker",
		"Berkshire Falcon",
		"Sochaux Mistral",
		"Mir Cars Meridian",
		"Kuro Kitsune",
		"Schroder Smokescreen",
		"Berkshire Ocelot",
		"Strandberg Slipstream",
		"Brutus Picador",
		"Schroder Blitz",
		"Eisenach Caracal",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Eisenach Margay",
		"Schroder Chancellor",
		"Strandberg Admiral"
	],

	"low_displacement_challenge": [
		"Straeda Volant",
		"Kestrel Seabird",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Hoshi Orion",
		"Brutus Sunstrike",
		"Kuro Kitsune",
		"Schroder Smokescreen"
	],

	"swedish_cup": [
		"Strandberg Predator",
		"Strandberg Courier",
		"Strandberg Jetstream",
		"Strandberg Slipstream",
		"Strandberg Admiral"
	],

	"gentleman_racers": [
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Berkshire V12-S",
		"Kuro Serenity",
		"Bartoli Cruiser",
		"Berkshire Mocha",
		"Berkshire Tempest",
		"Schroder Comet",
		"Kronstadt Baron",
		"Eisenach Lynx",
		"Berkshire Falcon",
		"Berkshire Ocelot",
		"Kronstadt Regent"
	],

	"american_thunder": [
		"Mir Cars Hutch",
		"Brutus Dragster",
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Goblin",
		"Brutus Miami",
		"Brutus Mammoth",
		"Brutus Venom",
		"Brutus Thunderbolt",
		"Brutus Matador",
		"Brutus Stormbird",
		"Brutus Matador II",
		"Brutus Sunstrike",
		"Brutus Ambassador",
		"Mir Cars Raptor",
		"Brutus Widowmaker",
		"Mir Cars Meridian",
		"Brutus Picador"
	],

	"british_invasion": [
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Berkshire Siamese",
		"Berkshire Blunt",
		"Berkshire Mocha",
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Kestrel Battleaxe",
		"Kestrel Guillotine",
		"Straeda Volant",
		"Berkshire Greyhound",
		"Berkshire Falcon",
		"Berkshire Ocelot"
	],

	"grand_touring": [
		"Bartoli Cruiser",
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Brutus Stormbird",
		"Kuro Serenity",
		"Eisenach Lynx",
		"Berkshire Falcon",
		"Kronstadt Regent"
	],

	"german_cup": [
		"Schroder Atrix Q32",
		"Eisenach Bengal",
		"Kronstadt Atrocity",
		"Schroder Prince",
		"Schroder Comet",
		"Schroder Rally",
		"Eisenach Lynx",
		"Kronstadt Baron",
		"Schroder Nomad",
		"Schroder Smokescreen",
		"Schroder Blitz",
		"Eisenach Caracal",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Eisenach Margay",
		"Schroder Chancellor"
	],

	"kestrel_max": [
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Kestrel Battleaxe",
		"Kestrel Guillotine"
	],

	"v12_engines": [
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Linetti Firestorm",
		"Linetti Terror",
		"Bartoli Track Cruiser",
		"Mir Cars Athletic C70"
	],

	"england_vs_italy": [
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Kestrel Battleaxe",
		"Kestrel Guillotine",
		"Berkshire Siamese",
		"Berkshire Blunt",
		"Berkshire Mocha",
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Bartoli Cruiser",
		"Bartoli Track Cruiser",
		"Linetti Shepherd",
		"Linetti Firestorm",
		"Linetti Terror",
		"Straeda Volant",
		"Berkshire Greyhound",
		"Mir Cars Athletic C70",
		"Berkshire Falcon",
		"Berkshire Ocelot"
	],

	"japan_vs_germany": [
		"Zenith Horizon",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Kuro Vault",
		"Mir Cars Nightwolf",
		"Zenith Stingray",
		"Schroder Atrix Q32",
		"Kuro Serenity",
		"Eisenach Bengal",
		"Kronstadt Atrocity",
		"Schroder Prince",
		"Schroder Comet",
		"Schroder Rally",
		"Kronstadt Baron",
		"Zenith Panther",
		"Hoshi Orion",
		"Kaze Typhoon",
		"Eisenach Lynx",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Schroder Nomad",
		"Kuro Kitsune",
		"Schroder Smokescreen",
		"Schroder Blitz",
		"Eisenach Caracal",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Eisenach Margay",
		"Schroder Chancellor"
	],

	"colin_tribute": [
		"Kestrel Seabird"
	],

	"speedster_tournament": [
		"Kestrel Speedster"
	],

	"boost_club": [
		"Straeda Volant",
		"Strandberg Predator",
		"Berkshire Siamese",
		"Schroder Rally",
		"Brutus Matador II",
		"Kaze Typhoon",
		"Hoshi Orion",
		"Strandberg Courier",
		"Brutus Sunstrike",
		"Strandberg Jetstream",
		"Colossus Titan Max",
		"Berkshire Blunt",
		"Schroder Nomad",
		"Sochaux Mistral",
		"Mir Cars Nightwolf",
		"Eisenach Lynx",
		"Kuro Kitsune",
		"Kronstadt Baron",
		"Schroder Smokescreen",
		"Berkshire Ocelot",
		"Strandberg Slipstream",
		"Schroder Blitz",
		"Eisenach Caracal",
		"Strandberg Admiral"
	],

	"rally_legends": [
		"Schroder Rally",
		"Hoshi Orion",
		"Straeda Volant",
		"Strandberg Jetstream",
		"Eisenach Margay"
	],

	"featherweights": [
		"Kestrel Seabird",
		"Straeda Volant",
		"Schroder Comet",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Brutus Sunstrike",
		"Kestrel Speedster",
		"Kuro Kitsune",
		"Schroder Smokescreen",
		"Eisenach Margay"
	],

	"coupe_clash": [
		"Zenith Horizon",
		"Kuro Serenity",
		"Schroder Comet",
		"Schroder Rally",
		"Kestrel Seabird",
		"Kuro Kitsune",
		"Eisenach Margay"
	],

	"nineties_heroes": [
		"Schroder Comet",
		"Schroder Rally",
		"Kuro Vault",
		"Zenith Diplomat",
		"Kuro Serenity",
		"Strandberg Predator",
		"Brutus Matador",
		"Brutus Ambassador",
		"Mir Cars Nightwolf",
		"Kuro Kitsune",
		"Schroder Blitz",
		"Kronstadt Regent",
		"Schroder Chancellor"
	],

	"sleeper_showdown": [
		"Kronstadt Atrocity",
		"Strandberg Predator",
		"Berkshire Mocha",
		"Schroder Prince",
		"Brutus Mammoth",
		"Zenith Centerback",
		"Brutus Matador",
		"Brutus Matador II",
		"Kaze Typhoon",
		"Brutus Dragster",
		"Hoshi Orion",
		"Strandberg Jetstream",
		"Berkshire Greyhound",
		"Brutus Miami",
		"Schroder Smokescreen",
		"Strandberg Slipstream",
		"Brutus Picador",
		"Schroder Blitz",
		"Kronstadt Viscount"
	],

	"transatlantic": [
		"Mir Cars Hutch",
		"Brutus Dragster",
		"Brutus Venom",
		"Berkshire Blunt",
		"Berkshire V12-S",
		"Bartoli Cruiser",
		"Schroder Comet",
		"Brutus Widowmaker"
	],

	"stingray_competition": [
		"Zenith Stingray"
	]
}
var cup_rewards: Dictionary = {
	# Each prize car is one you can enter in a championship coming up,
	# and single-car cups get their car from the cup right before them.
	"colossus": "Straeda Volant",             # -> Street Tuners
	"street_tuners": "Brutus Widowmaker",          # -> Muscle Hustle
	"muscle_hustle": "Zenith Horizon",        # -> V6 Engines
	"v6_engines": "Zenith Diplomat",          # -> Zenith Competition
	"zenith_competition": "Kuro Vault",       # -> Businessman Racers
	"businessman_racers": "Kuro Serenity",    # -> Japanese Cup
	"japanese_cup": "Berkshire Siamese",      # -> Diesel Masters
	"diesel_masters": "Strandberg Predator",  # -> Boost Club
	"boost_club": "Schroder Rally",                      # -> Rally Legends
	"rally_legends": "Schroder Prince",       # -> All Wheel Grip
	"all_wheel_grip": "Kronstadt Atrocity",   # -> Urban Performance Cars
	"urban_performance_cars": "Eisenach Bengal",  # -> Eisenach Cup
	"eisenach_cup": "Kestrel Seabird",        # -> Low Displacement / Colin Tribute
	"low_displacement_challenge": "Brutus Mammoth",  # -> Sleeper Showdown
	"colin_tribute": "Kestrel Speedster",     # -> Speedster Tournament
	"speedster_tournament": "Schroder Comet",            # -> Featherweights
	"featherweights": "Zenith Stingray",      # -> Stingray Competition
	"stingray_competition": "Brutus Stormbird", # -> Drop Top Challenge
	"drop_top_challenge": "Brutus Dragster",  # -> Sleeper Showdown
	"coupe_clash": "Zenith Centerback",         # -> Sleeper Showdown
	"nineties_heroes": "Schroder Nomad",  # -> Swedish Cup
	"sleeper_showdown": "Schroder Atrix Q32", # -> German Cup
	"japan_vs_germany": "Mir Cars Hutch",     # -> Transatlantic / American Thunder
	"british_invasion": "Berkshire V12-S",    # -> Gentleman Racers / Grand Touring
	"under_400_hp": "Brutus Venom",           # -> Transatlantic
	"german_cup": "Berkshire Tempest",        # -> Gentleman Racers
	"swedish_cup": "Bartoli Cruiser",         # -> England vs Italy
	"england_vs_italy": "Kestrel Battleaxe",  # -> Kestrel Max
	"gentleman_racers": "Linetti Shepherd",   # -> Supercars
	"grand_touring": "Brutus Thunderbolt",    # -> Track Cars
	"transatlantic": "Mir Cars Raptor",       # -> Supercars
	"american_thunder": "Kestrel Guillotine", # -> Kestrel Max
	"v8_fury": "Linetti Firestorm",           # -> V12 Engines
	"kestrel_max": "Linetti Terror",          # -> Supercars
	"sport_racing": "Bartoli Track Cruiser",  # -> V12 Engines
	"track_cars": "Mir Cars Athletic C70"     # final prize
}
var career_order: Array = [
	"colossus",
	"street_tuners",
	"muscle_hustle",
	"v6_engines",
	"zenith_competition",
	"businessman_racers",
	"japanese_cup",
	"diesel_masters",
	"boost_club",
	"rally_legends",
	"all_wheel_grip",
	"urban_performance_cars",
	"eisenach_cup",
	"low_displacement_challenge",
	"colin_tribute",
	"speedster_tournament",
	"featherweights",
	"stingray_competition",
	"drop_top_challenge",
	"coupe_clash",
	"nineties_heroes",
	"sleeper_showdown",
	"japan_vs_germany",
	"british_invasion",
	"under_400_hp",
	"german_cup",
	"swedish_cup",
	"england_vs_italy",
	"gentleman_racers",
	"grand_touring",
	"transatlantic",
	"american_thunder",
	"v8_fury",
	"kestrel_max",
	"sport_racing",
	"v12_engines",
	"supercars",
	"track_cars"
]

var current_stage: int = 0
var unlocked_cups: Array = ["colossus"]  # starter cup

func get_current_cup() -> String:
	return career_order[current_stage]

func is_cup_unlocked(cup_id: String) -> bool:
	return unlocked_cups.has(cup_id)
func complete_cup(cup_id: String) -> void:
	print("COMPLETE_CUP CALLED:", cup_id)

	if not completed_cups.has(cup_id):
		completed_cups.append(cup_id)

	var idx = career_order.find(cup_id)

	if idx != -1 and idx == current_stage:
		current_stage += 1

		if current_stage < career_order.size():
			var next_cup = career_order[current_stage]

			if not unlocked_cups.has(next_cup):
				unlocked_cups.append(next_cup)

			print("Unlocked next cup:", next_cup)
	if cup_rewards.has(cup_id):
		var reward_car: String = cup_rewards[cup_id]

		Cars.unlock_car(reward_car, "championship")
		print("Unlocked reward car:", reward_car)
	if cash_rewards.has(cup_id):
		var reward_cash: int = cash_rewards[cup_id]

		Cars.add_money(reward_cash)
		print("Awarded cash:", reward_cash)
	print("ACTIVE CUP:", ChampionshipState.active_cup)
	save_progress()
var cups: Dictionary = {

	"colossus": {
		"eligible_classes": ["suv"]
	},

	"street_tuners": {
		"eligible_classes": ["compact"]
	},

	"muscle_hustle": {
		"eligible_classes": ["muscle"]
	},

	"v6_engines": {
		"eligible_classes": ["v6_engines"]
	},

	"zenith_competition": {
		"eligible_classes": ["zenith_competition"]
	},

	"businessman_racers": {
		"eligible_classes": ["businessman_racers"]
	},

	"japanese_cup": {
		"eligible_classes": ["japanese_cup"]
	},

	"diesel_masters": {
		"eligible_classes": ["diesel_masters"]
	},

	"all_wheel_grip": {
		"eligible_classes": ["all_wheel_grip"]
	},

	"speedster_tournament": {
		"eligible_classes": ["speedster_tournament"]
	},

	"urban_performance_cars": {
		"eligible_classes": ["urban_performance_cars"]
	},

	"low_displacement_challenge": {
		"eligible_classes": ["low_displacement_challenge"]
	},

	"eisenach_cup": {
		"eligible_classes": ["eisenach_cup"]
	},
	"japan_vs_germany":{
		"eligible_classes":["japan_vs_germany"]
	},

	"berkshire_cup": {
		"eligible_classes": ["berkshire_cup"]
	},

	"drop_top_challenge": {
		"eligible_classes": ["drop_top_challenge"]
	},
	"colin_tribute": {
		"eligible_classes": ["colin_tribute"]
	},
	"england_vs_italy":{
		"eligible_classes":["england_vs_italy"]
	},

	"under_400_hp": {
		"eligible_classes": ["under_400_hp"]
	},

	"german_cup": {
		"eligible_classes": ["german_cup"]
	},

	"swedish_cup": {
		"eligible_classes": ["swedish_cup"]
	},

	"american_thunder": {
		"eligible_classes": ["american_thunder"]
	},

	"british_invasion": {
		"eligible_classes": ["british_invasion"]
	},

	"stingray_competition": {
		"eligible_classes": ["stingray_competition"]
	},

	"v8_fury": {
		"eligible_classes": ["v8_fury"]
	},

	"gentleman_racers": {
		"eligible_classes": ["gentleman_racers"]
	},

	"kestrel_max": {
		"eligible_classes": ["kestrel_max"]
	},

	"sport_racing": {
		"eligible_classes": ["sport_racing"]
	},

	"v12_engines": {
		"eligible_classes": ["v12_engines"]
	},

	"supercars": {
		"eligible_classes": ["supercars"]
	},

	"track_cars": {
		"eligible_classes": ["track_cars"]
	},

	"boost_club": {"eligible_classes": ["boost_club"]},
	"rally_legends": {"eligible_classes": ["rally_legends"]},
	"featherweights": {"eligible_classes": ["featherweights"]},
	"coupe_clash": {"eligible_classes": ["coupe_clash"]},
	"nineties_heroes": {"eligible_classes": ["nineties_heroes"]},
	"sleeper_showdown": {"eligible_classes": ["sleeper_showdown"]},
	"transatlantic": {"eligible_classes": ["transatlantic"]},
	"grand_touring": {"eligible_classes": ["grand_touring"]}
}

# Menu titles for the new championships (used when Localization has no entry yet).
var cup_titles: Dictionary = {
	"boost_club": "Boost Club",
	"rally_legends": "Rally Legends",
	"featherweights": "Featherweights",
	"coupe_clash": "Coupe Clash",
	"nineties_heroes": "90s Heroes",
	"sleeper_showdown": "Sleeper Showdown",
	"transatlantic": "Transatlantic",
	"grand_touring": "Grand Touring"
}

# ============================================================
#  MAIN FILTER FUNCTION (MENU + AI)
# ============================================================
func _ready():
	load_progress()
	get_shuffled_under_400_hp()
		
func get_available_cars(cup_id: String) -> Array[String]:

	var cup: Dictionary = cups[cup_id]

	var result: Array[String] = []

	for class_id in cup["eligible_classes"]:

		if class_lists.has(class_id):

			for car_name in class_lists[class_id]:

				if not result.has(car_name):
					result.append(car_name)

	return result
	
var save_path := "user://career_progress.json"
var career_progress: Dictionary = {}  # cup_id -> { "normal":false, "duel":false, "elimination":false, "radar":false }

func save_progress():
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
	"current_stage": current_stage,
	"unlocked_cups": unlocked_cups,
	"completed_cups": completed_cups,
	"career_progress": career_progress
}))
		file.close()
		print("Career progress saved")

func load_progress():
	if not FileAccess.file_exists(save_path):
		print("No career save found, starting fresh")
		return

	var file = FileAccess.open(save_path, FileAccess.READ)
	if file:
		var text = file.get_as_text()
		var data = JSON.parse_string(text)
		if typeof(data) == TYPE_DICTIONARY:
			current_stage = data.get("current_stage", 0)
			unlocked_cups = data.get("unlocked_cups", ["colossus"])
			career_progress = data.get("career_progress", {})
			completed_cups = data.get("completed_cups", [])
			print("Career progress loaded")
		file.close()
	
func get_shuffled_under_400_hp() -> Array:
	var cars: Array = class_lists["under_400_hp"].duplicate()
	cars.shuffle()
	return cars
func is_cup_completed(cup_id: String) -> bool:
	return completed_cups.has(cup_id)
func debug_reset_career():
	current_stage = 0
	unlocked_cups = ["colossus"]
	completed_cups = []
	career_progress.clear()

	save_progress()

	print("DEBUG: Career reset")
func debug_unlock_next_cup():
	if current_stage >= career_order.size() - 1:
		print("DEBUG: Already at final cup")
		return

	current_stage += 1

	var next_cup = career_order[current_stage]

	if not unlocked_cups.has(next_cup):
		unlocked_cups.append(next_cup)

	save_progress()

	print("DEBUG: Unlocked ", next_cup)
func debug_complete_current_cup():
	if current_stage >= career_order.size():
		return

	var cup_id = career_order[current_stage]

	print("DEBUG: Completing ", cup_id)

	complete_cup(cup_id)
func debug_unlock_all_cups():
	unlocked_cups.clear()

	for cup_id in career_order:
		unlocked_cups.append(cup_id)

	current_stage = career_order.size() - 1

	save_progress()

	print("DEBUG: All cups unlocked")
func get_cup_details_text(cup_id: String) -> String:
	var text := ""

	text += "Reward Car: "
	text += cup_rewards.get(cup_id, "None")
	text += "\n"

	text += "Cash Reward: $"
	text += str(cash_rewards.get(cup_id, 0))
	text += "\n\n"

	text += "Eligible Cars:\n"

	for car in get_available_cars(cup_id):
		text += "• " + car + "\n"

	return text
func debug_complete_career():
	while current_stage < career_order.size():
		debug_complete_current_cup()

	save_progress()

	print("DEBUG: Career completed")
