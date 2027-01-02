extends Node

var selected_car: String = ""          # scene path
var selected_car_name: String = ""     # car name string
var selected_body_kit := 0
var selected_ai_car: String = ""       # scene path
var selected_ai_car_name: String = ""  # car name string
var dealership_mode:bool=false
# Cars.gd
var garage_mode := false
var selected_color: Color = Color.WHITE
var selected_class: String = ""
var all_cars: Array = []
var manual_class_clear := false
var unlocked_cars: Dictionary = {}   # car_name -> { "unlocked": bool, "unlock_source": String }
var unlocked_save_path := "user://unlocked_cars.json"
var player_money: int = 0
var upgrades: Dictionary = {}   # car_name -> { weight, engine, steering, brakes }
var upgrades_save_path := "user://car_upgrades.json"
var money_save_path := "user://money.save"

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
var car_scene_paths = {
	# Tier 1
	"Colossus Titan Max": "res://Cars/hummer_h1.tscn",
	"Colossus Behemoth": "res://Cars/hummer_h2.tscn",
	"Mir Cars Nightwolf": "res://Cars/toyota_land_cruiser_80.tscn",
	"Schroder 4Terrain": "res://Cars/vw_passat_tdi_2003.tscn",
	"Schroder Smokescreen": "res://Cars/vw_golf_mk4.tscn",
	"Strandberg Artifact": "res://Cars/volvo_740_turbo.tscn",
	"Brutus Eurocar": "res://Cars/ford_contour_svt.tscn",
	# Tier 2
	"Berkshire Siamese": "res://Cars/jaguar_x_type.tscn",
	"Strandberg Fastback": "res://Cars/saab_93_viggen.tscn",
	"Schroder Compaque": "res://Cars/audi_s3_8l.tscn",
	"Strandberg Brick": "res://Cars/volvo_850r.tscn",
	"Eisenach Margay": "res://Cars/bmw_m3_e30.tscn",
	"Schroder Atrix Q32": "res://Cars/audi_tt_roadster.tscn",
	"Brutus Matador": "res://Cars/ford_taurus_sho_1993.tscn",
	"Kronstadt Kompressor": "res://Cars/mercedes_c230_w202.tscn",
	"Zenith Centerback": "res://Cars/nissan_maxima_2002.tscn",
	# Tier 3
	"Brutus Viper": "res://Cars/shelby_gt500_1967.tscn",
	"Mir Cars Hutch": "res://Cars/chevrolet_chevelle_ss.tscn",
	"Brutus Pillager": "res://Cars/ford_mustang_gt_2005.tscn",
	"Brutus Haymaker": "res://Cars/chevrolet_silverado_ss_2003.tscn",
	"Brutus Haymaker Mini": "res://Cars/gmc_typhoon.tscn",
	"Brutus Monstertruck": "res://Cars/dodge_ram_srt10.tscn",
	# Tier 4
	"Brutus Miami": "res://Cars/cadillac_seville_sts.tscn",
	"Zenith Diplomat": "res://Cars/infiniti_q45t_1997.tscn",
	"Brutus BR9": "res://Cars/lincoln_continental.tscn",
	"Sochaux Mistral": "res://Cars/peugeot_607.tscn",
	"Kuro Vault": "res://Cars/lexus_ls400.tscn",
	"Strandberg Colosso": "res://Cars/volvo_xc90.tscn",
	"Brutus Matador II": "res://Cars/ford_taurus_sho_2011.tscn",
	# Tier 5
	"Zenith Horizon": "res://Cars/nissan_350z.tscn",
	"Strandberg Turbo": "res://Cars/saab_95_aero_2003.tscn",
	"Hoshi Orion": "res://Cars/subaru_legacy_gt.tscn",
	"Kuro Serenity": "res://Cars/lexus_sc400.tscn",
	"Bartoli Serpent": "res://Cars/alfa_romeo_gt.tscn",
	"Brutus Hustler": "res://Cars/lincoln_ls.tscn",
	"Zenith Trumpet": "res://Cars/infiniti_g35_2006.tscn",
	"Berkshire Blunt": "res://Cars/jaguar_s_type_r.tscn",
	"Kronstadt Atrocity": "res://Cars/mercedes_e55_w210.tscn",
	"Brutus Swinger": "res://Cars/pontiac_gto_2006.tscn",
	# Tier 6
	"Berkshire L6-S": "res://Cars/aston_martin_db7.tscn",
	"Eisenach Batwing": "res://Cars/bmw_850ci.tscn",
	"Schroder Comet": "res://Cars/porsche_911_targa_1997.tscn",
	"Berkshire Blunt II": "res://Cars/jaguar_xfr_2010.tscn",
	"Bartoli Cruiser": "res://Cars/maserati_4200_gt.tscn",
	"Kestrel Seabird": "res://Cars/lotus_exige_s.tscn",
	"Kestrel Speedster": "res://Cars/morgan_aero_8.tscn",
	# Tier 7
	"Kronstadt President": "res://Cars/mercedes_cl600.tscn",
	"Schroder Predator": "res://Cars/porsche_911_turbo_996.tscn",
	"Eisenach Formula": "res://Cars/bmw_m5_e60.tscn",
	"Kestrel Battleaxe": "res://Cars/tvr_sagaris.tscn",
	"Kronstadt Trackster": "res://Cars/mercedes_sl65_black.tscn",
}
var radar_target_speeds := {
	"tier1": 160,
	"tier2": 185,
	"tier3": 195,
	"tier4": 195,
	"tier5": 205,
	"tier6": 215,
	"tier7": 240,
}
var car_colors = {
	# Tier 1
	"Colossus Titan Max": [
		Color8(255,0,0),
		Color8(255,255,0),
		Color8(0,0,0)
	],
	"Colossus Behemoth": [
		Color8(255,255,0),
		Color8(255,0,0),
		Color8(0,0,0)
	],
	"Mir Cars Nightwolf": [
		Color8(20,58,46),     # Dark Green Mica (default)
		Color8(236,236,232),  # Super White
		Color8(172,174,176),  # Silver Metallic
		Color8(30,40,72),     # Dark Blue Mica
		Color8(18,18,20),     # Black
		Color8(110,24,30),    # Dark Red Mica
		Color8(176,162,132)   # Beige Metallic
	],
	"Schroder 4Terrain": [
		Color8(28,46,84),   # Indigo Blue (default)
		Color8(178,182,186),   # Reflex Silver
		Color8(18,18,20),   # Black Magic
		Color8(40,66,52),   # Fresco Green
		Color8(110,24,34),   # Colorado Red
		Color8(228,226,216)   # Candy White
	],
	"Schroder Smokescreen": [
		Color8(118,122,126),  # Platinum Grey (default)
		Color8(178,181,185),  # Reflex Silver
		Color8(20,20,22),  # Black
		Color8(150,24,30),  # Tornado Red
		Color8(30,50,100),  # Indigo Blue
		Color8(236,236,232),  # White
	],
	"Strandberg Artifact": [
		Color8(132,30,34),  # Wine Red (default)
		Color8(236,232,220),  # Polar White
		Color8(24,26,30),  # Black
		Color8(44,62,88),  # Dark Blue
		Color8(150,140,112),  # Gold Beige
		Color8(160,164,168),  # Silver
	],
	"Brutus Eurocar": [
		Color8(168,172,176),  # Silver Frost (default)
		Color8(22,22,24),  # Black
		Color8(150,22,30),  # Toreador Red
		Color8(236,236,234),  # White
		Color8(34,62,110),  # Tropic Blue
	],
	# Tier 2
	"Berkshire Siamese": [
		Color8(26,62,46),  # Racing Green (default)
		Color8(176,180,184),  # Platinum Silver
		Color8(18,18,20),  # Anthracite
		Color8(30,44,84),  # Pacific Blue
		Color8(120,26,34),  # Carnival Red
		Color8(206,196,172),  # Topaz
	],
	"Strandberg Fastback": [
		Color8(35,85,165),     # Lightning Blue (default)
		Color8(235,190,20),    # Monte Carlo Yellow
		Color8(15,15,17),      # Black
		Color8(175,178,182),   # Silver
		Color8(95,98,104)      # Steel Grey
	],
	"Schroder Compaque": [
		Color8(214,170,24),   # Imola Yellow (default)
		Color8(24,58,130),   # Nogaro Blue
		Color8(176,180,184),   # Silver
		Color8(150,22,28),   # Misano Red
		Color8(16,16,18),   # Brilliant Black
		Color8(236,236,232)   # White
	],
	"Strandberg Brick": [
		Color8(235,235,235), # Arctic White (default)
		Color8(15,15,15),    # Jet Black
		Color8(185,185,185), # Silver Metallic
		Color8(235,210,95), # 850R Cream Yellow
		Color8(0,35,85),     # Nautic Blue
		Color8(15,45,120),   # Dark Sapphire Blue
		Color8(135,15,15),   # Garnet Red
		Color8(25,90,45)     # Dark Olive Green
	],
	"Eisenach Margay": [
		Color8(196,30,34),    # Henna Red (default)
		Color8(238,238,234),  # Alpine White
		Color8(18,18,20),     # Diamond Black
		Color8(176,180,184),  # Salmon Silver
		Color8(38,58,104),    # Royal Blue
		Color8(236,196,40)    # Dakar Yellow
	],
	"Schroder Atrix Q32": [
		Color8(192,192,192),
		Color8(255,255,255),
		Color8(140,0,255),
		Color8(0,120,160),
		Color8(200,40,40),
		Color8(20,20,20),
		Color8(255,140,0),
		Color8(255,215,0)
	],
	"Brutus Matador": [
		Color8(140,26,34),  # Electric Red (default)
		Color8(22,22,24),  # Ebony
		Color8(236,236,232),  # Oxford White
		Color8(40,64,104),  # Twilight Blue
		Color8(128,132,136),  # Titanium
		Color8(40,74,62),  # Deep Emerald
	],
	"Kronstadt Kompressor": [
		Color8(20,60,50),  # Tourmaline Green (default)
		Color8(16,16,18),  # Obsidian Black
		Color8(182,186,190),  # Brilliant Silver
		Color8(236,236,230),  # Polar White
		Color8(26,40,78),  # Azurite Blue
		Color8(112,22,34),  # Almandine Red
		Color8(92,96,102)   # Pearl Grey
	],
	"Zenith Centerback": [
		Color8(255,255,255),   # Pearl White (default)
		Color8(15,15,15),      # Obsidian Black
		Color8(95,95,105),     # Gunmetal Grey
		Color8(125,0,0)        # Deep Burgundy
	],
	# Tier 3
	"Brutus Viper": [
		Color8(0,0,128),
		Color8(255,255,255),
		Color8(200,200,200),
		Color8(160,0,0),
		Color8(0,0,0),
		Color8(255,140,0),
		Color8(255,215,0),
		Color8(0,70,40)
	],
	"Mir Cars Hutch": [
		Color8(228,31,36),
		Color8(255,255,255),
		Color8(160,160,160),
		Color8(0,40,120),
		Color8(20,20,20),
		Color8(255,140,0)
	],
	"Brutus Pillager": [
		Color8(200,28,32),  # Torch Red (default)
		Color8(22,22,24),  # Black
		Color8(232,186,44),  # Screaming Yellow
		Color8(34,58,116),  # Sonic Blue
		Color8(176,180,184),  # Satin Silver
		Color8(236,236,232),  # Performance White
		Color8(70,76,82),  # Mineral Grey
	],
	"Brutus Haymaker": [
		Color8(16,16,18),   # Black (default)
		Color8(168,18,24),   # Victory Red
		Color8(150,153,157),   # Silver Birch
		Color8(26,48,98)   # Arrival Blue
	],
	"Brutus Haymaker Mini": [
		Color8(20,20,22),  # Black (default)
		Color8(138,24,32),  # Apple Red
		Color8(236,236,232),  # Frost White
		Color8(34,60,112),  # Bright Blue
		Color8(112,116,120),  # Forest Grey
		Color8(28,98,98),  # Bright Teal
	],
	"Brutus Monstertruck": [
		Color8(176,24,30),  # Flame Red (default)
		Color8(20,20,22),  # Black
		Color8(176,180,184),  # Bright Silver
		Color8(236,236,232),  # White
		Color8(232,188,40),  # Solar Yellow
	],
	# Tier 4
	"Brutus Miami": [
		Color8(245,245,240),   # White Diamond (default)
		Color8(20,20,20),      # Jet Black
		Color8(185,185,175),   # Silver Frost
		Color8(60,60,70),      # Gunmetal Grey
		Color8(145,145,125),   # Champagne Beige
		Color8(90,70,50),      # Cashmere Brown
		Color8(25,35,80),      # Midnight Blue
		Color8(123,3,35),      # Crimson Pearl
		Color8(150,150,170),   # Platinum Mist
		Color8(0,66,37)        # Emerald Green
	],
	"Zenith Diplomat": [
		Color8(0,0,0),        # Black (default)
		Color8(255,255,255),  # White
		Color8(128,128,128),  # Silver
		Color8(25,35,80),     # Midnight Blue
		Color8(80,20,20)      # Burgundy
	],
	"Brutus BR9": [
		Color8(206,200,186),  # Ivory Pearl (default)
		Color8(24,24,26),  # Black
		Color8(150,154,158),  # Silver Frost
		Color8(62,24,32),  # Autumn Red
		Color8(44,58,86),  # Pearl Blue
		Color8(74,90,78),  # Spruce Green
	],
	"Sochaux Mistral": [
		Color8(74,76,80),   # Manitoba Grey (default)
		Color8(18,18,22),   # Obsidian Black
		Color8(188,191,194),   # Aluminium
		Color8(26,36,66),   # Montebello Blue
		Color8(92,28,36),   # Dark Garnet
		Color8(186,176,150)   # Champagne
	],
	"Kuro Vault": [
		Color8(123,3,35),
		Color8(255,255,255),
		Color8(60,60,60),
		Color8(0,70,120),
		Color8(180,180,180),
		Color8(20,40,60)
	],
	"Strandberg Colosso": [
		Color8(74,28,34),     # Ruby Red (default)
		Color8(16,16,18),     # Black Sapphire
		Color8(176,180,182),  # Silver
		Color8(58,64,70),     # Titanium Grey
		Color8(34,52,84),     # Barents Blue
		Color8(236,236,232),  # Ice White
		Color8(150,136,112)   # Ash Gold
	],
	"Brutus Matador II": [
		Color8(20,20,22),     # Tuxedo Black (default)
		Color8(170,172,175),  # Ingot Silver
		Color8(95,98,102),    # Sterling Grey
		Color8(140,15,20),    # Red Candy
		Color8(25,40,80),     # Kona Blue
		Color8(235,235,228),  # White Platinum
		Color8(150,125,95),   # Ginger Ale
		Color8(30,60,55)      # Atlantis Green
	],
	# Tier 5
	"Zenith Horizon": [
		Color8(255,116,49),
		Color8(255,255,255),
		Color8(0,90,180),
		Color8(180,180,180),
		Color8(20,20,20),
		Color8(200,40,40),
		Color8(120,0,180),
		Color8(255,215,0)
	],
	"Strandberg Turbo": [
		Color8(150,154,158),   # Steel Gray (default)
		Color8(20,20,22),   # Black
		Color8(170,20,30),   # Laser Red
		Color8(22,34,66),   # Midnight Blue
		Color8(205,207,208),   # Silver
		Color8(150,142,120)   # Parchment
	],
	"Hoshi Orion": [
		Color8(20,35,90),      # Regal Blue Pearl (default)
		Color8(110,15,25),     # Garnet Red Pearl
		Color8(175,178,182),   # Brilliant Silver
		Color8(15,15,17),      # Obsidian Black Pearl
		Color8(235,235,228),   # Satin White Pearl
		Color8(180,160,120),   # Champagne Gold Opal
		Color8(90,94,100)      # Diamond Gray
	],
	"Kuro Serenity": [
		Color8(20,40,60),
		Color8(255,255,255),
		Color8(180,180,180),
		Color8(60,60,60),
		Color8(0,0,0),
		Color8(90,70,50)
	],
	"Bartoli Serpent": [
		Color8(150,18,26),  # Alfa Red (default)
		Color8(20,20,22),  # Black
		Color8(96,104,110),  # Steel Grey
		Color8(36,52,92),  # Misano Blue
		Color8(176,180,184),  # Silver
		Color8(236,236,232),  # White
	],
	"Brutus Hustler": [
		Color8(20,20,20),     # Black
		Color8(255,255,255),  # White
		Color8(180,180,180),  # Silver
		Color8(60,80,130),    # Executive Blue
		Color8(120,30,30),    # Burgundy Red
		Color8(90,100,80)     # Sage Green
	],
	"Zenith Trumpet": [
		Color8(15,15,18),     # Black Obsidian (default)
		Color8(235,232,220),  # Ivory Pearl
		Color8(165,168,172),  # Liquid Platinum
		Color8(70,72,78),     # Diamond Graphite
		Color8(30,40,70),     # Midnight Blue
		Color8(90,25,30)      # Garnet
	],
	"Berkshire Blunt": [
		Color8(0,66,37),
		Color8(173,69,67),
		Color8(180,180,180),
		Color8(172,213,243),
		Color8(0,0,0),
		Color8(255,255,255),
		Color8(120,0,0),
		Color8(90,70,50),
		Color8(40,40,80),
		Color8(160,160,160)
	],
	"Kronstadt Atrocity": [
		Color8(172,176,180),  # Brilliant Silver (default)
		Color8(18,18,20),  # Obsidian Black
		Color8(38,44,62),  # Tanzanite Blue
		Color8(84,90,94),  # Tectite Grey
		Color8(236,236,232),  # Alabaster White
		Color8(96,24,32),  # Bordeaux
	],
	"Brutus Swinger": [
		Color8(196,54,24),   # Brazen Orange (default)
		Color8(26,60,128),   # Impulse Blue
		Color8(160,18,26),   # Torrid Red
		Color8(176,180,184),   # Quicksilver
		Color8(16,16,18),   # Phantom Black
		Color8(74,24,72)   # Cosmos Purple
	],
	# Tier 6
	"Berkshire L6-S": [
		Color8(46,54,64),
		Color8(255,255,255),
		Color8(80,120,160),
		Color8(160,160,160),
		Color8(0,0,0),
		Color8(120,0,0)
	],
	"Eisenach Batwing": [
		Color8(28,42,88),  # Mauritius Blue (default)
		Color8(128,20,28),  # Calypso Red
		Color8(20,20,22),  # Jet Black
		Color8(168,172,176),  # Arctic Silver
		Color8(70,76,80),  # Granite
		Color8(28,66,56),  # Oxford Green
	],
	"Schroder Comet": [
		Color8(176,180,184),   # Arctic Silver (default)
		Color8(18,18,20),   # Black
		Color8(168,22,28),   # Guards Red
		Color8(26,58,50),   # Forest Green
		Color8(34,46,96),   # Iris Blue
		Color8(238,238,234)   # Glacier White
	],
	"Berkshire Blunt II": [
		Color8(14,46,34),   # British Racing Green (default)
		Color8(190,190,186),   # Liquid Silver
		Color8(16,16,18),   # Ebony
		Color8(24,40,88),   # Indigo Blue
		Color8(112,16,26),   # Claret Red
		Color8(240,240,236)   # Polaris White
	],
	"Bartoli Cruiser": [
		Color8(0,157,196),
		Color8(180,180,180),
		Color8(255,255,255),
		Color8(20,20,20),
		Color8(120,0,0),
		Color8(0,70,120),
		Color8(90,90,90)
	],
	"Kestrel Seabird": [
		Color8(50,205,50),
		Color8(255,80,20),
		Color8(255,255,255),
		Color8(255,200,0),
		Color8(0,120,200),
		Color8(200,40,40),
		Color8(20,20,20),
		Color8(180,180,180),
		Color8(140,0,255),
		Color8(0,70,40)
	],
	"Kestrel Speedster": [
		Color8(180,180,180),
		Color8(255,255,255),
		Color8(20,20,20),
		Color8(0,70,40),
		Color8(0,90,180),
		Color8(255,140,0),
		Color8(255,220,0),
		Color8(90,90,90)
	],
	# Tier 7
	"Kronstadt President": [
		Color8(20,22,26),  # Obsidian Black (default)
		Color8(178,180,182),  # Brilliant Silver
		Color8(40,48,74),  # Capri Blue
		Color8(112,104,90),  # Cubanite
		Color8(232,232,228),  # Diamond White
		Color8(74,26,34),  # Bordeaux
	],
	"Schroder Predator": [
		Color8(184,188,192),  # Arctic Silver (default)
		Color8(20,20,22),  # Black
		Color8(188,24,30),  # Guards Red
		Color8(236,198,40),  # Speed Yellow
		Color8(32,52,104),  # Lapis Blue
		Color8(72,80,84),  # Seal Grey
		Color8(236,236,232),  # White
	],
	"Eisenach Formula": [
		Color8(66,80,112),  # Interlagos Blue (default)
		Color8(92,96,100),  # Space Grey
		Color8(20,20,24),  # Carbon Black
		Color8(112,24,30),  # Indianapolis Red
		Color8(174,178,182),  # Silverstone
		Color8(236,236,232),  # Alpine White
	],
	"Kestrel Battleaxe": [
		Color8(180,20,35),
		Color8(255,255,255),
		Color8(255,140,0),
		Color8(200,40,80),
		Color8(120,255,40),
		Color8(160,40,200),
		Color8(20,20,20),
		Color8(255,215,0),
		Color8(0,90,180),
		Color8(180,180,180)
	],
	"Kronstadt Trackster": [
		Color8(226,226,222),  # Arctic White (default)
		Color8(20,20,22),  # Black
		Color8(170,174,178),  # Iridium Silver
		Color8(58,62,66),  # Magno Grey
		Color8(156,22,28),  # Fire Opal
	],
}

