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
	"everyman_open": 3000,
	"street_tuners": 3000,
	"muscle_hustle": 3500,
	"v6_engines": 4000,
	"goblin_grand_prix": 4000,
	"zenith_competition": 4500,
	"executive_express": 5000,
	"businessman_racers": 5000,
	"japanese_cup": 5500,
	"diesel_masters": 6000,
	"fwd_frenzy": 6000,
	"boost_club": 6500,
	"rally_legends": 7000,
	"all_wheel_grip": 7500,
	"brute_force": 8000,
	"urban_performance_cars": 8500,
	"four_door_derby": 8750,
	"luxury_liners": 9000,
	"eisenach_cup": 9500,
	"low_displacement_challenge": 10500,
	"colin_tribute": 12000,
	"wagon_wars": 12500,
	"speedster_tournament": 13000,
	"featherweights": 14500,
	"strandberg_cup": 15500,
	"stingray_competition": 16500,
	"roadster_rally": 17500,
	"drop_top_challenge": 18500,
	"kuro_cup": 19000,
	"coupe_clash": 20000,
	"nineties_heroes": 23000,
	"sleeper_showdown": 26000,
	"sport_coupe_masters": 27500,
	"japan_vs_germany": 29000,
	"british_invasion": 32000,
	"berkshire_cup": 34000,
	"under_400_hp": 36000,
	"mir_cars_cup": 38000,
	"german_cup": 40000,
	"schroder_cup": 42000,
	"swedish_cup": 44000,
	"kronstadt_cup": 47000,
	"england_vs_italy": 50000,
	"millennium_cup": 52500,
	"gentleman_racers": 55000,
	"grand_touring": 60000,
	"transatlantic": 70000,
	"american_thunder": 75000,
	"brutus_brawl": 80000,
	"v8_fury": 85000,
	"kestrel_max": 95000,
	"sport_racing": 110000,
	"five_hundred_club": 115000,
	"v12_engines": 120000,
	"supercars": 135000,
	"track_cars": 150000,
	"world_grand_prix": 250000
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
		"Strandberg Courier",
		"Schroder Atrix Q32"
	],

	"muscle": [
		"Brutus Widowmaker",
		"Mir Cars Hutch"
	],

	"sedans": [
		"Schroder Prince",
		"Hoshi Orion",
		"Sochaux Mistral",
		"Berkshire Burmese",
		"Strandberg Admiral",
		"Brutus Bodybuilder"
	],

	"urban": [
		"Strandberg Persian",
		"Brutus Captain",
		"Bartoli Serpent",
		"Kuro Zephyr",
		"Schroder Habanero",
		"Strandberg Jetstream"
	],

	"four_door": [
		"Berkshire Greyhound",
		"Brutus Matador II",
		"Mir Cars Goblin",
		"Berkshire Blunt",
		"Zenith Centerback",
		"Berkshire Carbon"
	],
	"body_on_frame": [
		"Brutus Mammoth",
		"Kronstadt Atrocity",
		"Brutus Kudu",
		"Mir Cars Pillager",
		"Kuro Workhorse",
		"Brutus Haymaker"
	],

	"sport": [
		"Zenith Horizon",
		"Kuro Serenity",
		"Schroder Touring",
		"Schroder Comet",
		"Kronstadt Bogeyman",
		"Eisenach Lynx",
		"Haechi Exodus"
	],

	"sport_racing": [
		"Berkshire V12-S",
		"Bartoli Cruiser",
		"Eisenach Formula",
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
		"Kaze Typhoon",
		"Schroder Rally",
		"Zenith Stingray",
		"Brutus Matador",
		"Kronstadt Kompressor"
	],

	"sports_roadster": [
		"Brutus Sunstrike",
		"Kestrel Speedster",
		"Brutus Roadstar",
		"Kronstadt Regent",
		"Brutus Fighter",
		"Berkshire Falcon"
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
		"Kuro Vault",
		"Kronstadt Baron"
	],
	"sports_wagon": [
		"Strandberg Predator",
		"Strandberg Slipstream",
		"Berkshire Siamese",
		"Schroder Blitz",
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
		"Strandberg Courier",
		"Schroder Atrix Q32"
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
		"Schroder Blitz",
		"Haechi Exodus",
		"Kuro Zephyr",
		"Berkshire Siamese",
		"Zenith Centerback",
		"Bartoli Serpent",
		"Schroder Habanero",
		"Berkshire Carbon",
		"Kuro Workhorse",
		"Brutus Bodybuilder"
	],

	"zenith_competition": [
		"Zenith Horizon",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Zenith Stingray"
	],

	"businessman_racers": [
		"Brutus Miami",
		"Kuro Vault",
		"Zenith Diplomat",
		"Zenith Centerback",
		"Mir Cars Goblin",
		"Zenith Stingray",
		"Berkshire Siamese",
		"Schroder Prince",
		"Schroder Habanero",
		"Brutus Ambassador",
		"Kronstadt Baron",
		"Berkshire Greyhound",
		"Berkshire Blunt",
		"Sochaux Mistral",
		"Kronstadt Viscount",
		"Strandberg Admiral",
		"Kuro Zephyr",
		"Berkshire Burmese",
		"Berkshire Carbon",
		"Brutus Bodybuilder"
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
		"Kuro Kitsune",
		"Kuro Zephyr",
		"Kuro Workhorse"
	],

	"diesel_masters": [
		"Strandberg Courier",
		"Colossus Titan Max",
		"Schroder Nomad",
		"Sochaux Mistral",
		"Mir Cars Nightwolf",
		"Eisenach Lynx",
		"Kronstadt Baron",
		"Schroder Habanero",
		"Berkshire Carbon"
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
		"Kronstadt Atrocity",
		"Schroder Blitz",
		"Strandberg Persian",
		"Schroder Habanero",
		"Berkshire Siamese",
		"Brutus Captain",
		"Kuro Workhorse"
	],

	"urban_performance_cars": [
		"Strandberg Persian",
		"Brutus Captain",
		"Bartoli Serpent",
		"Kuro Zephyr",
		"Schroder Habanero",
		"Strandberg Jetstream"
	],

	"eisenach_cup": [
		"Eisenach Bengal",
		"Eisenach Lynx",
		"Eisenach Margay",
		"Eisenach Formula"
	],

	"v8_fury": [
		"Mir Cars Hutch",
		"Kuro Vault",
		"Mir Cars Goblin",
		"Zenith Diplomat",
		"Bartoli Cruiser",
		"Kuro Serenity",
		"Brutus Mammoth",
		"Brutus Miami",
		"Kronstadt Atrocity",
		"Kestrel Speedster",
		"Brutus Roadstar",
		"Brutus Ambassador",
		"Berkshire Greyhound",
		"Colossus Behemoth",
		"Brutus Venom",
		"Brutus Widowmaker",
		"Berkshire Falcon",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Brutus Kudu",
		"Mir Cars Pillager",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Brutus Fighter",
		"Strandberg Persian",
		"Berkshire Blunt",
		"Berkshire Burmese",
		"Brutus Captain"
	],

	"berkshire_cup": [
		"Berkshire Siamese",
		"Berkshire Blunt",
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Berkshire Greyhound",
		"Berkshire Falcon",
		"Berkshire Burmese",
		"Berkshire Carbon"
	],

	"drop_top_challenge": [
		"Straeda Volant",
		"Schroder Atrix Q32",
		"Kestrel Speedster",
		"Brutus Roadstar",
		"Brutus Sunstrike",
		"Kaze Sprite",
		"Berkshire Falcon",
		"Kronstadt Regent",
		"Brutus Fighter"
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
		"Brutus Roadstar",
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
		"Schroder Habanero",
		"Kronstadt Atrocity",
		"Bartoli Cruiser",
		"Brutus Widowmaker",
		"Berkshire Falcon",
		"Sochaux Mistral",
		"Kuro Kitsune",
		"Strandberg Slipstream",
		"Schroder Blitz",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Eisenach Margay",
		"Strandberg Admiral",
		"Brutus Kudu",
		"Mir Cars Pillager",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Brutus Fighter",
		"Haechi Exodus",
		"Kuro Zephyr",
		"Strandberg Persian",
		"Bartoli Serpent",
		"Berkshire Burmese",
		"Kronstadt Kompressor",
		"Brutus Captain",
		"Berkshire Carbon",
		"Kuro Workhorse",
		"Brutus Bodybuilder"
	],

	"low_displacement_challenge": [
		"Straeda Volant",
		"Kestrel Seabird",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Hoshi Orion",
		"Brutus Sunstrike",
		"Kuro Kitsune"
	],

	"swedish_cup": [
		"Strandberg Predator",
		"Strandberg Courier",
		"Strandberg Jetstream",
		"Strandberg Slipstream",
		"Strandberg Admiral",
		"Strandberg Persian"
	],

	"gentleman_racers": [
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Berkshire V12-S",
		"Kuro Serenity",
		"Bartoli Cruiser",
		"Berkshire Tempest",
		"Schroder Comet",
		"Kronstadt Baron",
		"Eisenach Lynx",
		"Berkshire Falcon",
		"Kronstadt Regent",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Brutus Fighter",
		"Berkshire Burmese",
		"Eisenach Formula"
	],

	"american_thunder": [
		"Mir Cars Hutch",
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Goblin",
		"Brutus Miami",
		"Brutus Mammoth",
		"Brutus Venom",
		"Brutus Thunderbolt",
		"Brutus Matador",
		"Brutus Roadstar",
		"Brutus Matador II",
		"Brutus Sunstrike",
		"Brutus Ambassador",
		"Mir Cars Raptor",
		"Brutus Widowmaker",
		"Brutus Kudu",
		"Mir Cars Pillager",
		"Brutus Haymaker",
		"Brutus Fighter",
		"Brutus Captain",
		"Brutus Bodybuilder"
	],

	"british_invasion": [
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Berkshire Siamese",
		"Berkshire Blunt",
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Kestrel Battleaxe",
		"Kestrel Guillotine",
		"Straeda Volant",
		"Berkshire Greyhound",
		"Berkshire Falcon",
		"Berkshire Burmese",
		"Berkshire Carbon"
	],

	"grand_touring": [
		"Bartoli Cruiser",
		"Berkshire V12-S",
		"Berkshire Tempest",
		"Brutus Roadstar",
		"Kuro Serenity",
		"Eisenach Lynx",
		"Berkshire Falcon",
		"Kronstadt Regent",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Brutus Fighter",
		"Eisenach Formula"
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
		"Schroder Blitz",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Eisenach Margay",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Schroder Habanero",
		"Kronstadt Kompressor",
		"Eisenach Formula"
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
		"Bartoli Serpent",
		"Berkshire Burmese",
		"Berkshire Carbon"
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
		"Hoshi Orion",
		"Kaze Typhoon",
		"Eisenach Lynx",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Schroder Nomad",
		"Kuro Kitsune",
		"Schroder Blitz",
		"Kronstadt Viscount",
		"Kronstadt Regent",
		"Eisenach Margay",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Kuro Zephyr",
		"Schroder Habanero",
		"Kronstadt Kompressor",
		"Eisenach Formula",
		"Kuro Workhorse"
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
		"Strandberg Slipstream",
		"Schroder Blitz",
		"Strandberg Admiral",
		"Schroder Habanero",
		"Kronstadt Kompressor",
		"Berkshire Carbon",
		"Kuro Workhorse",
		"Brutus Bodybuilder"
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
		"Eisenach Margay"
	],

	"coupe_clash": [
		"Zenith Horizon",
		"Kuro Serenity",
		"Schroder Comet",
		"Schroder Rally",
		"Kestrel Seabird",
		"Kuro Kitsune",
		"Eisenach Margay",
		"Eisenach Lynx",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Haechi Exodus",
		"Bartoli Serpent"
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
		"Brutus Kudu",
		"Schroder Touring",
		"Kronstadt Kompressor"
	],

	"sleeper_showdown": [
		"Kronstadt Atrocity",
		"Strandberg Predator",
		"Schroder Prince",
		"Brutus Mammoth",
		"Zenith Centerback",
		"Brutus Matador",
		"Brutus Matador II",
		"Kaze Typhoon",
		"Schroder Habanero",
		"Hoshi Orion",
		"Strandberg Jetstream",
		"Berkshire Greyhound",
		"Brutus Miami",
		"Strandberg Slipstream",
		"Schroder Blitz",
		"Kronstadt Viscount",
		"Brutus Kudu",
		"Mir Cars Pillager",
		"Berkshire Carbon",
		"Brutus Bodybuilder"
	],

	"transatlantic": [
		"Mir Cars Hutch",
		"Schroder Habanero",
		"Brutus Venom",
		"Berkshire V12-S",
		"Bartoli Cruiser",
		"Schroder Comet",
		"Brutus Widowmaker",
		"Schroder Touring",
		"Kronstadt Bogeyman",
		"Brutus Fighter",
		"Berkshire Blunt",
		"Eisenach Formula"
	],

	"stingray_competition": [
		"Zenith Stingray"
	],

	"fwd_frenzy": [
		"Straeda Volant",
		"Brutus Miami",
		"Zenith Stingray",
		"Strandberg Jetstream",
		"Sochaux Mistral",
		"Strandberg Predator",
		"Brutus Matador",
		"Strandberg Slipstream",
		"Strandberg Courier",
		"Tsubasa Raiden",
		"Brutus Ambassador",
		"Bartoli Serpent",
		"Strandberg Admiral",
		"Brutus Bodybuilder"
	],

	"millennium_cup": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Schroder Atrix Q32",
		"Mir Cars Goblin",
		"Brutus Miami",
		"Zenith Stingray",
		"Schroder Prince",
		"Strandberg Jetstream",
		"Zenith Centerback",
		"Kronstadt Atrocity",
		"Berkshire Greyhound",
		"Zenith Horizon",
		"Kronstadt Viscount",
		"Berkshire Blunt",
		"Brutus Roadstar",
		"Kestrel Speedster",
		"Hoshi Orion",
		"Berkshire Falcon",
		"Kaze Sprite",
		"Tsubasa Raiden",
		"Kronstadt Baron",
		"Mir Cars Pillager",
		"Brutus Haymaker",
		"Kronstadt Bogeyman",
		"Brutus Fighter",
		"Kuro Zephyr",
		"Strandberg Persian",
		"Schroder Habanero",
		"Berkshire Siamese",
		"Bartoli Serpent",
		"Berkshire Burmese",
		"Brutus Captain",
		"Strandberg Admiral",
		"Kuro Workhorse",
		"Brutus Bodybuilder"
	],

	"five_hundred_club": [
		"Berkshire Tempest",
		"Berkshire V12-S",
		"Linetti Shepherd",
		"Linetti Firestorm",
		"Mir Cars Raptor",
		"Linetti Terror",
		"Bartoli Track Cruiser",
		"Brutus Thunderbolt",
		"Mir Cars Athletic C70",
		"Eisenach Formula"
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
	"japanese_cup": "Sochaux Mistral",      # -> Diesel Masters
	"diesel_masters": "Strandberg Predator",  # -> Boost Club
	"boost_club": "Schroder Rally",                      # -> Rally Legends
	"rally_legends": "Schroder Prince",       # -> Four-Wheel Grip
	"all_wheel_grip": "Kronstadt Atrocity",   # -> Brute Force
	"urban_performance_cars": "Eisenach Bengal",  # -> Eisenach Cup
	"eisenach_cup": "Kestrel Seabird",        # -> Low Displacement / Colin Tribute
	"low_displacement_challenge": "Brutus Mammoth",  # -> Sleeper Showdown
	"colin_tribute": "Kestrel Speedster",     # -> Speedster Tournament
	"speedster_tournament": "Schroder Comet",            # -> Featherweights
	"featherweights": "Zenith Stingray",      # -> Stingray Competition
	"stingray_competition": "Brutus Roadstar", # -> Drop Top Challenge
	"drop_top_challenge": "Schroder Habanero",  # -> Sleeper Showdown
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
	"track_cars": "Mir Cars Athletic C70",

	# Championships added with the career classes.
	"everyman_open": "Kaze Sprite",
	"brute_force": "Brutus Kudu",
	"wagon_wars": "Strandberg Slipstream",
	"goblin_grand_prix": "Kuro Kitsune",
	"luxury_liners": "Kronstadt Baron",
	"roadster_rally": "Kronstadt Regent",
	"executive_express": "Berkshire Siamese",
	"four_door_derby": "Berkshire Carbon",
	"sport_coupe_masters": "Kronstadt Bogeyman",
	"berkshire_cup": "Berkshire Falcon",
	"schroder_cup": "Schroder Blitz",
	"brutus_brawl": "Brutus Matador II",
	"mir_cars_cup": "Mir Cars Goblin",
	"kuro_cup": "Tsubasa Raiden",
	"strandberg_cup": "Strandberg Admiral",
	"kronstadt_cup": "Kronstadt Viscount",
	"fwd_frenzy": "Brutus Bodybuilder",
	"millennium_cup": "Kuro Zephyr",
	"five_hundred_club": "Brutus Haymaker"
}
# ============================================================
#  CAREER CLASSES
#  Every championship in an open class can be entered in any order. Winning
#  TIER_WINS championships in one class opens the next.
# ============================================================
const TIER_WINS := 8
const TIERS := {
	"beginner": [
		"colossus",
		"everyman_open",
		"street_tuners",
		"muscle_hustle",
		"v6_engines",
		"goblin_grand_prix",
		"zenith_competition",
		"executive_express",
		"businessman_racers",
		"japanese_cup",
		"diesel_masters",
		"fwd_frenzy",
		"boost_club",
		"rally_legends"
	],
	"amateur": [
		"all_wheel_grip",
		"brute_force",
		"urban_performance_cars",
		"four_door_derby",
		"luxury_liners",
		"eisenach_cup",
		"low_displacement_challenge",
		"colin_tribute",
		"wagon_wars",
		"speedster_tournament",
		"featherweights",
		"strandberg_cup",
		"stingray_competition",
		"roadster_rally",
		"drop_top_challenge",
		"kuro_cup",
		"coupe_clash"
	],
	"professional": [
		"nineties_heroes",
		"sleeper_showdown",
		"sport_coupe_masters",
		"japan_vs_germany",
		"british_invasion",
		"berkshire_cup",
		"under_400_hp",
		"mir_cars_cup",
		"german_cup",
		"schroder_cup",
		"swedish_cup",
		"kronstadt_cup",
		"england_vs_italy",
		"millennium_cup"
	],
	"world": [
		"gentleman_racers",
		"grand_touring",
		"transatlantic",
		"american_thunder",
		"brutus_brawl",
		"v8_fury",
		"kestrel_max",
		"sport_racing",
		"five_hundred_club",
		"v12_engines",
		"supercars",
		"track_cars",
		"world_grand_prix"
	]
}

