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
var car_scene_paths = {
	# 4x4 SUV
	"Colossus Titan Max":"res://Cars/hummer_h1.tscn",
	"Colossus Behemoth":"res://Cars/hummer_h2.tscn",
	"Strandberg Haymaker":"res://Cars/volvo_xc90.tscn",
	"Mir Cars Nightwolf":"res://Cars/toyota_land_cruiser_80.tscn",
	"Schroder Adventurer":"res://Cars/vw_touareg.tscn",
	# Classic
	"Brutus Widowmaker":"res://Cars/shelby_gt500_1967.tscn",
	"Mir Cars Hutch":"res://Cars/chevrolet_chevelle_ss.tscn",
	"Eisenach Margay":"res://Cars/bmw_m3_e30.tscn",
	"Berkshire Classico":"res://Cars/jaguar_e_type_v12.tscn",
	# Compact Cars
	"Schroder Compaque":"res://Cars/audi_s3_8l.tscn",
	"Schroder Atrix Q32":"res://Cars/audi_tt_roadster.tscn",
	"Strandberg Fastback":"res://Cars/saab_93_viggen.tscn",
	"Kronstadt Kompressor":"res://Cars/mercedes_c230_w202.tscn",
	"Schroder Compaque Turbodiesel":"res://Cars/vw_golf_mk5.tscn",
	# Executive Cars
	"Brutus Miami":"res://Cars/cadillac_seville_sts.tscn",
	"Kuro Vault":"res://Cars/lexus_ls400.tscn",
	"Zenith Diplomat":"res://Cars/infiniti_q45t_1997.tscn",
	"Brutus Hustler":"res://Cars/lincoln_ls.tscn",
	"Hoshi Orion":"res://Cars/subaru_legacy_gt.tscn",
	"Strandberg Aero":"res://Cars/saab_95_aero_2003.tscn",
	# Everyman Performance Cars
	"Schroder 4Terrain":"res://Cars/vw_passat_tdi_2003.tscn",
	"Zenith Centerback":"res://Cars/nissan_maxima_2002.tscn",
	"Brutus Haymaker":"res://Cars/chevrolet_silverado_ss_2003.tscn",
	"Sochaux Mistral":"res://Cars/peugeot_607.tscn",
	# Urban Performance
	"Zenith Trumpet":"res://Cars/infiniti_g35_2006.tscn",
	"Mir Cars Sunstrike":"res://Cars/pontiac_gto_2006.tscn",
	"Zenith Horizon":"res://Cars/nissan_350z.tscn",
	"Strandberg Brick":"res://Cars/volvo_850r.tscn",
	"Brutus Pillager":"res://Cars/ford_taurus_sho_2011.tscn",
	"Brutus Coupe":"res://Cars/ford_mustang_gt_2003.tscn",
	# Sport Coupe
	"Eisenach Lynx":"res://Cars/bmw_635d.tscn",
	"Kestrel Seabird":"res://Cars/lotus_exige_s.tscn",
	"Kuro Serenity":"res://Cars/lexus_sc400.tscn",
	"Kestrel Speedster":"res://Cars/morgan_aero_8.tscn",
	"Berkshire Blunt":"res://Cars/jaguar_s_type_r.tscn",
	"Schroder Comet":"res://Cars/porsche_911_targa_1997.tscn",
	# Sport Racing
	"Berkshire Blunt II":"res://Cars/jaguar_xfr_2010.tscn",
	"Berkshire L6-S":"res://Cars/aston_martin_db9.tscn",
	"Bartoli Cruiser":"res://Cars/maserati_4200_gt.tscn",
	"Kestrel Battleaxe":"res://Cars/tvr_sagaris.tscn",
	"Brutus Swinger":"res://Cars/chevrolet_camaro_z28.tscn",
	"Kronstadt Suits":"res://Cars/mercedes_e55_w211.tscn",
	# Supercars
	"Brutus R-1Z":"res://Cars/chevrolet_corvette_z06.tscn",
	"Linetti Shepherd":"res://Cars/lamborghini_gallardo.tscn",
	"Linetti Firestorm":"res://Cars/lamborghini_diablo_roadster.tscn",
	"Mir Cars Raptor":"res://Cars/saleen_s7.tscn",
	# Track Cars
	"Bartoli Track Cruiser":"res://Cars/maserati_mc12.tscn",
	"Mir Cars Athletic C70":"res://Cars/pagani_zonda_c12s.tscn",
	"Kronstadt LeMans":"res://Cars/mercedes_clk_gtr.tscn",
}
var radar_target_speeds := {
	"suv": 160,
	"compact": 185,
	"muscle": 200,
	"sedans": 195,
	"everyman": 190,
	"urban": 200,
	"sport": 210,
	"sport_racing": 230,
	"supercars": 270,
	"track_cars": 280   # 300 was out of reach without nitro
}
var car_colors = {
	# 4x4 SUV
	"Colossus Titan Max":[
		Color8(255,0,0),
		Color8(255,255,0),
		Color8(0,0,0)
	],
	"Colossus Behemoth":[
		Color8(255,255,0),
		Color8(255,0,0),
		Color8(0,0,0)
	],
	"Strandberg Haymaker":[
		Color8(74,28,34),     # Ruby Red (default)
		Color8(16,16,18),     # Black Sapphire
		Color8(176,180,182),  # Silver
		Color8(58,64,70),     # Titanium Grey
		Color8(34,52,84),     # Barents Blue
		Color8(236,236,232),  # Ice White
		Color8(150,136,112)   # Ash Gold
	],
	"Mir Cars Nightwolf":[
		Color8(20,58,46),     # Dark Green Mica (default)
		Color8(236,236,232),  # Super White
		Color8(172,174,176),  # Silver Metallic
		Color8(30,40,72),     # Dark Blue Mica
		Color8(18,18,20),     # Black
		Color8(110,24,30),    # Dark Red Mica
		Color8(176,162,132)   # Beige Metallic
	],
	"Schroder Adventurer": [
		Color8(178, 180, 182), # Reflex Silver (default)
		Color8(15, 15, 17),    # Black
		Color8(236, 236, 232), # Campanella White
		Color8(95, 98, 100),   # Offroad Grey
		Color8(30, 45, 80),    # Shadow Blue
		Color8(110, 20, 30),   # Wild Cherry Red
		Color8(85, 95, 80)     # Galapagos
	],
	# Classic
	"Brutus Widowmaker":[
		Color8(0,0,128),
		Color8(255,255,255),
		Color8(200,200,200),
		Color8(160,0,0),
		Color8(0,0,0),
		Color8(255,140,0),
		Color8(255,215,0),
		Color8(0,70,40)
	],
	"Mir Cars Hutch":[
		Color8(228,31,36),
		Color8(255,255,255),
		Color8(160,160,160),
		Color8(0,40,120),
		Color8(20,20,20),
		Color8(255,140,0)
	],
	"Eisenach Margay":[
		Color8(196,30,34),    # Henna Red (default)
		Color8(238,238,234),  # Alpine White
		Color8(18,18,20),     # Diamond Black
		Color8(176,180,184),  # Salmon Silver
		Color8(38,58,104),    # Royal Blue
		Color8(236,196,40)    # Dakar Yellow
	],
	"Berkshire Classico":[
		Color8(150,20,28),   # Signal Red (default)
		Color8(18,58,40),   # Racing Green
		Color8(236,230,212),   # Old English White
		Color8(150,172,190),   # Pale Blue
		Color8(196,168,60),   # Primrose
		Color8(16,16,18)   # Black
	],
	# Compact Cars
	"Schroder Compaque":[
		Color8(214,170,24),   # Imola Yellow (default)
		Color8(24,58,130),   # Nogaro Blue
		Color8(176,180,184),   # Silver
		Color8(150,22,28),   # Misano Red
		Color8(16,16,18),   # Brilliant Black
		Color8(236,236,232)   # White
	],
	"Schroder Atrix Q32":[
		Color8(192,192,192),
		Color8(255,255,255),
		Color8(140,0,255),
		Color8(0,120,160),
		Color8(200,40,40),
		Color8(20,20,20),
		Color8(255,140,0),
		Color8(255,215,0)
	],
	"Strandberg Fastback":[
		Color8(35,85,165),     # Lightning Blue (default)
		Color8(235,190,20),    # Monte Carlo Yellow
		Color8(15,15,17),      # Black
		Color8(175,178,182),   # Silver
		Color8(95,98,104)      # Steel Grey
	],
	"Kronstadt Kompressor":[
		Color8(20,60,50),  # Tourmaline Green (default)
		Color8(16,16,18),  # Obsidian Black
		Color8(182,186,190),  # Brilliant Silver
		Color8(236,236,230),  # Polar White
		Color8(26,40,78),  # Azurite Blue
		Color8(112,22,34),  # Almandine Red
		Color8(92,96,102)   # Pearl Grey
	],
	"Schroder Compaque Turbodiesel":[
		Color8(170,172,176),   # Light Silver (default)
		Color8(16,16,18),      # Brilliant Black
		Color8(160,20,26),     # Laser Red
		Color8(28,44,92),      # Santorin Blue
		Color8(225,180,30),    # Imola Yellow
		Color8(236,236,232)    # Casablanca White
	],
	# Executive Cars
	"Brutus Miami":[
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
	"Kuro Vault":[
		Color8(123,3,35),
		Color8(255,255,255),
		Color8(60,60,60),
		Color8(0,70,120),
		Color8(180,180,180),
		Color8(20,40,60)
	],
	"Zenith Diplomat":[
		Color8(0,0,0),        # Black (default)
		Color8(255,255,255),  # White
		Color8(128,128,128),  # Silver
		Color8(25,35,80),     # Midnight Blue
		Color8(80,20,20)      # Burgundy
	],
	"Brutus Hustler":[
		Color8(20,20,20),     # Black
		Color8(255,255,255),  # White
		Color8(180,180,180),  # Silver
		Color8(60,80,130),    # Executive Blue
		Color8(120,30,30),    # Burgundy Red
		Color8(90,100,80)     # Sage Green
	],
	"Hoshi Orion":[
		Color8(20,35,90),      # Regal Blue Pearl (default)
		Color8(110,15,25),     # Garnet Red Pearl
		Color8(175,178,182),   # Brilliant Silver
		Color8(15,15,17),      # Obsidian Black Pearl
		Color8(235,235,228),   # Satin White Pearl
		Color8(180,160,120),   # Champagne Gold Opal
		Color8(90,94,100)      # Diamond Gray
	],
	"Strandberg Aero":[
		Color8(150,154,158),   # Steel Gray (default)
		Color8(20,20,22),   # Black
		Color8(170,20,30),   # Laser Red
		Color8(22,34,66),   # Midnight Blue
		Color8(205,207,208),   # Silver
		Color8(150,142,120)   # Parchment
	],
	# Everyman Performance Cars
	"Schroder 4Terrain":[
		Color8(28,46,84),   # Indigo Blue (default)
		Color8(178,182,186),   # Reflex Silver
		Color8(18,18,20),   # Black Magic
		Color8(40,66,52),   # Fresco Green
		Color8(110,24,34),   # Colorado Red
		Color8(228,226,216)   # Candy White
	],
	"Zenith Centerback":[
		Color8(255,255,255),   # Pearl White (default)
		Color8(15,15,15),      # Obsidian Black
		Color8(95,95,105),     # Gunmetal Grey
		Color8(125,0,0)        # Deep Burgundy
	],
	"Brutus Haymaker":[
		Color8(16,16,18),   # Black (default)
		Color8(168,18,24),   # Victory Red
		Color8(150,153,157),   # Silver Birch
		Color8(26,48,98)   # Arrival Blue
	],
	"Sochaux Mistral":[
		Color8(74,76,80),   # Manitoba Grey (default)
		Color8(18,18,22),   # Obsidian Black
		Color8(188,191,194),   # Aluminium
		Color8(26,36,66),   # Montebello Blue
		Color8(92,28,36),   # Dark Garnet
		Color8(186,176,150)   # Champagne
	],
	# Urban Performance
	"Zenith Trumpet":[
		Color8(15,15,18),     # Black Obsidian (default)
		Color8(235,232,220),  # Ivory Pearl
		Color8(165,168,172),  # Liquid Platinum
		Color8(70,72,78),     # Diamond Graphite
		Color8(30,40,70),     # Midnight Blue
		Color8(90,25,30)      # Garnet
	],
	"Mir Cars Sunstrike":[
	Color8(196,54,24),   # Brazen Orange (default)
	Color8(26,60,128),   # Impulse Blue
	Color8(160,18,26),   # Torrid Red
	Color8(176,180,184),   # Quicksilver
	Color8(16,16,18),   # Phantom Black
	Color8(74,24,72)   # Cosmos Purple
],
	"Zenith Horizon":[
		Color8(255,116,49),
		Color8(255,255,255),
		Color8(0,90,180),
		Color8(180,180,180),
		Color8(20,20,20),
		Color8(200,40,40),
		Color8(120,0,180),
		Color8(255,215,0)
	],
	"Strandberg Brick":[
		Color8(235,235,235), # Arctic White (default)
		Color8(15,15,15),    # Jet Black
		Color8(185,185,185), # Silver Metallic
		Color8(235,210,95), # 850R Cream Yellow
		Color8(0,35,85),     # Nautic Blue
		Color8(15,45,120),   # Dark Sapphire Blue
		Color8(135,15,15),   # Garnet Red
		Color8(25,90,45)     # Dark Olive Green
	],
	"Brutus Pillager":[
		Color8(20,20,22),     # Tuxedo Black (default)
		Color8(170,172,175),  # Ingot Silver
		Color8(95,98,102),    # Sterling Grey
		Color8(140,15,20),    # Red Candy
		Color8(25,40,80),     # Kona Blue
		Color8(235,235,228),  # White Platinum
		Color8(150,125,95),   # Ginger Ale
		Color8(30,60,55)      # Atlantis Green
	],
	"Brutus Coupe":[
		Color8(168,24,30),   # Torch Red (default)
		Color8(18,18,20),   # Black
		Color8(40,72,136),   # Sonic Blue
		Color8(178,181,185),   # Silver
		Color8(84,88,92),   # Mineral Grey
		Color8(232,230,222)   # Oxford White
	],
	# Sport Coupe
	"Eisenach Lynx":[
		Color8(25,40,75),      # Monaco Blue (default)
		Color8(240,240,236),   # Alpine White
		Color8(20,22,26),      # Black Sapphire
		Color8(180,183,186),   # Titanium Silver
		Color8(80,82,88),      # Space Grey
		Color8(150,20,25),     # Vermilion Red
		Color8(130,105,80)     # Mojave
	],
	"Kestrel Seabird":[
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
	"Kuro Serenity":[
		Color8(20,40,60),
		Color8(255,255,255),
		Color8(180,180,180),
		Color8(60,60,60),
		Color8(0,0,0),
		Color8(90,70,50)
	],
	"Kestrel Speedster":[
		Color8(180,180,180),
		Color8(255,255,255),
		Color8(20,20,20),
		Color8(0,70,40),
		Color8(0,90,180),
		Color8(255,140,0),
		Color8(255,220,0),
		Color8(90,90,90)
	],
	"Berkshire Blunt":[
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
	"Schroder Comet":[
		Color8(176,180,184),   # Arctic Silver (default)
		Color8(18,18,20),   # Black
		Color8(168,22,28),   # Guards Red
		Color8(26,58,50),   # Forest Green
		Color8(34,46,96),   # Iris Blue
		Color8(238,238,234)   # Glacier White
	],
	# Sport Racing
	"Berkshire Blunt II":[
		Color8(14,46,34),   # British Racing Green (default)
		Color8(190,190,186),   # Liquid Silver
		Color8(16,16,18),   # Ebony
		Color8(24,40,88),   # Indigo Blue
		Color8(112,16,26),   # Claret Red
		Color8(240,240,236)   # Polaris White
	],
	"Berkshire L6-S":[
		Color8(46,54,64),
		Color8(255,255,255),
		Color8(80,120,160),
		Color8(160,160,160),
		Color8(0,0,0),
		Color8(120,0,0)
	],
	"Bartoli Cruiser":[
		Color8(0,157,196),
		Color8(180,180,180),
		Color8(255,255,255),
		Color8(20,20,20),
		Color8(120,0,0),
		Color8(0,70,120),
		Color8(90,90,90)
	],
	"Kestrel Battleaxe":[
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
	"Brutus Swinger":[
		Color8(166,18,26),   # Bright Red (default)
		Color8(230,232,232),   # Arctic White
		Color8(24,48,112),   # Navy Blue
		Color8(206,80,28),   # Sunset Orange
		Color8(20,20,22),   # Onyx Black
		Color8(110,114,120)   # Light Pewter
	],
	"Kronstadt Suits":[
		Color8(150,156,162),   # Brilliant Silver (default)
		Color8(18,18,20),   # Obsidian Black
		Color8(74,80,86),   # Flint Grey
		Color8(34,48,80),   # Tanzanite Blue
		Color8(96,20,28),   # Bordeaux Red
		Color8(232,232,228)   # Alabaster White
	],
	# Supercars
	"Brutus R-1Z":[
		Color8(255,0,0),
		Color8(255,255,255),
		Color8(180,180,180),
		Color8(0,0,0),
		Color8(0,40,120),
		Color8(255,140,0),
		Color8(255,215,0),
		Color8(140,0,255)
	],
	"Linetti Shepherd":[
		Color8(50,220,40),
		Color8(255,255,255),
		Color8(255,200,0),
		Color8(0,160,80),
		Color8(255,120,0),
		Color8(20,20,20),
		Color8(255,215,0),
		Color8(180,180,180),
		Color8(0,90,180),
		Color8(200,40,40)
	],
	"Linetti Firestorm":[
		Color8(225,220,40),
		Color8(255,255,255),
		Color8(255,80,0),
		Color8(200,160,0),
		Color8(200,20,20),
		Color8(20,20,20),
		Color8(180,180,180),
		Color8(0,90,180),
		Color8(140,0,255),
		Color8(0,70,40)
	],
	"Mir Cars Raptor":[
		Color8(225,20,40),
		Color8(255,255,255),
		Color8(160,160,160),
		Color8(0,40,80),
		Color8(0,0,0),
		Color8(0,90,180),
	],
	# Track Cars
	"Bartoli Track Cruiser":[
		Color8(0,157,192),
		Color8(255,255,255),
		Color8(180,180,180),
		Color8(0,90,160)
	],
	"Mir Cars Athletic C70":[
		Color8(255,80,20),
		Color8(255,255,255),
		Color8(60,60,60),
		Color8(0,90,160),
		Color8(255,215,0),
		Color8(140,0,255),
		Color8(200,40,40),
		Color8(20,20,20)
	],
	"Kronstadt LeMans":[
		Color8(180,184,190),   # Racing Silver (default)
		Color8(20,20,22),   # Black
		Color8(236,236,234),   # White
		Color8(28,48,96),   # Dark Blue
		Color8(150,20,28),   # Red
		Color8(206,170,36)   # Signal Yellow
	],
}

func _ready() -> void:
	load_color()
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

# The roster was rebuilt once. A name can mean another car now ("Zenith Centerback" was the G35,
# today it is the Maxima), so this runs a single time per save and leaves a version file behind.
const ROSTER_VERSION := 2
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
var roster_save_path := "user://roster.json"

func _update_roster() -> void:
	if FileAccess.file_exists(roster_save_path):
		return
	for path: String in [unlocked_save_path, upgrades_save_path, money_save_path]:
		if FileAccess.file_exists(path):
			DirAccess.copy_absolute(path, path + ".old_roster")
	unlocked_cars = _to_new_roster(unlocked_cars)
	upgrades = _to_new_roster(upgrades)
	for car_name: String in unlocked_cars.keys():
		if RETIRED_CARS.has(car_name):
			player_money += RETIRED_CARS[car_name]
			unlocked_cars.erase(car_name)
	initialize_upgrades()
	save_unlocked_cars()
	save_upgrades()
	save_money()
	var file := FileAccess.open(roster_save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version": ROSTER_VERSION}))
		file.close()

func _to_new_roster(data: Dictionary) -> Dictionary:
	var result := {}
	for car_name: String in data:
		result[ROSTER_RENAMES.get(car_name, car_name)] = data[car_name]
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
		if _migrate_renamed(unlocked_cars):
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
	RoadChallengeSave.unlocked.clear()
	RoadChallengeSave.progress.clear()
	RoadChallengeSave.save_progress()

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
		if _migrate_renamed(upgrades):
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