func _ready() -> void:
	load_color()
	_load_roster_version()
	load_unlocked_cars()
	load_money()
	initialize_upgrades()
	load_upgrades()
	_update_roster()
	if GameMode.game_mode != "Club Cups":
		selected_class = ""
	all_cars = get_unlocked_cars()

func _input(event: InputEvent) -> void:
	# Debug shortcut (G): only active in debug builds so players can't wipe their save.
	if OS.is_debug_build() and event.is_action_pressed("reset_progress"):
		reset_all_progress()

func on_car_selected(car_name: String) -> void:
	selected_car_name = car_name

	if GameMode.game_mode == "Club Cups":
		selected_class = ChampionshipState.active_cup
	else:
		selected_class = get_class_of_car(car_name)

	print("Car selected:", car_name, "→ class:", selected_class)



func on_game_mode_changed(new_mode: String) -> void:
	selected_class = ""
	print("GameMode switched to", new_mode, "→ class cleared")

func save_color() -> void:
	var f: FileAccess = FileAccess.open("user://car_color.save", FileAccess.WRITE)
	if f:
		f.store_line("%s,%s,%s,%s" % [selected_color.r, selected_color.g, selected_color.b, selected_color.a])
		f.close()


func load_color() -> void:
	if FileAccess.file_exists("user://car_color.save"):
		var f: FileAccess = FileAccess.open("user://car_color.save", FileAccess.READ)
		if f:
			var parts: PackedStringArray = f.get_line().split(",")
			if parts.size() == 4:
				selected_color = Color(
					parts[0].to_float(),
					parts[1].to_float(),
					parts[2].to_float(),
					parts[3].to_float()
				)
			f.close()


