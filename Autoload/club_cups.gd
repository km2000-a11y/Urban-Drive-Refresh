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
	"world_grand_prix": 250000
}
var class_lists: Dictionary = {
	"tier1": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Nightwolf",
		"Schroder 4Terrain",
		"Schroder Smokescreen",
		"Strandberg Artifact",
		"Brutus Eurocar"
	],
	"tier2": [
		"Berkshire Siamese",
		"Strandberg Fastback",
		"Schroder Compaque",
		"Strandberg Brick",
		"Eisenach Margay",
		"Schroder Atrix Q32",
		"Brutus Matador",
		"Kronstadt Kompressor",
		"Zenith Centerback"
	],
	"tier3": [
		"Brutus Viper",
		"Mir Cars Hutch",
		"Brutus Pillager",
		"Brutus Haymaker",
		"Brutus Haymaker Mini",
		"Brutus Monstertruck"
	],
	"tier4": [
		"Brutus Miami",
		"Zenith Diplomat",
		"Brutus BR9",
		"Sochaux Mistral",
		"Kuro Vault",
		"Strandberg Colosso",
		"Brutus Matador II"
	],
	"tier5": [
		"Zenith Horizon",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Kuro Serenity",
		"Bartoli Serpent",
		"Brutus Hustler",
		"Zenith Trumpet",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Brutus Swinger"
	],
	"tier6": [
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster"
	],
	"tier7": [
		"Kronstadt President",
		"Schroder Predator",
		"Eisenach Formula",
		"Kestrel Battleaxe",
		"Kronstadt Trackster"
	],
	"colossus": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Nightwolf",
		"Strandberg Colosso"
	],
	"street_tuners": [
		"Schroder Smokescreen",
		"Brutus Eurocar",
		"Strandberg Artifact",
		"Schroder Compaque",
		"Strandberg Fastback",
		"Schroder Atrix Q32",
		"Kronstadt Kompressor"
	],
	"muscle_hustle": [
		"Brutus Viper",
		"Mir Cars Hutch",
		"Brutus Pillager",
		"Brutus Swinger"
	],
	"everyman_open": [
		"Schroder Smokescreen",
		"Strandberg Artifact",
		"Brutus Eurocar",
		"Schroder 4Terrain",
		"Schroder Compaque",
		"Strandberg Fastback",
		"Kronstadt Kompressor",
		"Strandberg Brick",
		"Zenith Centerback",
		"Brutus Matador",
		"Berkshire Siamese",
		"Eisenach Margay"
	],
	"goblin_grand_prix": [
		"Schroder Smokescreen",
		"Brutus Eurocar",
		"Schroder Compaque",
		"Eisenach Margay",
		"Kronstadt Kompressor",
		"Strandberg Fastback",
		"Kestrel Seabird"
	],
	"executive_express": [
		"Brutus Miami",
		"Zenith Diplomat",
		"Brutus BR9",
		"Kuro Vault",
		"Sochaux Mistral",
		"Brutus Hustler",
		"Hoshi Orion",
		"Strandberg Turbo"
	],
	"luxury_liners": [
		"Brutus Miami",
		"Zenith Diplomat",
		"Brutus BR9",
		"Kuro Vault",
		"Brutus Hustler"
	],
	"brute_force": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Nightwolf",
		"Brutus Haymaker",
		"Brutus Haymaker Mini",
		"Brutus Monstertruck",
		"Strandberg Colosso"
	],
	"four_door_derby": [
		"Berkshire Siamese",
		"Brutus Matador",
		"Kronstadt Kompressor",
		"Zenith Centerback",
		"Sochaux Mistral",
		"Brutus Matador II",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Brutus Hustler",
		"Zenith Trumpet",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Berkshire Blunt II"
	],
	"wagon_wars": [
		"Strandberg Brick",
		"Strandberg Colosso",
		"Mir Cars Nightwolf",
		"Brutus Haymaker Mini"
	],
	"roadster_rally": [
		"Schroder Atrix Q32",
		"Brutus Pillager",
		"Kestrel Speedster",
		"Zenith Horizon",
		"Kestrel Seabird"
	],
	"v6_engines": [
		"Schroder 4Terrain",
		"Brutus Eurocar",
		"Berkshire Siamese",
		"Schroder Atrix Q32",
		"Brutus Matador",
		"Zenith Centerback",
		"Brutus Haymaker Mini",
		"Sochaux Mistral",
		"Brutus Matador II",
		"Zenith Horizon",
		"Bartoli Serpent",
		"Zenith Trumpet"
	],
	"zenith_competition": [
		"Zenith Centerback",
		"Zenith Diplomat",
		"Zenith Horizon",
		"Zenith Trumpet"
	],
	"businessman_racers": [
		"Berkshire Siamese",
		"Brutus Matador",
		"Zenith Centerback",
		"Brutus Miami",
		"Zenith Diplomat",
		"Brutus BR9",
		"Sochaux Mistral",
		"Kuro Vault",
		"Brutus Matador II",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Brutus Hustler",
		"Zenith Trumpet",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Berkshire Blunt II"
	],
	"japanese_cup": [
		"Mir Cars Nightwolf",
		"Zenith Centerback",
		"Zenith Diplomat",
		"Kuro Vault",
		"Zenith Horizon",
		"Hoshi Orion",
		"Kuro Serenity",
		"Zenith Trumpet"
	],
	"diesel_masters": [
		"Colossus Titan Max",
		"Mir Cars Nightwolf",
		"Schroder 4Terrain",
		"Schroder Smokescreen",
		"Sochaux Mistral"
	],
	"all_wheel_grip": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Nightwolf",
		"Schroder 4Terrain",
		"Berkshire Siamese",
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Brutus Haymaker",
		"Brutus Haymaker Mini",
		"Strandberg Colosso",
		"Brutus Matador II",
		"Hoshi Orion"
	],
	"urban_performance_cars": [
		"Strandberg Brick",
		"Brutus Pillager",
		"Brutus Matador II",
		"Zenith Horizon",
		"Zenith Trumpet",
		"Bartoli Serpent",
		"Brutus Swinger"
	],
	"eisenach_cup": [
		"Eisenach Margay",
		"Eisenach Batwing"
	],
	"v8_fury": [
		"Colossus Behemoth",
		"Brutus Viper",
		"Mir Cars Hutch",
		"Brutus Pillager",
		"Brutus Haymaker",
		"Brutus Miami",
		"Zenith Diplomat",
		"Brutus BR9",
		"Kuro Vault",
		"Strandberg Colosso",
		"Kuro Serenity",
		"Brutus Hustler",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Brutus Swinger",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Kestrel Speedster"
	],
	"berkshire_cup": [
		"Berkshire Siamese",
		"Berkshire Blunt",
		"Berkshire L6-S",
		"Berkshire Blunt II"
	],
	"drop_top_challenge": [
		"Schroder Atrix Q32",
		"Brutus Pillager",
		"Kestrel Speedster",
		"Schroder Comet"
	],
	"under_400_hp": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Mir Cars Nightwolf",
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
		"Zenith Centerback",
		"Brutus Viper",
		"Mir Cars Hutch",
		"Brutus Pillager",
		"Brutus Haymaker",
		"Brutus Haymaker Mini",
		"Brutus Miami",
		"Zenith Diplomat",
		"Brutus BR9",
		"Sochaux Mistral",
		"Kuro Vault",
		"Strandberg Colosso",
		"Brutus Matador II",
		"Zenith Horizon",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Kuro Serenity",
		"Bartoli Serpent",
		"Brutus Hustler",
		"Zenith Trumpet",
		"Kronstadt Atrocity",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster"
	],
	"low_displacement_challenge": [
		"Schroder Smokescreen",
		"Strandberg Artifact",
		"Brutus Eurocar",
		"Strandberg Fastback",
		"Schroder Compaque",
		"Strandberg Brick",
		"Eisenach Margay",
		"Kronstadt Kompressor",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Kestrel Seabird"
	],
	"swedish_cup": [
		"Strandberg Artifact",
		"Strandberg Fastback",
		"Strandberg Brick",
		"Strandberg Colosso",
		"Strandberg Turbo"
	],
	"gentleman_racers": [
		"Kuro Serenity",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Bartoli Serpent",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Kestrel Speedster",
		"Kronstadt President"
	],
	"american_thunder": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Brutus Viper",
		"Mir Cars Hutch",
		"Brutus Pillager",
		"Brutus Haymaker",
		"Brutus Monstertruck",
		"Brutus Miami",
		"Brutus BR9",
		"Brutus Hustler",
		"Brutus Swinger"
	],
	"british_invasion": [
		"Berkshire Siamese",
		"Berkshire Blunt",
		"Berkshire L6-S",
		"Berkshire Blunt II",
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Kestrel Battleaxe"
	],
	"grand_touring": [
		"Kuro Serenity",
		"Bartoli Serpent",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Bartoli Cruiser",
		"Kronstadt President"
	],
	"german_cup": [
		"Schroder 4Terrain",
		"Schroder Smokescreen",
		"Schroder Compaque",
		"Eisenach Margay",
		"Schroder Atrix Q32",
		"Kronstadt Kompressor",
		"Kronstadt Atrocity",
		"Eisenach Batwing",
		"Schroder Comet"
	],
	"kestrel_max": [
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Kestrel Battleaxe"
	],
	"v12_engines": [
		"Eisenach Batwing",
		"Kronstadt President",
		"Kronstadt Trackster"
	],
	"england_vs_italy": [
		"Berkshire Siamese",
		"Bartoli Serpent",
		"Berkshire Blunt",
		"Berkshire L6-S",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Kestrel Battleaxe"
	],
	"japan_vs_germany": [
		"Mir Cars Nightwolf",
		"Schroder 4Terrain",
		"Schroder Smokescreen",
		"Schroder Compaque",
		"Eisenach Margay",
		"Schroder Atrix Q32",
		"Kronstadt Kompressor",
		"Zenith Centerback",
		"Zenith Diplomat",
		"Kuro Vault",
		"Zenith Horizon",
		"Hoshi Orion",
		"Kuro Serenity",
		"Zenith Trumpet",
		"Kronstadt Atrocity",
		"Eisenach Batwing",
		"Schroder Comet"
	],
	"colin_tribute": [
		"Kestrel Seabird"
	],
	"speedster_tournament": [
		"Kestrel Speedster"
	],
	"stingray_competition": [
		"Zenith Centerback"
	],
	"boost_club": [
		"Colossus Titan Max",
		"Mir Cars Nightwolf",
		"Schroder 4Terrain",
		"Schroder Smokescreen",
		"Strandberg Artifact",
		"Strandberg Fastback",
		"Schroder Compaque",
		"Strandberg Brick",
		"Kronstadt Kompressor",
		"Brutus Haymaker Mini",
		"Sochaux Mistral",
		"Brutus Matador II",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Berkshire Blunt",
		"Berkshire L6-S",
		"Berkshire Blunt II"
	],
	"rally_legends": [
		"Schroder Compaque",
		"Hoshi Orion",
		"Strandberg Fastback",
		"Strandberg Brick",
		"Strandberg Artifact",
		"Eisenach Margay"
	],
	"featherweights": [
		"Schroder Smokescreen",
		"Strandberg Artifact",
		"Brutus Eurocar",
		"Schroder Compaque",
		"Eisenach Margay",
		"Kronstadt Kompressor",
		"Schroder Comet",
		"Kestrel Seabird",
		"Kestrel Speedster"
	],
	"coupe_clash": [
		"Eisenach Margay",
		"Brutus Viper",
		"Mir Cars Hutch",
		"Zenith Horizon",
		"Kuro Serenity",
		"Bartoli Serpent",
		"Brutus Swinger",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Schroder Comet"
	],
	"nineties_heroes": [
		"Mir Cars Nightwolf",
		"Brutus Eurocar",
		"Schroder Compaque",
		"Strandberg Brick",
		"Brutus Matador",
		"Kronstadt Kompressor",
		"Brutus Haymaker Mini",
		"Zenith Diplomat",
		"Brutus BR9",
		"Kuro Vault",
		"Kuro Serenity",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet"
	],
	"sleeper_showdown": [
		"Strandberg Artifact",
		"Brutus Eurocar",
		"Schroder 4Terrain",
		"Strandberg Fastback",
		"Strandberg Brick",
		"Brutus Matador",
		"Zenith Centerback",
		"Brutus Haymaker",
		"Brutus Haymaker Mini",
		"Brutus Miami",
		"Strandberg Colosso",
		"Brutus Matador II",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Brutus Hustler",
		"Zenith Trumpet",
		"Kronstadt Atrocity"
	],
	"transatlantic": [
		"Brutus Viper",
		"Mir Cars Hutch",
		"Brutus Pillager",
		"Bartoli Serpent",
		"Brutus Hustler",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Brutus Swinger",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster"
	],
	"fwd_frenzy": [
		"Schroder Smokescreen",
		"Brutus Eurocar",
		"Strandberg Fastback",
		"Strandberg Brick",
		"Brutus Matador",
		"Zenith Centerback",
		"Brutus Miami",
		"Brutus BR9",
		"Sochaux Mistral",
		"Strandberg Turbo",
		"Bartoli Serpent"
	],
	"millennium_cup": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Schroder 4Terrain",
		"Schroder Smokescreen",
		"Berkshire Siamese",
		"Strandberg Fastback",
		"Schroder Atrix Q32",
		"Zenith Centerback",
		"Brutus Pillager",
		"Brutus Haymaker",
		"Brutus Monstertruck",
		"Brutus Miami",
		"Sochaux Mistral",
		"Strandberg Colosso",
		"Zenith Horizon",
		"Strandberg Turbo",
		"Hoshi Orion",
		"Bartoli Serpent",
		"Brutus Hustler",
		"Zenith Trumpet",
		"Berkshire Blunt",
		"Kronstadt Atrocity",
		"Brutus Swinger",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster"
	],
	"five_hundred_club": [
		"Brutus Monstertruck",
		"Berkshire Blunt II",
		"Kronstadt President",
		"Eisenach Formula",
		"Kronstadt Trackster"
	],
	"sport_coupe_masters": [
		"Zenith Horizon",
		"Kuro Serenity",
		"Bartoli Serpent",
		"Brutus Swinger",
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster"
	],
	"sport_racing": [
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster"
	],
	"supercars": [
		"Kronstadt President",
		"Schroder Predator",
		"Eisenach Formula",
		"Kestrel Battleaxe",
		"Kronstadt Trackster"
	],
	"world_grand_prix": [
		"Berkshire L6-S",
		"Eisenach Batwing",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Kronstadt President",
		"Schroder Predator",
		"Eisenach Formula",
		"Kestrel Battleaxe",
		"Kronstadt Trackster"
	]
}
var cup_rewards: Dictionary = {
	# Every car but the starter is a prize once, in time for a championship it can enter;
	# single-car cups get their car from a cup before them. The other cups pay cash only.
	"colossus": "Strandberg Artifact",   # -> Everyman Open / Street Tuners
	"everyman_open": "Mir Cars Nightwolf",   # -> Japanese Cup / Diesel Masters
	"street_tuners": "Brutus Viper",   # -> Muscle Hustle / Coupe Clash
	"muscle_hustle": "Brutus Eurocar",   # -> V6 Engines / Goblin Grand Prix
	"v6_engines": "Schroder Smokescreen",   # -> Goblin Grand Prix / Diesel Masters
	"goblin_grand_prix": "Zenith Diplomat",   # -> Zenith Competition / Executive Express
	"zenith_competition": "Colossus Titan Max",   # -> Diesel Masters / Boost Club
	"executive_express": "Schroder 4Terrain",   # -> Diesel Masters / Boost Club
	"businessman_racers": "Kronstadt Kompressor",   # -> Boost Club / Four-Door Derby
	"japanese_cup": "Schroder Compaque",   # -> Boost Club / Rally Legends
	"diesel_masters": "Brutus Matador",   # -> Front-Drive Frenzy / Four-Door Derby
	"fwd_frenzy": "Strandberg Fastback",   # -> Boost Club / Rally Legends
	"rally_legends": "Berkshire Siamese",   # -> Four-Wheel Grip / Four-Door Derby
	"all_wheel_grip": "Strandberg Brick",   # -> Urban Performance Cars / Low Displacement Challenge
	"brute_force": "Zenith Centerback",   # -> Four-Door Derby / Centerback Competition
	"urban_performance_cars": "Schroder Atrix Q32",   # -> Roadster Rally / Drop Top Challenge
	"four_door_derby": "Eisenach Margay",   # -> Eisenach Cup / Low Displacement Challenge
	"luxury_liners": "Brutus Haymaker",   # -> Sleeper Showdown / Under 400 HP
	"eisenach_cup": "Brutus Pillager",   # -> Roadster Rally / Drop Top Challenge
	"low_displacement_challenge": "Kestrel Seabird",   # -> Colin Tribute / Featherweights
	"colin_tribute": "Brutus Haymaker Mini",   # -> Wagon Wars / 90s Heroes
	"wagon_wars": "Kestrel Speedster",   # -> Speedster Tournament / Featherweights
	"speedster_tournament": "Mir Cars Hutch",   # -> Coupe Clash / Under 400 HP
	"featherweights": "Brutus Monstertruck",   # -> Millennium Cup / American Thunder
	"strandberg_cup": "Sochaux Mistral",   # -> Under 400 HP / Millennium Cup
	"stingray_competition": "Brutus BR9",   # -> 90s Heroes / Under 400 HP
	"roadster_rally": "Brutus Miami",   # -> Sleeper Showdown / Under 400 HP
	"drop_top_challenge": "Kuro Vault",   # -> Kuro Cup / 90s Heroes
	"kuro_cup": "Strandberg Colosso",   # -> Sleeper Showdown / Under 400 HP
	"nineties_heroes": "Brutus Matador II",   # -> Sleeper Showdown / Under 400 HP
	"sleeper_showdown": "Strandberg Turbo",   # -> Under 400 HP / Swedish Cup
	"sport_coupe_masters": "Brutus Hustler",   # -> Under 400 HP / Millennium Cup
	"british_invasion": "Bartoli Serpent",   # -> Under 400 HP / England vs Italy
	"berkshire_cup": "Zenith Horizon",   # -> Under 400 HP / Millennium Cup
	"under_400_hp": "Brutus Swinger",   # -> Millennium Cup / Transatlantic
	"mir_cars_cup": "Hoshi Orion",   # -> Millennium Cup
	"german_cup": "Kuro Serenity",   # -> Gentleman Racers / Grand Touring Championship
	"schroder_cup": "Zenith Trumpet",   # -> Millennium Cup
	"swedish_cup": "Berkshire Blunt",   # -> England vs Italy / Millennium Cup
	"kronstadt_cup": "Kronstadt Atrocity",   # -> Millennium Cup / Gentleman Racers
	"england_vs_italy": "Eisenach Batwing",   # -> Gentleman Racers / Grand Touring Championship
	"gentleman_racers": "Berkshire L6-S",   # -> Grand Touring Championship / Transatlantic
	"transatlantic": "Schroder Comet",   # -> Sport Racing / World Grand Prix
	"brutus_brawl": "Bartoli Cruiser",   # -> V8 Fury / Sport Racing
	"v8_fury": "Berkshire Blunt II",   # -> Sport Racing / 430 HP Club
	"kestrel_max": "Eisenach Formula",   # -> 430 HP Club / Supercars
	"sport_racing": "Schroder Predator",   # -> Supercars / World Grand Prix
	"five_hundred_club": "Kronstadt President",   # -> V12 Engines / Supercars
	"v12_engines": "Kestrel Battleaxe",   # -> Supercars / World Grand Prix
	"supercars": "Kronstadt Trackster",   # -> World Grand Prix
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
		"eligible_classes": ["colossus"]
	},

	"street_tuners": {
		"eligible_classes": ["street_tuners"]
	},

	"muscle_hustle": {
		"eligible_classes": ["muscle_hustle"]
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

	"boost_club": {"eligible_classes": ["boost_club"]},
	"rally_legends": {"eligible_classes": ["rally_legends"]},
	"featherweights": {"eligible_classes": ["featherweights"]},
	"coupe_clash": {"eligible_classes": ["coupe_clash"]},
	"nineties_heroes": {"eligible_classes": ["nineties_heroes"]},
	"sleeper_showdown": {"eligible_classes": ["sleeper_showdown"]},
	"transatlantic": {"eligible_classes": ["transatlantic"]},
	"grand_touring": {"eligible_classes": ["grand_touring"]},

	"everyman_open": {"eligible_classes": ["everyman_open"]},
	"goblin_grand_prix": {"eligible_classes": ["goblin_grand_prix"]},
	"executive_express": {"eligible_classes": ["executive_express"]},
	"luxury_liners": {"eligible_classes": ["luxury_liners"]},
	"brute_force": {"eligible_classes": ["brute_force"]},
	"four_door_derby": {"eligible_classes": ["four_door_derby"]},
	"wagon_wars": {"eligible_classes": ["wagon_wars"]},
	"roadster_rally": {"eligible_classes": ["roadster_rally"]},
	"sport_coupe_masters": {"eligible_classes": ["sport_coupe_masters"]},
	"world_grand_prix": {"eligible_classes": ["world_grand_prix"]},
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
	# One-make cups take every car of the brand below the top tier.
	if cup.has("brand"):
		for class_id in ["tier1", "tier2", "tier3", "tier4", "tier5", "tier6"]:
			for car_name: String in class_lists[class_id]:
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
