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
		"Strandberg Haymaker",
		"Mir Cars Nightwolf",
		"Schroder Adventurer"
	],
	"muscle": [
		"Brutus Widowmaker",
		"Mir Cars Hutch",
		"Eisenach Margay",
		"Berkshire Classico"
	],
	"compact": [
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Strandberg Fastback",
		"Kronstadt Kompressor",
		"Schroder Compaque Turbodiesel"
	],
	"sedans": [
		"Brutus Miami",
		"Kuro Vault",
		"Zenith Diplomat",
		"Brutus Hustler",
		"Hoshi Orion",
		"Strandberg Aero"
	],
	"everyman": [
		"Schroder 4Terrain",
		"Zenith Centerback",
		"Brutus Haymaker",
		"Sochaux Mistral"
	],
	"urban": [
		"Zenith Trumpet",
		"Mir Cars Sunstrike",
		"Zenith Horizon",
		"Strandberg Brick",
		"Brutus Pillager",
		"Brutus Coupe"
	],
	"sport": [
		"Eisenach Lynx",
		"Kestrel Seabird",
		"Kuro Serenity",
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Schroder Comet"
	],
	"sport_racing": [
		"Berkshire Blunt II",
		"Berkshire L6-S",
		"Bartoli Cruiser",
		"Kestrel Battleaxe",
		"Brutus Swinger",
		"Kronstadt Suits"
	],
	"supercars": [
		"Brutus R-1Z",
		"Linetti Shepherd",
		"Linetti Firestorm",
		"Mir Cars Raptor"
	],
	"track_cars": [
		"Bartoli Track Cruiser",
		"Mir Cars Athletic C70",
		"Kronstadt LeMans"
	],
	"colossus": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Strandberg Haymaker",
		"Mir Cars Nightwolf",
		"Schroder Adventurer"
	],
	"street_tuners": [
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Strandberg Fastback",
		"Kronstadt Kompressor",
		"Schroder Compaque Turbodiesel"
	],
	"muscle_hustle": [
		"Brutus Widowmaker",
		"Mir Cars Hutch",
		"Eisenach Margay",
		"Berkshire Classico"
	],
	"everyman_open": [
		"Schroder Compaque",
		"Schroder Compaque Turbodiesel",
		"Schroder 4Terrain",
		"Strandberg Fastback",
		"Kronstadt Kompressor",
		"Strandberg Brick",
		"Zenith Centerback",
		"Brutus Haymaker",
		"Sochaux Mistral",
		"Eisenach Margay"
	],
	"goblin_grand_prix": [
		"Schroder Compaque",
		"Schroder Compaque Turbodiesel",
		"Eisenach Margay",
		"Kestrel Seabird",
		"Kronstadt Kompressor",
		"Strandberg Fastback"
	],
	"executive_express": [
		"Brutus Miami",
		"Kuro Vault",
		"Zenith Diplomat",
		"Brutus Hustler",
		"Hoshi Orion",
		"Strandberg Aero"
	],
	"luxury_liners": [
		"Brutus Miami",
		"Kuro Vault",
		"Zenith Diplomat",
		"Brutus Hustler"
	],
	"brute_force": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Strandberg Haymaker",
		"Mir Cars Nightwolf",
		"Schroder Adventurer",
		"Brutus Haymaker"
	],
	"four_door_derby": [
		"Berkshire Blunt",
		"Zenith Trumpet",
		"Zenith Centerback",
		"Brutus Pillager",
		"Hoshi Orion",
		"Strandberg Aero",
		"Schroder 4Terrain",
		"Sochaux Mistral",
		"Berkshire Blunt II",
		"Kronstadt Suits"
	],
	"wagon_wars": [
		"Strandberg Brick",
		"Strandberg Haymaker",
		"Schroder Adventurer",
		"Mir Cars Nightwolf"
	],
	"roadster_rally": [
		"Schroder Atrix Q32",
		"Kestrel Speedster",
		"Zenith Horizon",
		"Kestrel Seabird"
	],
	"v6_engines": [
		"Schroder Atrix Q32",
		"Zenith Horizon",
		"Zenith Centerback",
		"Zenith Trumpet",
		"Brutus Pillager",
		"Schroder 4Terrain",
		"Sochaux Mistral"
	],
	"zenith_competition": [
		"Zenith Trumpet",
		"Zenith Horizon",
		"Zenith Diplomat",
		"Zenith Centerback"
	],
	"businessman_racers": [
		"Brutus Miami",
		"Zenith Centerback",
		"Kuro Vault",
		"Zenith Diplomat",
		"Brutus Hustler",
		"Hoshi Orion",
		"Strandberg Aero",
		"Sochaux Mistral",
		"Berkshire Blunt",
		"Zenith Trumpet",
		"Brutus Pillager",
		"Berkshire Blunt II",
		"Kronstadt Suits"
	],
	"japanese_cup": [
		"Mir Cars Nightwolf",
		"Hoshi Orion",
		"Zenith Trumpet",
		"Zenith Centerback",
		"Kuro Vault",
		"Zenith Diplomat",
		"Zenith Horizon",
		"Kuro Serenity"
	],
	"diesel_masters": [
		"Colossus Titan Max",
		"Schroder Adventurer",
		"Mir Cars Nightwolf",
		"Schroder Compaque Turbodiesel",
		"Schroder 4Terrain",
		"Sochaux Mistral",
		"Eisenach Lynx"
	],
	"all_wheel_grip": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Strandberg Haymaker",
		"Mir Cars Nightwolf",
		"Schroder Adventurer",
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Hoshi Orion",
		"Schroder 4Terrain",
		"Brutus Haymaker",
		"Brutus Pillager"
	],
	"urban_performance_cars": [
		"Zenith Trumpet",
		"Mir Cars Sunstrike",
		"Zenith Horizon",
		"Strandberg Brick",
		"Brutus Pillager",
		"Brutus Coupe"
	],
	"eisenach_cup": [
		"Eisenach Margay",
		"Eisenach Lynx"
	],
	"v8_fury": [
		"Colossus Behemoth",
		"Strandberg Haymaker",
		"Brutus Widowmaker",
		"Mir Cars Hutch",
		"Brutus Miami",
		"Kuro Vault",
		"Zenith Diplomat",
		"Brutus Hustler",
		"Mir Cars Sunstrike",
		"Brutus Coupe",
		"Brutus Haymaker",
		"Kuro Serenity",
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Berkshire Blunt II",
		"Bartoli Cruiser",
		"Brutus Swinger",
		"Kronstadt Suits"
	],
	"berkshire_cup": [
		"Berkshire Classico",
		"Berkshire Blunt",
		"Berkshire Blunt II",
		"Berkshire L6-S"
	],
	"drop_top_challenge": [
		"Schroder Atrix Q32",
		"Kestrel Speedster",
		"Schroder Comet"
	],
	"under_400_hp": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Strandberg Haymaker",
		"Mir Cars Nightwolf",
		"Schroder Adventurer",
		"Brutus Widowmaker",
		"Mir Cars Hutch",
		"Eisenach Margay",
		"Berkshire Classico",
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Strandberg Fastback",
		"Kronstadt Kompressor",
		"Schroder Compaque Turbodiesel",
		"Brutus Miami",
		"Zenith Centerback",
		"Kuro Vault",
		"Zenith Diplomat",
		"Brutus Hustler",
		"Hoshi Orion",
		"Strandberg Aero",
		"Schroder 4Terrain",
		"Brutus Haymaker",
		"Sochaux Mistral",
		"Zenith Trumpet",
		"Zenith Horizon",
		"Strandberg Brick",
		"Brutus Pillager",
		"Brutus Coupe",
		"Eisenach Lynx",
		"Kestrel Seabird",
		"Kuro Serenity",
		"Kestrel Speedster",
		"Schroder Comet",
		"Berkshire L6-S",
		"Bartoli Cruiser",
		"Brutus Swinger"
	],
	"low_displacement_challenge": [
		"Kestrel Seabird",
		"Schroder Compaque",
		"Schroder Compaque Turbodiesel",
		"Kronstadt Kompressor",
		"Strandberg Fastback",
		"Strandberg Brick",
		"Eisenach Margay",
		"Hoshi Orion"
	],
	"swedish_cup": [
		"Strandberg Haymaker",
		"Strandberg Fastback",
		"Strandberg Aero",
		"Strandberg Brick"
	],
	"gentleman_racers": [
		"Berkshire Classico",
		"Eisenach Lynx",
		"Kuro Serenity",
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Kronstadt Suits",
		"Berkshire L6-S",
		"Bartoli Cruiser"
	],
	"american_thunder": [
		"Mir Cars Hutch",
		"Brutus Widowmaker",
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Brutus Miami",
		"Brutus Hustler",
		"Mir Cars Sunstrike",
		"Brutus Pillager",
		"Brutus Coupe",
		"Brutus Haymaker",
		"Brutus Swinger",
		"Brutus R-1Z",
		"Mir Cars Raptor"
	],
	"british_invasion": [
		"Berkshire Classico",
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Berkshire Blunt II",
		"Berkshire L6-S",
		"Kestrel Battleaxe"
	],
	"grand_touring": [
		"Berkshire Classico",
		"Eisenach Lynx",
		"Kuro Serenity",
		"Schroder Comet",
		"Berkshire L6-S",
		"Bartoli Cruiser"
	],
	"german_cup": [
		"Schroder Adventurer",
		"Eisenach Margay",
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Kronstadt Kompressor",
		"Schroder Compaque Turbodiesel",
		"Schroder 4Terrain",
		"Eisenach Lynx",
		"Schroder Comet",
		"Kronstadt Suits"
	],
	"kestrel_max": [
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Kestrel Battleaxe"
	],
	"v12_engines": [
		"Berkshire Classico",
		"Linetti Firestorm",
		"Bartoli Track Cruiser",
		"Mir Cars Athletic C70",
		"Kronstadt LeMans"
	],
	"england_vs_italy": [
		"Berkshire Classico",
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Berkshire Blunt II",
		"Berkshire L6-S",
		"Kestrel Battleaxe",
		"Bartoli Cruiser",
		"Linetti Shepherd",
		"Linetti Firestorm",
		"Bartoli Track Cruiser"
	],
	"japan_vs_germany": [
		"Mir Cars Nightwolf",
		"Hoshi Orion",
		"Zenith Trumpet",
		"Zenith Centerback",
		"Kuro Vault",
		"Zenith Diplomat",
		"Zenith Horizon",
		"Kuro Serenity",
		"Schroder Adventurer",
		"Eisenach Margay",
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Kronstadt Kompressor",
		"Schroder Compaque Turbodiesel",
		"Schroder 4Terrain",
		"Eisenach Lynx",
		"Schroder Comet",
		"Kronstadt Suits"
	],
	"colin_tribute": [
		"Kestrel Seabird"
	],
	"speedster_tournament": [
		"Kestrel Speedster"
	],
	"boost_club": [
		"Colossus Titan Max",
		"Mir Cars Nightwolf",
		"Schroder Adventurer",
		"Schroder Compaque",
		"Strandberg Fastback",
		"Strandberg Aero",
		"Kronstadt Kompressor",
		"Schroder Compaque Turbodiesel",
		"Schroder 4Terrain",
		"Sochaux Mistral",
		"Hoshi Orion",
		"Strandberg Brick",
		"Brutus Pillager",
		"Eisenach Lynx",
		"Berkshire Blunt",
		"Berkshire L6-S"
	],
	"rally_legends": [
		"Schroder Compaque",
		"Hoshi Orion",
		"Strandberg Fastback",
		"Strandberg Brick",
		"Eisenach Margay"
	],
	"featherweights": [
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Eisenach Margay",
		"Schroder Compaque",
		"Schroder Compaque Turbodiesel",
		"Kronstadt Kompressor"
	],
	"coupe_clash": [
		"Berkshire Classico",
		"Zenith Horizon",
		"Mir Cars Sunstrike",
		"Brutus Coupe",
		"Kuro Serenity",
		"Kestrel Seabird",
		"Eisenach Margay",
		"Eisenach Lynx",
		"Schroder Comet"
	],
	"nineties_heroes": [
		"Mir Cars Nightwolf",
		"Kronstadt Kompressor",
		"Schroder Compaque",
		"Kuro Vault",
		"Zenith Diplomat",
		"Kuro Serenity",
		"Schroder Comet",
		"Strandberg Brick"
	],
	"sleeper_showdown": [
		"Strandberg Brick",
		"Strandberg Fastback",
		"Strandberg Aero",
		"Schroder 4Terrain",
		"Brutus Haymaker",
		"Strandberg Haymaker",
		"Zenith Centerback",
		"Zenith Trumpet",
		"Hoshi Orion",
		"Brutus Pillager",
		"Brutus Hustler",
		"Brutus Miami",
		"Mir Cars Sunstrike",
		"Schroder Compaque"
	],
	"transatlantic": [
		"Mir Cars Hutch",
		"Brutus Widowmaker",
		"Berkshire Blunt",
		"Schroder Comet",
		"Berkshire L6-S",
		"Bartoli Cruiser",
		"Berkshire Blunt II",
		"Mir Cars Sunstrike",
		"Brutus Coupe",
		"Brutus Swinger",
		"Kronstadt Suits"
	],
	"stingray_competition": [
		"Zenith Centerback"
	],
	"fwd_frenzy": [
		"Strandberg Fastback",
		"Strandberg Aero",
		"Sochaux Mistral",
		"Schroder Compaque Turbodiesel",
		"Brutus Miami",
		"Zenith Centerback",
		"Strandberg Brick"
	],
	"millennium_cup": [
		"Colossus Titan Max",
		"Colossus Behemoth",
		"Strandberg Haymaker",
		"Schroder Adventurer",
		"Schroder Atrix Q32",
		"Strandberg Fastback",
		"Strandberg Aero",
		"Schroder Compaque Turbodiesel",
		"Schroder 4Terrain",
		"Sochaux Mistral",
		"Brutus Miami",
		"Zenith Centerback",
		"Brutus Hustler",
		"Hoshi Orion",
		"Zenith Trumpet",
		"Mir Cars Sunstrike",
		"Zenith Horizon",
		"Brutus Coupe",
		"Brutus Haymaker",
		"Brutus Pillager",
		"Eisenach Lynx",
		"Kestrel Seabird",
		"Kestrel Speedster",
		"Berkshire Blunt"
	],
	"five_hundred_club": [
		"Berkshire Blunt II",
		"Kronstadt Suits",
		"Brutus R-1Z",
		"Linetti Shepherd",
		"Linetti Firestorm",
		"Mir Cars Raptor",
		"Bartoli Track Cruiser",
		"Mir Cars Athletic C70",
		"Kronstadt LeMans"
	]
}
var cup_rewards: Dictionary = {
	# Every car but the starter is a prize once, in time for a championship it can enter;
	# single-car cups get their car from a cup before them. The other cups pay cash only.
	"colossus": "Schroder Compaque Turbodiesel",   # -> Street Tuners
	"street_tuners": "Mir Cars Hutch",   # -> Muscle Hustle
	"muscle_hustle": "Zenith Trumpet",   # -> V6 Engines
	"v6_engines": "Zenith Diplomat",   # -> Zenith Competition
	"zenith_competition": "Kuro Vault",   # -> Businessman Racers
	"businessman_racers": "Kuro Serenity",   # -> Japanese Cup
	"japanese_cup": "Mir Cars Nightwolf",   # -> Diesel Masters
	"diesel_masters": "Strandberg Fastback",   # -> FWD Frenzy / Boost Club
	"fwd_frenzy": "Kronstadt Kompressor",   # -> Boost Club
	"boost_club": "Schroder Compaque",   # -> Rally Legends
	"rally_legends": "Schroder Adventurer",   # -> Four-Wheel Grip / Brute Force
	"all_wheel_grip": "Strandberg Haymaker",   # -> Brute Force / Wagon Wars
	"everyman_open": "Strandberg Brick",   # -> FWD Frenzy / Boost Club
	"goblin_grand_prix": "Eisenach Margay",   # -> Rally Legends / Eisenach Cup
	"executive_express": "Hoshi Orion",   # -> Japanese Cup / Rally Legends
	"brute_force": "Brutus Coupe",   # -> Urban Performance
	"urban_performance_cars": "Zenith Horizon",   # -> Roadster Rally / Coupe Clash
	"four_door_derby": "Brutus Miami",   # -> Luxury Liners
	"luxury_liners": "Eisenach Lynx",   # -> Eisenach Cup
	"eisenach_cup": "Kestrel Seabird",   # -> Low Displacement / Colin Tribute
	"low_displacement_challenge": "Colossus Titan Max",   # -> Millennium Cup / American Thunder
	"colin_tribute": "Kestrel Speedster",   # -> Speedster Tournament
	"speedster_tournament": "Schroder Atrix Q32",   # -> Roadster Rally / Drop Top Challenge
	"featherweights": "Zenith Centerback",   # -> Centerback Competition
	"wagon_wars": "Brutus Hustler",   # -> Sleeper Showdown
	"strandberg_cup": "Brutus Widowmaker",   # -> Transatlantic
	"roadster_rally": "Berkshire Classico",   # -> Coupe Clash
	"drop_top_challenge": "Mir Cars Sunstrike",   # -> Coupe Clash
	"kuro_cup": "Brutus Pillager",   # -> Sleeper Showdown
	"coupe_clash": "Sochaux Mistral",   # -> Under 400 HP
	"sleeper_showdown": "Strandberg Aero",   # -> Swedish Cup
	"japan_vs_germany": "Schroder 4Terrain",   # -> German Cup / Schroder Cup
	"kronstadt_cup": "Brutus Haymaker",   # -> American Thunder / Brutus Brawl
	"nineties_heroes": "Berkshire Blunt",   # -> British Invasion
	"sport_coupe_masters": "Schroder Comet",   # -> German Cup / Nineties Heroes
	"british_invasion": "Berkshire L6-S",   # -> Berkshire Cup
	"berkshire_cup": "Berkshire Blunt II",   # -> England vs Italy
	"under_400_hp": "Brutus Swinger",   # -> Transatlantic
	"swedish_cup": "Bartoli Cruiser",   # -> England vs Italy
	"england_vs_italy": "Kestrel Battleaxe",   # -> Kestrel Max
	"millennium_cup": "Kronstadt Suits",   # -> Transatlantic
	"gentleman_racers": "Linetti Shepherd",   # -> Supercars
	"transatlantic": "Mir Cars Raptor",   # -> Supercars
	"american_thunder": "Brutus R-1Z",   # -> 430 HP Club / Supercars
	"v8_fury": "Linetti Firestorm",   # -> V12 Engines
	"sport_racing": "Bartoli Track Cruiser",   # -> V12 Engines
	"grand_touring": "Kronstadt LeMans",   # -> V12 Engines / Track Cars
	"track_cars": "Mir Cars Athletic C70"   # -> World Grand Prix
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

	"everyman_open": {"eligible_classes": ["everyman_open"]},
	"goblin_grand_prix": {"eligible_classes": ["goblin_grand_prix"]},
	"executive_express": {"eligible_classes": ["sedans"]},
	"luxury_liners": {"eligible_classes": ["luxury_liners"]},
	"brute_force": {"eligible_classes": ["brute_force"]},
	"four_door_derby": {"eligible_classes": ["four_door_derby"]},
	"wagon_wars": {"eligible_classes": ["wagon_wars"]},
	"roadster_rally": {"eligible_classes": ["roadster_rally"]},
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
			if class_id in ["supercars", "track_cars"]:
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