func pick_ai_car_path() -> String:
	if GameMode.game_mode != "Club Cups":
		if selected_class == "" and selected_car_name != "":
			selected_class = get_class_of_car(selected_car_name)

		var list: Array[String] = class_lists.get(selected_class, [])
		if list.is_empty():
			print("AI ERROR: Class", selected_class, "has no cars")
			return selected_car

		var chosen: String = list[randi() % list.size()]
		selected_ai_car_name = chosen
		return car_scene_paths.get(chosen, selected_car)

	var cup_id: String = ChampionshipState.active_cup
	var filtered: Array[String] = ClubCups.get_available_cars(cup_id)

	if filtered.is_empty():
		return selected_car

	var chosen_cup: String = filtered[randi() % filtered.size()]
	selected_ai_car_name = chosen_cup
	return car_scene_paths.get(chosen_cup, selected_car)



func get_ai_paths_for_class(_unused: Variant) -> Array[String]:
	randomize()
	var result: Array[String] = []

	if GameMode.game_mode != "Club Cups":
		if selected_class == "" and selected_car_name != "":
			selected_class = get_class_of_car(selected_car_name)

		var list: Array = class_lists.get(selected_class, [])
		if list.is_empty():
			print("AI ERROR: Class", selected_class, "has no cars, returning empty AI list")
			return []

		for i in range(7):
			var car_name: String = list[randi() % list.size()]
			result.append(car_scene_paths.get(car_name, selected_car))

		return result

	var cup_id: String = ChampionshipState.active_cup
	var filtered: Array

	if cup_id == "under_400_hp":
		# 🔥 Use full shuffled pool instead of static subset
		filtered = class_lists["under_400_hp"].duplicate()
		filtered.shuffle()
		print("DEBUG: Shuffled under_400_hp list:", filtered)
	else:
		filtered = ClubCups.get_available_cars(cup_id)
		filtered.shuffle()

	if filtered.is_empty():
		for i in range(7):
			result.append(selected_car)
		return result

	# ✅ Cycle through shuffled list → guarantees variety
	for i in range(min(7, filtered.size())):
		var car_name_cup: String = filtered[i]
		result.append(car_scene_paths.get(car_name_cup, selected_car))

	return result