# ============================================================
#  RACES: each championship's races, with a fixed mode and track.
#  Win them all to take the championship.
#  Radar Races only use New York (every class) and Split (slower classes):
#  the other tracks' speed traps sit in corners, where the targets can't be hit.
# ============================================================
const EVENTS := {
	"colossus": [["Normal Race", "BogotaAirport"], ["Duel", "Split"], ["Elimination", "Miami"]],
	"everyman_open": [["Normal Race", "Chernobyl"], ["Radar Race", "Split"], ["Cop Chase", "Paris"]],
	"street_tuners": [["Normal Race", "LasVegas"], ["Duel", "AbuDhabi"], ["Elimination", "USASpeedway"]],
	"muscle_hustle": [["Normal Race", "BogotaAirport"], ["Radar Race", "NewYork"], ["Cop Chase", "Split"]],
	"v6_engines": [["Normal Race", "Miami"], ["Duel", "Chernobyl"], ["Elimination", "Paris"]],
	"goblin_grand_prix": [["Normal Race", "LasVegas"], ["Radar Race", "Split"], ["Cop Chase", "AbuDhabi"]],
	"zenith_competition": [["Normal Race", "USASpeedway"], ["Duel", "NewYork"], ["Elimination", "BogotaAirport"]],
	"executive_express": [["Normal Race", "Split"], ["Radar Race", "NewYork"], ["Cop Chase", "Miami"]],
	"businessman_racers": [["Normal Race", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"]],
	"japanese_cup": [["Normal Race", "AbuDhabi"], ["Radar Race", "NewYork"], ["Cop Chase", "USASpeedway"]],
	"diesel_masters": [["Normal Race", "NewYork"], ["Duel", "BogotaAirport"], ["Elimination", "Split"]],
	"fwd_frenzy": [["Normal Race", "Miami"], ["Radar Race", "NewYork"], ["Cop Chase", "Chernobyl"]],
	"boost_club": [["Normal Race", "Paris"], ["Duel", "LasVegas"], ["Elimination", "AbuDhabi"]],
	"rally_legends": [["Normal Race", "USASpeedway"], ["Radar Race", "NewYork"], ["Cop Chase", "BogotaAirport"]],
	"all_wheel_grip": [["Normal Race", "Split"], ["Duel", "Miami"], ["Elimination", "Chernobyl"], ["Radar Race", "NewYork"]],
	"brute_force": [["Normal Race", "Miami"], ["Radar Race", "NewYork"], ["Cop Chase", "Paris"], ["Elimination", "BogotaAirport"]],
	"urban_performance_cars": [["Normal Race", "Paris"], ["Cop Chase", "LasVegas"], ["Duel", "AbuDhabi"], ["Elimination", "USASpeedway"]],
	"four_door_derby": [["Normal Race", "London"], ["Duel", "Chernobyl"], ["Cop Chase", "Miami"], ["Radar Race", "NewYork"]],
	"luxury_liners": [["Normal Race", "BogotaAirport"], ["Radar Race", "NewYork"], ["Cop Chase", "Split"], ["Duel", "Miami"]],
	"eisenach_cup": [["Normal Race", "Chernobyl"], ["Elimination", "Paris"], ["Radar Race", "NewYork"], ["Cop Chase", "LasVegas"]],
	"low_displacement_challenge": [["Normal Race", "AbuDhabi"], ["Duel", "USASpeedway"], ["Elimination", "BogotaAirport"], ["Radar Race", "NewYork"]],
	"colin_tribute": [["Normal Race", "Split"], ["Cop Chase", "Miami"], ["Duel", "Chernobyl"], ["Elimination", "Paris"]],
	"wagon_wars": [["Normal Race", "LasVegas"], ["Radar Race", "NewYork"], ["Cop Chase", "AbuDhabi"], ["Duel", "USASpeedway"]],
	"speedster_tournament": [["Normal Race", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"], ["Cop Chase", "Miami"]],
	"featherweights": [["Normal Race", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"strandberg_cup": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "NewYork"], ["Elimination", "BogotaAirport"]],
	"stingray_competition": [["Normal Race", "Miami"], ["Radar Race", "Split"], ["Cop Chase", "Chernobyl"], ["Duel", "Paris"]],
	"roadster_rally": [["Normal Race", "LasVegas"], ["Elimination", "AbuDhabi"], ["Radar Race", "NewYork"], ["Cop Chase", "USASpeedway"]],
	"drop_top_challenge": [["Normal Race", "BogotaAirport"], ["Duel", "Split"], ["Elimination", "Miami"], ["Radar Race", "NewYork"]],
	"kuro_cup": [["Normal Race", "Chernobyl"], ["Cop Chase", "Paris"], ["Duel", "LasVegas"], ["Elimination", "AbuDhabi"]],
	"coupe_clash": [["Normal Race", "USASpeedway"], ["Radar Race", "NewYork"], ["Cop Chase", "BogotaAirport"], ["Duel", "Split"]],
	"nineties_heroes": [["Normal Race", "Miami"], ["Elimination", "Chernobyl"], ["Radar Race", "NewYork"], ["Cop Chase", "Paris"]],
	"sleeper_showdown": [["Normal Race", "LasVegas"], ["Duel", "AbuDhabi"], ["Elimination", "USASpeedway"], ["Radar Race", "NewYork"]],
	"sport_coupe_masters": [["Normal Race", "NewYork"], ["Cop Chase", "BogotaAirport"], ["Duel", "Split"], ["Elimination", "Miami"]],
	"japan_vs_germany": [["Normal Race", "Chernobyl"], ["Radar Race", "NewYork"], ["Cop Chase", "Paris"], ["Duel", "LasVegas"]],
	"british_invasion": [["Normal Race", "London"], ["Elimination", "USASpeedway"], ["Radar Race", "NewYork"], ["Cop Chase", "BogotaAirport"]],
	"berkshire_cup": [["Normal Race", "London"], ["Duel", "Miami"], ["Elimination", "Chernobyl"], ["Radar Race", "NewYork"]],
	"under_400_hp": [["Normal Race", "Paris"], ["Cop Chase", "LasVegas"], ["Duel", "AbuDhabi"], ["Elimination", "USASpeedway"]],
	"mir_cars_cup": [["Normal Race", "BogotaAirport"], ["Radar Race", "NewYork"], ["Cop Chase", "Split"], ["Duel", "Miami"]],
	"german_cup": [["Normal Race", "Chernobyl"], ["Elimination", "Paris"], ["Radar Race", "NewYork"], ["Cop Chase", "LasVegas"]],
	"schroder_cup": [["Normal Race", "AbuDhabi"], ["Duel", "USASpeedway"], ["Elimination", "BogotaAirport"], ["Radar Race", "NewYork"]],
	"swedish_cup": [["Normal Race", "Split"], ["Cop Chase", "Miami"], ["Duel", "Chernobyl"], ["Elimination", "Paris"]],
	"kronstadt_cup": [["Normal Race", "LasVegas"], ["Radar Race", "NewYork"], ["Cop Chase", "AbuDhabi"], ["Duel", "USASpeedway"]],
	"england_vs_italy": [["Normal Race", "London"], ["Elimination", "Split"], ["Radar Race", "NewYork"], ["Cop Chase", "Miami"]],
	"millennium_cup": [["Normal Race", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"gentleman_racers": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"]],
	"grand_touring": [["Normal Race", "Miami"], ["Cop Chase", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"transatlantic": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"]],
	"american_thunder": [["Normal Race", "Miami"], ["Cop Chase", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"brutus_brawl": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"]],
	"v8_fury": [["Normal Race", "Miami"], ["Cop Chase", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"kestrel_max": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"]],
	"sport_racing": [["Normal Race", "Miami"], ["Cop Chase", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"five_hundred_club": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"]],
	"v12_engines": [["Normal Race", "Miami"], ["Cop Chase", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"supercars": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"]],
	"track_cars": [["Normal Race", "Miami"], ["Cop Chase", "Chernobyl"], ["Duel", "Paris"], ["Elimination", "LasVegas"], ["Radar Race", "NewYork"]],
	"world_grand_prix": [["Normal Race", "AbuDhabi"], ["Cop Chase", "USASpeedway"], ["Duel", "BogotaAirport"], ["Elimination", "Split"], ["Radar Race", "NewYork"]]
}

var career_order: Array = _career_order()

static func _career_order() -> Array:
	var order: Array = []
	for tier in TIERS:
		order.append_array(TIERS[tier])
	return order

# Cups opened under the old one-after-another career; keeps their class open.
var unlocked_cups: Array = ["colossus"]

func get_tier(cup_id: String) -> String:
	for tier in TIERS:
		if cup_id in TIERS[tier]:
			return tier
	return ""

func tier_wins(tier: String) -> int:
	return TIERS[tier].filter(is_cup_completed).size()

# Championships still to win in the class before this one.
func wins_to_open(tier: String) -> int:
	var tiers: Array = TIERS.keys()
	var idx := tiers.find(tier)
	if idx <= 0:
		return 0
	for t in tiers.slice(idx):
		for cup_id in TIERS[t]:
			if unlocked_cups.has(cup_id) or is_cup_completed(cup_id):
				return 0
	return maxi(TIER_WINS - tier_wins(tiers[idx - 1]), 0)

func is_tier_open(tier: String) -> bool:
	return TIERS.has(tier) and wins_to_open(tier) == 0

func is_cup_unlocked(cup_id: String) -> bool:
	return is_tier_open(get_tier(cup_id))

func get_events(cup_id: String) -> Array:
	return EVENTS.get(cup_id, [])

func is_event_done(cup_id: String, index: int) -> bool:
	if is_cup_completed(cup_id):
		return true
	return index in event_wins.get(cup_id, [])

func events_done(cup_id: String) -> int:
	return range(get_events(cup_id).size()).filter(func(i): return is_event_done(cup_id, i)).size()

# Records a win. Returns true if it decided the championship.
func complete_event(cup_id: String, index: int) -> bool:
	if index < 0 or index >= get_events(cup_id).size() or is_cup_completed(cup_id):
		return false
	var wins: Array = event_wins.get(cup_id, [])
	if not wins.has(index):
		wins.append(index)
	event_wins[cup_id] = wins
	if events_done(cup_id) >= get_events(cup_id).size():
		complete_cup(cup_id)
		return true
	save_progress()
	return false

# Pays the prizes, once per championship.
func complete_cup(cup_id: String) -> void:
	if completed_cups.has(cup_id):
		return
	completed_cups.append(cup_id)
	if cup_rewards.has(cup_id):
		Cars.unlock_car(cup_rewards[cup_id], "championship")
	Cars.add_money(cash_rewards.get(cup_id, 0))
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
	"grand_touring": {"eligible_classes": ["grand_touring"]},

	"everyman_open": {"eligible_classes": ["everyman"]},
	"goblin_grand_prix": {"eligible_classes": ["lightweight_scouts"]},
	"executive_express": {"eligible_classes": ["sedans"]},
	"luxury_liners": {"eligible_classes": ["luxury_boat"]},
	"brute_force": {"eligible_classes": ["body_on_frame"]},
	"four_door_derby": {"eligible_classes": ["four_door"]},
	"wagon_wars": {"eligible_classes": ["sports_wagon"]},
	"roadster_rally": {"eligible_classes": ["sports_roadster"]},
	"sport_coupe_masters": {"eligible_classes": ["sport"]},
	"world_grand_prix": {"eligible_classes": ["sport_racing", "supercars", "track_cars"]},
	"fwd_frenzy": {"eligible_classes": ["fwd_frenzy"]},
	"millennium_cup": {"eligible_classes": ["millennium_cup"]},
	"five_hundred_club": {"eligible_classes": ["five_hundred_club"]},
	"schroder_cup": {"brand": "Schroder"},
	"brutus_brawl": {"brand": "Brutus"},
	"mir_cars_cup": {"brand": "Mir Cars"},
	"kuro_cup": {"brand": "Kuro"},
	"strandberg_cup": {"brand": "Strandberg"},
	"kronstadt_cup": {"brand": "Kronstadt"}
}

# ============================================================
#  MAIN FILTER FUNCTION (MENU + AI)
# ============================================================
func _ready():
	load_progress()
	get_shuffled_under_400_hp()
		
func get_available_cars(cup_id: String) -> Array[String]:
	var cup: Dictionary = cups.get(cup_id, {})
	var result: Array[String] = []
	# One-make cups take every road car of the brand.
	if cup.has("brand"):
		for class_id in Cars.class_lists:
			if class_id in ["supercars", "track_cars", "special"]:
				continue
			for car_name: String in Cars.class_lists[class_id]:
				if car_name.begins_with(cup["brand"] + " ") and not result.has(car_name):
					result.append(car_name)
		return result
	for class_id in cup.get("eligible_classes", []):
		for car_name in class_lists.get(class_id, []):
			if not result.has(car_name):
				result.append(car_name)
	return result

func get_owned_cars(cup_id: String) -> Array[String]:
	return get_available_cars(cup_id).filter(func(c): return Cars.unlocked_cars.has(c) and Cars.unlocked_cars[c]["unlocked"])

var save_path := "user://career_progress.json"
var event_wins: Dictionary = {}        # cup_id -> indexes of the races won so far
var career_progress: Dictionary = {}   # old saves only: cup_id -> { "normal": bool, ... }

func save_progress():
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
			"unlocked_cups": unlocked_cups,
			"completed_cups": completed_cups,
			"event_wins": event_wins,
			"career_progress": career_progress
		}))
		file.close()

func load_progress():
	if not FileAccess.file_exists(save_path):
		return
	var file = FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(data) != TYPE_DICTIONARY:
		return
	unlocked_cups = data.get("unlocked_cups", ["colossus"])
	completed_cups = data.get("completed_cups", [])
	career_progress = data.get("career_progress", {})
	event_wins = {}
	if data.has("event_wins"):
		for cup_id in data["event_wins"]:
			event_wins[cup_id] = data["event_wins"][cup_id].map(func(i): return int(i))   # JSON numbers are floats
	else:
		_import_old_progress()

# Saves from before the races were fixed: a mode already won counts for that race.
func _import_old_progress() -> void:
	var old_key := {"Normal Race": "normal", "Duel": "duel", "Elimination": "elimination",
		"Radar Race": "radar", "Cop Chase": "cop_chase"}
	for cup_id in career_progress:
		if is_cup_completed(cup_id):
			continue
		var events := get_events(cup_id)
		var wins: Array = []
		for i in events.size():
			if career_progress[cup_id].get(old_key[events[i][0]], false):
				wins.append(i)
		if wins.size() >= events.size():
			wins.pop_back()   # leave one race to win, so the prizes are still paid
		if not wins.is_empty():
			event_wins[cup_id] = wins

func get_shuffled_under_400_hp() -> Array:
	var cars: Array = class_lists["under_400_hp"].duplicate()
	cars.shuffle()
	return cars
func is_cup_completed(cup_id: String) -> bool:
	return completed_cups.has(cup_id)
func reset_career():
	unlocked_cups = ["colossus"]
	completed_cups = []
	event_wins = {}
	career_progress = {}
	save_progress()

func debug_unlock_all_cups():
	unlocked_cups = career_order.duplicate()
	save_progress()