func get_radar_target_speed() -> int:
	var real_class := get_class_of_car(selected_car_name)

	# convert championship IDs to main classes if needed
	if real_class in radar_target_speeds:
		return radar_target_speeds[real_class]

	return 180

func get_unlocked_cars() -> Array:
	var result: Array = []
	for car in all_cars:
		if car.category in RoadChallengeManager.unlocked_categories:
			result.append(car)
	return result


func apply_championship_class(cup_id: String) -> void:
	# Club Cups → class is exactly the cup ID
	selected_class = cup_id
	print("Championship class applied:", selected_class)


func get_ai_list_for_car(car_name: String) -> Array[String]:
	if GameMode.game_mode == "Club Cups":
		return class_lists.get(ChampionshipState.active_cup, [])

	for key: String in class_lists.keys():
		var cars_in_group: Array[String] = class_lists[key]
		if car_name in cars_in_group:
			return cars_in_group

	return []


func apply_auto_class_if_not_club() -> void:
	if GameMode.game_mode == "Club Cups":
		return

	if selected_class == "" and selected_car_name != "":
		selected_class = get_class_of_car(selected_car_name)



func get_class_of_car(car_name: String) -> String:
	for class_id: String in class_lists.keys():
		var cars: Array = class_lists[class_id]
		if car_name in cars:
			return class_id
	return ""


func reset_class_if_not_club() -> void:
	if GameMode.game_mode != "Club Cups":
		selected_class = ""
func save_unlocked_cars() -> void:
	var file = FileAccess.open(unlocked_save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(unlocked_cars))
		file.close()
		print("Unlocked cars saved")

# Cars renamed since earlier versions: old save name -> current name.
const RENAMED_CARS := {
	"Berkshire V12-S": "Berkshire L6-S",
	"Brutus Viper": "Brutus Widowmaker",
	"Strandberg Colosso": "Schroder Adventurer",
	"Brutus Stormbird": "Brutus Roadstar",
	"Zenith Panther": "Brutus Haymaker",      # QX56 dropped; owners get the pickup
	"Brutus Grizzly": "Brutus Haymaker",      # Grand Cherokee dropped before release
	"Brutus Dragster": "Schroder Habanero",  # Grand Prix GXP dropped; owners get the Cayenne
	"Berkshire Carbonblower": "Berkshire Carbon",
	"Berkshire Ocelot": "Berkshire Carbon",   # never sold under that name
	"Kronstadt Vesper": "Kronstadt Regent",   # CLK500 dropped; owners get the SL500
	"Kronstadt Pillager": "Berkshire Blunt II",   # CLS55 dropped; owners get the XFR
	"Brutus Supreme": "Kronstadt Suits",       # SVT Cobra dropped; owners get the E55
	"Berkshire Panther": "Schroder Comet",   # XK8 dropped; owners get the 911
	"Schroder Skylight": "Schroder Comet",
}

# Moves save entries kept under an old car name to the car's current name.
func _migrate_renamed(data: Dictionary) -> bool:
	var changed := false
	for old_name in RENAMED_CARS:
		if data.has(old_name):
			var new_name: String = RENAMED_CARS[old_name]
			if not data.has(new_name):
				data[new_name] = data[old_name]
			data.erase(old_name)
			changed = true
	return changed

# The roster was rebuilt twice. A name can mean another car now ("Zenith Centerback" was the G35,
# today it is the Maxima), so each step runs a single time per save and leaves a version file behind.
const ROSTER_VERSION := 3
const ROSTER_RENAMES := {
	"Zenith Centerback": "Zenith Trumpet",
	"Zenith Stingray": "Zenith Centerback",
	"Mir Cars Goblin": "Brutus Hustler",
	"Schroder Nomad": "Schroder Adventurer",
	"Strandberg Persian": "Strandberg Haymaker",
	"Strandberg Predator": "Strandberg Brick",
	"Schroder Smokescreen": "Schroder Compaque Turbodiesel",
	"Strandberg Jetstream": "Strandberg Fastback",
	"Berkshire Falcon": "Schroder Comet",
	"Brutus Matador II": "Brutus Pillager",
	"Brutus Venom": "Brutus R-1Z",
	"Brutus Sunstrike": "Mir Cars Sunstrike",
}
# Cars that left the roster: owners get this much money for each.
const RETIRED_CARS := {
	"Straeda Volant": 26250,
	"Schroder Rally": 37500,
	"Berkshire Siamese": 39000,
	"Eisenach Bengal": 33750,
	"Berkshire Mocha": 46500,
	"Bartoli Serpent": 48000,
	"Brutus Matador": 58500,
	"Schroder Prince": 71250,
	"Strandberg Slipstream": 36000,
	"Brutus Picador": 33750,
	"Schroder Blitz": 46500,
	"Eisenach Caracal": 42000,
	"Kronstadt Viscount": 54000,
	"Berkshire Carbon": 43500,
	"Berkshire Burmese": 82500,
	"Brutus Bodybuilder": 30000,
	"Kuro Workhorse": 39000,
	"Eisenach Formula": 139500,
	"Brutus Captain": 43500,
	"Brutus Mammoth": 67500,
	"Kronstadt Atrocity": 69000,
	"Berkshire Mark E": 153750,
	"Schroder Habanero": 58500,
	"Berkshire Tempest": 191250,
	"Kestrel Guillotine": 240000,
	"Linetti Terror": 345000,
	"Brutus Thunderbolt": 375000,
	"Brutus Roadstar": 67500,
	"Brutus Ambassador": 36000,
	"Kronstadt Baron": 63750,
	"Schroder Chancellor": 46500,
	"Strandberg Admiral": 34500,
	"Haechi Exodus": 58500,
	"Kuro Zephyr": 60000,
	"Schroder Touring": 90000,
	"Kronstadt Bogeyman": 73500,
	"Brutus Fighter": 78750,
	"Brutus Kudu": 28500,
	"Mir Cars Pillager": 31500,
	"Berkshire Greyhound": 33750,
	"Kaze Typhoon": 48750,
	"Strandberg Courier": 28500,
	"Mir Cars Meridian": 41250,
	"Kronstadt Regent": 67500,
	"Kaze Sprite": 16500,
	"Kuro Kitsune": 36000,
	"Tsubasa Raiden": 22500,
}
# The seven tiers (roster 3). A name can mean another car here too: today's Brutus Swinger is the
# old Mir Cars Sunstrike, and the car once called Brutus Swinger is gone.
const TIER_RENAMES := {
	"Brutus Widowmaker": "Brutus Viper",
	"Strandberg Haymaker": "Strandberg Colosso",
	"Brutus Pillager": "Brutus Matador II",
	"Strandberg Aero": "Strandberg Turbo",
	"Mir Cars Sunstrike": "Brutus Swinger",
	"Schroder Compaque Turbodiesel": "Schroder Smokescreen",
}
const TIER_RETIRED := {
	"Schroder Adventurer": 46500,
	"Berkshire Classico": 58500,
	"Brutus Coupe": 46500,
	"Eisenach Lynx": 69000,
	"Brutus Swinger": 73500,
	"Kronstadt Suits": 112500,
	"Brutus R-1Z": 247500,
	"Linetti Shepherd": 225000,
	"Linetti Firestorm": 270000,
	"Mir Cars Raptor": 307500,
	"Bartoli Track Cruiser": 450000,
	"Mir Cars Athletic C70": 525000,
	"Kronstadt LeMans": 487500,
}
var roster_save_path := "user://roster.json"
var roster_version := 1   # what this save was made with

func _load_roster_version() -> void:
	if FileAccess.file_exists(roster_save_path):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(roster_save_path))
		roster_version = int(data.get("version", 2)) if data is Dictionary else 2
	elif not FileAccess.file_exists(unlocked_save_path):
		roster_version = ROSTER_VERSION   # a new player: nothing to carry over

func _update_roster() -> void:
	if roster_version < ROSTER_VERSION:
		for path: String in [unlocked_save_path, upgrades_save_path, money_save_path]:
			if FileAccess.file_exists(path):
				DirAccess.copy_absolute(path, path + ".old_roster%d" % roster_version)
		if roster_version < 2:
			_to_new_roster(ROSTER_RENAMES, RETIRED_CARS, false)
		_to_new_roster(TIER_RENAMES, TIER_RETIRED, true)
		initialize_upgrades()
		save_unlocked_cars()
		save_upgrades()
		save_money()
		roster_version = ROSTER_VERSION
	if not FileAccess.file_exists(roster_save_path) or JSON.parse_string(FileAccess.get_file_as_string(roster_save_path)).get("version", 0) != ROSTER_VERSION:
		var file := FileAccess.open(roster_save_path, FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify({"version": ROSTER_VERSION}))
			file.close()

# Renamed cars keep their upgrades; for cars that left, the owner gets their sale price.
# retire_first: the retired names are the old ones (a renamed car may take a retired car's name).
func _to_new_roster(renames: Dictionary, retired: Dictionary, retire_first: bool) -> void:
	if retire_first:
		_retire(retired)
	unlocked_cars = _renamed(unlocked_cars, renames)
	upgrades = _renamed(upgrades, renames)
	if not retire_first:
		_retire(retired)

func _retire(retired: Dictionary) -> void:
	for car_name: String in retired:
		if unlocked_cars.erase(car_name):
			player_money += retired[car_name]
		upgrades.erase(car_name)

func _renamed(data: Dictionary, renames: Dictionary) -> Dictionary:
	var result := {}
	for car_name: String in data:
		result[renames.get(car_name, car_name)] = data[car_name]
	return result

func load_unlocked_cars() -> void:
	if not FileAccess.file_exists(unlocked_save_path):
		print("No unlocked cars save found, starting fresh")
		# Always unlock starter car
		unlocked_cars["Colossus Behemoth"] = { "unlocked": true, "unlock_source": "starter" }
		save_unlocked_cars()
		return

	var file = FileAccess.open(unlocked_save_path, FileAccess.READ)
	if file:
		var text = file.get_as_text()
		var data = JSON.parse_string(text)
		if typeof(data) == TYPE_DICTIONARY:
			unlocked_cars = data
		file.close()
		if roster_version < ROSTER_VERSION and _migrate_renamed(unlocked_cars):
			save_unlocked_cars()

	# Ensure starter car is always present
	if not unlocked_cars.has("Colossus Behemoth"):
		unlocked_cars["Colossus Behemoth"] = { "unlocked": true, "unlock_source": "starter" }
		save_unlocked_cars()

	print("Unlocked cars loaded:", unlocked_cars.keys())

func unlock_car(car_name: String, source: String = "manual") -> void:
	if not unlocked_cars.has(car_name):
		unlocked_cars[car_name] = { "unlocked": true, "unlock_source": source }
		save_unlocked_cars()
		print("Car unlocked:", car_name, "via", source)
func save_money() -> void:
	var f = FileAccess.open(money_save_path, FileAccess.WRITE)
	if f:
		f.store_line(str(player_money))
		f.close()
		print("Money saved:", player_money)

func load_money() -> void:
	if FileAccess.file_exists(money_save_path):
		var f = FileAccess.open(money_save_path, FileAccess.READ)
		if f:
			player_money = int(f.get_line())
			f.close()
	else:
		# Default starting balance
		player_money = 0
		save_money()
	print("Money loaded:", player_money)
func add_money(amount: int) -> void:
	player_money += amount
	save_money()
	print("Money added:", amount, "→ Balance:", player_money)

func spend_money(amount: int) -> bool:
	if player_money < amount:
		print("Not enough money! Balance:", player_money)
		return false
	player_money -= amount
	save_money()
	print("Money spent:", amount, "→ Balance:", player_money)
	return true
func enable_dealership_mode() -> void:
	dealership_mode = true
	print("Dealership mode enabled")

func disable_dealership_mode() -> void:
	dealership_mode = false
	print("Dealership mode disabled")
func reset_all_progress():
	# Reset unlocked cars
	Cars.unlocked_cars.clear()
	Cars.unlocked_cars["Colossus Behemoth"] = { "unlocked": true, "unlock_source": "starter" }
	Cars.save_unlocked_cars()
	Cars.upgrades.clear()
	Cars.initialize_upgrades()
	Cars.save_upgrades()
	# Reset money
	Cars.player_money = 0
	Cars.save_money()

	# Reset Club Cups career
	ClubCups.reset_career()

	# Reset Road Challenge
	RoadChallengeSave.reset_progress()

	print("🔥 ALL PROGRESS RESET — Fresh start!")
func initialize_upgrades():
	for car_name in car_scene_paths.keys():
		if not upgrades.has(car_name):
			upgrades[car_name] = {
				"weight": 0,
				"engine": 0,
				"steering": 0,
				"brakes": 0
			}
func save_upgrades():
	var file := FileAccess.open(upgrades_save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(upgrades))
		file.close()
		print("Upgrades saved")
func load_upgrades():
	if not FileAccess.file_exists(upgrades_save_path):
		print("No upgrade save found, starting fresh")
		save_upgrades()
		return

	var file := FileAccess.open(upgrades_save_path, FileAccess.READ)
	if file:
		var text := file.get_as_text()
		var data :Dictionary= JSON.parse_string(text)
		if typeof(data) == TYPE_DICTIONARY:
			upgrades = data
		file.close()
		if roster_version < ROSTER_VERSION and _migrate_renamed(upgrades):
			save_upgrades()

	print("Upgrades loaded:", upgrades.keys())
func get_radar_target_speed_formatted() -> String:
	var target_kmh :int= radar_target_speeds.get(selected_class, 180)

	if SpeedSettings.SPEED_UNIT.to_lower() == "mph":
		var mph := int(target_kmh * 0.621371)
		return "%d mph" % mph
	else:
		return "%d km/h" % target_kmh
func apply_bodykit(car: Node, car_name: String):
	if car == null:
		return

	var saved_kit := get_body_kit(car_name)

	await get_tree().process_frame

	if !is_instance_valid(car):
		return

	var kit1 = car.get_node_or_null("ModelRoot/BodyKit1")
	var kit2 = car.get_node_or_null("ModelRoot/BodyKit2")

	if kit1 == null and kit2 == null:
		return

	if kit1:
		kit1.visible = saved_kit == 1

	if kit2:
		kit2.visible = saved_kit == 2
func get_body_kit(car_name: String) -> int:

	if not unlocked_cars.has(car_name):
		return 0

	return unlocked_cars[car_name].get(
		"body_kit",
		0
	)
