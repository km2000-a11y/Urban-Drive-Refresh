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
	]
}
var car_scene_paths = {
	"Colossus Titan Max":"res://Cars/hummer_h1.tscn",
	"Colossus Behemoth":"res://Cars/hummer_h2.tscn",
	"Berkshire Mocha":"res://Cars/jaguar_xj8_2006.tscn",
	"Berkshire Siamese":"res://Cars/jaguar_x_type.tscn",
	"Mir Cars Nightwolf":"res://Cars/toyota_land_cruiser_80.tscn",
	"Brutus Mammoth":"res://Cars/chevrolet_trailblazer_ss.tscn",

	"Schroder Atrix Q32":"res://Cars/audi_tt_roadster.tscn",

	"Zenith Horizon":"res://Cars/nissan_350z.tscn",


	"Kestrel Seabird":"res://Cars/lotus_exige_s.tscn",
	"Eisenach Roadstar":"res://Cars/bmw_z8.tscn",
	"Zenith Stingray":"res://Cars/nissan_maxima_2002.tscn",
	"Kestrel Speedster":"res://Cars/morgan_aero_8.tscn",
	"Berkshire Blunt":"res://Cars/jaguar_s_type_r.tscn",
	"Berkshire Mark E":"res://Cars/jaguar_xkr_2008.tscn",
	"Brutus Widowmaker":"res://Cars/shelby_gt500_1967.tscn",
	"Mir Cars Hutch":"res://Cars/chevrolet_chevelle_ss.tscn",
	"Schroder Nomad":"res://Cars/vw_touareg.tscn",
	"Eisenach Bengal":"res://Cars/bmw_130i.tscn",
	"Schroder Prince":"res://Cars/vw_passat_w8.tscn",
	"Sochaux Mistral":"res://Cars/peugeot_607.tscn",
	"Strandberg Slipstream":"res://Cars/saab_95_sportcombi.tscn",
	"Brutus Picador":"res://Cars/ford_mondeo_st220_estate.tscn",
	"Schroder Blitz":"res://Cars/audi_s4_avant_b5.tscn",
	"Eisenach Caracal":"res://Cars/bmw_530d_e61.tscn",
	"Kronstadt Viscount":"res://Cars/mercedes_e500_s211.tscn",
	"Berkshire Carbon":"res://Cars/jaguar_xf_27d.tscn",
	"Kronstadt Kompressor":"res://Cars/mercedes_c230_w202.tscn",
	"Brutus Captain":"res://Cars/lincoln_aviator.tscn",
	"Eisenach Formula":"res://Cars/bmw_m5_e60.tscn",
	"Berkshire Burmese":"res://Cars/jaguar_xj_2010.tscn",
	"Kuro Workhorse":"res://Cars/toyota_tacoma_2006.tscn",
	"Brutus Bodybuilder":"res://Cars/buick_regal_gs_2003.tscn",
	"Strandberg Persian":"res://Cars/volvo_xc90.tscn",
	"Mir Cars Meridian":"res://Cars/lincoln_mkz.tscn",
	"Mir Cars Athletic C70":"res://Cars/pagani_zonda_c12s.tscn",
	"Bartoli Track Cruiser":"res://Cars/maserati_mc12.tscn",
	"Brutus Thunderbolt":"res://Cars/shelby_cobra_concept.tscn",
	"Eisenach Monarch":"res://Cars/bmw_745.tscn",
	"Straeda Volant":"res://Cars/mini_cooper_s_cabrio.tscn",
	"Strandberg Predator":"res://Cars/volvo_850r.tscn",
	"Bartoli Cruiser":"res://Cars/maserati_4200_gt.tscn",
	"Kronstadt Atrocity":"res://Cars/mercedes_ml55.tscn",

	"Berkshire Falcon":"res://Cars/jaguar_xk8_convertible.tscn",
	"Kronstadt Regent":"res://Cars/mercedes_sl500_r129.tscn",
	"Kuro Vault":"res://Cars/lexus_ls400.tscn",
	"Schroder Comet":"res://Cars/porsche_993.tscn",
	"Schroder Rally":"res://Cars/audi_s2.tscn",
	"Kronstadt Crest":"res://Cars/mercedes_slk.tscn",
	"Zenith Diplomat":"res://Cars/infiniti_q45t_1997.tscn",
	"Zenith Centerback":"res://Cars/infiniti_g35_2006.tscn",
	"Bartoli Serpent":"res://Cars/alfa_romeo_gt.tscn",
	"Brutus Matador":"res://Cars/ford_taurus_sho_1993.tscn",
	"Strandberg Pilot":"res://Cars/saab_95.tscn",
	"Berkshire V12-S":"res://Cars/aston_martin_db9.tscn",
	"Berkshire Tempest":"res://Cars/aston_martin_vanquish.tscn",
	"Schroder Habanero":"res://Cars/porsche_cayenne_s.tscn",
	"Brutus Miami":"res://Cars/cadillac_seville_sts.tscn",
	"Kuro Serenity":"res://Cars/lexus_sc400.tscn",
	"Mir Cars Goblin":"res://Cars/lincoln_ls.tscn",


	"Schroder Atrocity":"res://Cars/audi_s6.tscn",
	"Kestrel Battleaxe":"res://Cars/tvr_sagaris.tscn",
	"Linetti Shepherd":"res://Cars/lamborghini_gallardo.tscn",
	"Brutus Venom":"res://Cars/chevrolet_corvette_z06.tscn",
	"Kronstadt Fortress":"res://Cars/mercedes_s600.tscn",
	"Zenith Touring":"res://Cars/infiniti_g35.tscn",

	"Linetti Terror":"res://Cars/lamborghini_murcielago.tscn",
	"Linetti Firestorm":"res://Cars/lamborghini_diablo_roadster.tscn",
	"Kestrel Guillotine":"res://Cars/tvr_tuscan.tscn",
	"Mir Cars Raptor":"res://Cars/saleen_s7.tscn",
	"Kuro Zephyr":"res://Cars/lexus_is350.tscn",
	"Schroder Suppressor":"res://Cars/audi_a4.tscn",
	"Mir Cars Blazer":"res://Cars/mercedes_sl500.tscn",
	"Kestrel Touring":"res://Cars/tvr_cerbera.tscn",
	"Brutus Roadstar":"res://Cars/ford_thunderbird.tscn",
	"Brutus Matador II":"res://Cars/ford_taurus_sho_2011.tscn",
	"Brutus Ambassador":"res://Cars/lincoln_continental.tscn",
	"Kronstadt Baron":"res://Cars/mercedes_s320_cdi_w220.tscn",
	"Schroder Chancellor":"res://Cars/audi_a8_d2.tscn",
	"Strandberg Admiral":"res://Cars/volvo_s80_t6.tscn",
	"Haechi Exodus":"res://Cars/hyundai_genesis_coupe.tscn",
	"Schroder Touring":"res://Cars/porsche_928_gts.tscn",
	"Kronstadt Bogeyman":"res://Cars/mercedes_clk55.tscn",
	"Brutus Fighter":"res://Cars/cadillac_xlr.tscn",
	"Brutus Kudu":"res://Cars/chevrolet_impala_ss.tscn",
	"Mir Cars Pillager":"res://Cars/mercury_marauder.tscn",
	"Brutus Haymaker":"res://Cars/dodge_ram_srt10.tscn",
	"Strandberg Jetstream":"res://Cars/saab_93_viggen.tscn",
	"Berkshire Greyhound":"res://Cars/mg_zt.tscn",
	"Kaze Typhoon":"res://Cars/mazdaspeed_6.tscn",
	"Hoshi Orion":"res://Cars/subaru_legacy_gt.tscn",
	"Strandberg Courier":"res://Cars/volvo_s40_d5.tscn",
	"Schroder Smokescreen":"res://Cars/vw_golf_mk5.tscn",
	"Brutus Sunstrike":"res://Cars/pontiac_solstice_gxp.tscn",
	"Eisenach Lynx":"res://Cars/bmw_635d.tscn",
	"Kaze Sprite":"res://Cars/mazda_mx5_nb.tscn",
	"Kuro Kitsune":"res://Cars/toyota_mr2_sw20.tscn",
	"Eisenach Margay":"res://Cars/bmw_m3_e30.tscn",
	"Tsubasa Raiden":"res://Cars/honda_civic_type_r.tscn"

}
var radar_target_speeds := {
	"suv": 160,
	"compact": 185,
	"track_cars": 280,   # 300 was out of reach for four of the seven without nitro
	"muscle": 200,
	"urban": 200,
	"four_door": 200,
	"body_on_frame": 160,   # the pickup is limited to 177
	"sedans": 195,
	"sport": 210,
	"sport_racing": 250,
	"supercars": 270,
	"special": 230,
	"everyman": 205,
	"sports_roadster": 215,
	"lightweight_scouts": 190,
	"luxury_boat": 200,
	"sports_wagon": 205
}
var car_colors = {

# SUV
"Strandberg Predator":[

	Color8(235,235,235), # Arctic White (default)

	Color8(15,15,15),    # Jet Black

	Color8(185,185,185), # Silver Metallic
	Color8(235,210,95), # 850R Cream Yellow

	Color8(0,35,85),     # Nautic Blue

	Color8(15,45,120),   # Dark Sapphire Blue

	Color8(135,15,15),   # Garnet Red

	Color8(25,90,45)     # Dark Olive Green

],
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

"Schroder Nomad": [
	Color8(178, 180, 182), # Reflex Silver (default)
	Color8(15, 15, 17),    # Black
	Color8(236, 236, 232), # Campanella White
	Color8(95, 98, 100),   # Offroad Grey
	Color8(30, 45, 80),    # Shadow Blue
	Color8(110, 20, 30),   # Wild Cherry Red
	Color8(85, 95, 80)     # Galapagos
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

# COMPACT

"Kuro Zephyr":[
	Color8(74,86,104),    # Blue Onyx (default)
	Color8(16,16,18),     # Obsidian
	Color8(196,198,200),  # Tungsten Pearl
	Color8(116,20,32),    # Matador Red
	Color8(236,236,232),  # Crystal White
	Color8(92,94,98)      # Smoky Granite
],
"Berkshire Siamese":[
	Color8(0,0,0),        # Ebony Black (default)
	Color8(255,255,255),  # Frost White
	Color8(192,192,192),  # Platinum Silver
	Color8(90,90,90),     # Graphite Grey
	Color8(25,35,80),     # Midnight Blue
	Color8(0,66,37),      # British Racing Green
	Color8(110,20,20),    # Burgundy Red
	Color8(145,145,125),  # Champagne Gold
	Color8(90,70,50),     # Mocha Brown
	Color8(135,155,170)   # Ice Blue Metallic
],
"Straeda Volant":[
	Color8(132, 132, 132), # Classic Grey (Default)
	Color8(20, 20, 20),    # Midnight Black
	Color8(245, 245, 245), # Cream White
	Color8(200, 30, 50),   # Chili Red
	Color8(25, 70, 180),   # Electric Blue
	Color8(20, 120, 70),   # British Racing Green
	Color8(255, 200, 0),   # Sunny Yellow
	Color8(255, 160, 200), # Rose Pink
	Color8(190, 150, 90),  # Mocha Brown
	Color8(140, 40, 180)   # Velvet Purple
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

"Eisenach Bengal":[
	Color8(255,255,255),
	Color8(255,99,71),
	Color8(185,155,185),
	Color8(60,60,60),
	Color8(0,0,0),
	Color8(0,90,180),
	Color8(255,200,0)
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

# MUSCLE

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

# URBAN

"Kuro Serenity":[
	Color8(20,40,60),
	Color8(255,255,255),
	Color8(180,180,180),
	Color8(60,60,60),
	Color8(0,0,0),
	Color8(90,70,50)
],
"Zenith Touring":[
	Color8(255,255,255),  # White (default)
	Color8(20,20,20),     # Black
	Color8(192,192,192),  # Silver
	Color8(90,90,90),     # Gunmetal
	Color8(25,35,80),     # Midnight Blue
	Color8(120,20,20),    # Burgundy
	Color8(145,145,125),  # Champagne
	Color8(0,66,37)       # Emerald Green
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

"Zenith Stingray":[
	Color8(255,255,255),   # Pearl White (default)
	Color8(15,15,15),      # Obsidian Black
	Color8(95,95,105),     # Gunmetal Grey
	Color8(125,0,0)        # Deep Burgundy
],


"Berkshire Mark E":[
	Color8(28,58,92),     # Indigo Blue (default)
	Color8(14,15,17),     # Ebony
	Color8(172,176,180),  # Liquid Silver
	Color8(236,236,232),  # Porcelain
	Color8(16,58,42),     # Emerald Green
	Color8(118,16,26),    # Salsa Red
	Color8(84,88,94),     # Lunar Grey
	Color8(156,140,112)   # Winter Gold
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
"Berkshire Mocha":[
	Color8(139,69,19),    # Mocha Brown (default)
	Color8(0,0,0),        # Black
	Color8(255,255,255),  # White
	Color8(192,192,192),  # Silver
	Color8(25,35,80),     # Sapphire Blue
	Color8(110,20,20),    # Burgundy Red
	Color8(0,66,37),      # British Racing Green
	Color8(90,90,90),     # Gunmetal Grey
	Color8(145,145,125),  # Willow Green
	Color8(220,200,170)   # Champagne Gold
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

# EXECUTIVE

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
"Mir Cars Goblin":[
	Color8(20,20,20),     # Black
	Color8(255,255,255),  # White
	Color8(180,180,180),  # Silver
	Color8(60,80,130),    # Executive Blue
	Color8(120,30,30),    # Burgundy Red
	Color8(90,100,80)     # Sage Green
],

"Kuro Vault":[
	Color8(123,3,35),
	Color8(255,255,255),
	Color8(60,60,60),
	Color8(0,70,120),
	Color8(180,180,180),
	Color8(20,40,60)
],

"Bartoli Serpent":[
	Color8(140,14,24),    # Rosso (default)
	Color8(16,16,18),     # Carbon Black
	Color8(170,174,178),  # Techno Grey
	Color8(236,236,230),  # Ice White
	Color8(30,46,84),     # Lightning Blue
	Color8(78,82,88),     # Stromboli Grey
	Color8(44,58,50),     # Boreal Green
	Color8(150,128,100)   # Bronze
],
"Zenith Centerback":[
	Color8(15,15,18),     # Black Obsidian (default)
	Color8(235,232,220),  # Ivory Pearl
	Color8(165,168,172),  # Liquid Platinum
	Color8(70,72,78),     # Diamond Graphite
	Color8(30,40,70),     # Midnight Blue
	Color8(90,25,30)      # Garnet
],

"Brutus Matador":[
	Color8(160,18,24),    # Electric Red (default)
	Color8(15,15,18),     # Black
	Color8(185,188,192),  # Silver
	Color8(235,235,232),  # Oxford White
	Color8(20,58,42),     # Deep Emerald Green
	Color8(35,45,85),     # Twilight Blue
	Color8(110,90,78)     # Mocha Frost
],

"Zenith Diplomat":[
	Color8(0,0,0),        # Black (default)
	Color8(255,255,255),  # White
	Color8(128,128,128),  # Silver
	Color8(25,35,80),     # Midnight Blue
	Color8(80,20,20)      # Burgundy
],

"Mir Cars Meridian":[
	Color8(232,232,226),  # White Platinum (default)
	Color8(14,14,16),     # Black
	Color8(170,174,178),  # Vapor Silver
	Color8(24,30,52),     # Dark Ink Blue
	Color8(150,16,22),    # Vivid Red
	Color8(150,156,136),  # Light Sage
	Color8(88,88,90)      # Tungsten Grey
],
"Strandberg Persian":[
	Color8(74,28,34),     # Ruby Red (default)
	Color8(16,16,18),     # Black Sapphire
	Color8(176,180,182),  # Silver
	Color8(58,64,70),     # Titanium Grey
	Color8(34,52,84),     # Barents Blue
	Color8(236,236,232),  # Ice White
	Color8(150,136,112)   # Ash Gold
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
"Brutus Captain":[
	Color8(150,132,100),  # Light Tundra (default)
	Color8(14,14,16),  # Black
	Color8(232,230,222),  # Ceramic White
	Color8(172,176,180),  # Silver Birch
	Color8(88,24,30),  # Autumn Red
	Color8(34,46,74),  # True Blue
	Color8(78,82,84)   # Dark Shadow Grey
],
"Eisenach Formula":[
	Color8(150,20,30),  # Indianapolis Red (default)
	Color8(16,16,18),  # Carbon Black
	Color8(176,180,184),  # Silverstone
	Color8(238,238,236),  # Alpine White
	Color8(18,52,124),  # Interlagos Blue
	Color8(70,76,82),  # Space Grey
	Color8(128,98,64)   # Sepang Bronze
],
"Kuro Workhorse":[
	Color8(186,38,34),  # Radiant Red (default)
	Color8(16,16,18),  # Black Sand
	Color8(178,182,186),  # Silver Streak
	Color8(238,238,234),  # Super White
	Color8(38,72,122),  # Speedway Blue
	Color8(86,90,84),  # Phantom Grey
	Color8(150,132,98)   # Desert Sand
],
"Brutus Bodybuilder":[
	Color8(34,52,44),  # Dark Spruce (default)
	Color8(16,16,18),  # Black
	Color8(176,180,184),  # Sterling Silver
	Color8(236,234,226),  # Bright White
	Color8(112,24,34),  # Cardinal Red
	Color8(38,56,96),  # Ming Blue
	Color8(164,146,112)   # Cashmere
],
"Berkshire Burmese":[
	Color8(30,44,84),     # Indigo (default)
	Color8(14,14,16),     # Ebony
	Color8(92,96,102),    # Lunar Grey
	Color8(176,178,180),  # Rhodium Silver
	Color8(238,238,234),  # Polaris White
	Color8(96,18,28),     # Claret
	Color8(24,56,42),     # Botanical Green
	Color8(176,160,130)   # Cashmere
],
"Berkshire Carbon":[
	Color8(88,92,98),     # Lunar Grey (default)
	Color8(14,14,16),     # Ebony Black
	Color8(178,180,182),  # Liquid Silver
	Color8(26,38,74),     # Indigo Blue
	Color8(96,16,26),     # Claret
	Color8(236,234,226),  # Porcelain White
	Color8(120,140,152)   # Frost Blue
],
"Strandberg Slipstream":[
	Color8(120,124,128),  # Titan Grey (default)
	Color8(16,16,18),  # Black
	Color8(206,208,208),  # Silver
	Color8(28,40,72),  # Nocturne Blue
	Color8(120,18,26),  # Laser Red
	Color8(200,196,180)  # Parchment Silver
],
"Brutus Picador":[
	Color8(16,52,140),  # Performance Blue (default)
	Color8(150,14,24),  # Infra Red
	Color8(18,18,20),  # Panther Black
	Color8(190,194,198),  # Moondust Silver
	Color8(84,90,96),  # Machine Grey
	Color8(238,238,234)  # Diamond White
],
"Schroder Blitz":[
	Color8(232,190,20),  # Imola Yellow (default)
	Color8(20,48,148),  # Nogaro Blue
	Color8(16,16,18),  # Brilliant Black
	Color8(188,190,192),  # Avus Silver
	Color8(150,16,24),  # Laser Red
	Color8(30,62,48)  # Cactus Green
],
"Eisenach Caracal":[
	Color8(44,58,84),  # Orient Blue (default)
	Color8(18,18,20),  # Black Sapphire
	Color8(176,178,180),  # Titanium Silver
	Color8(82,86,90),  # Titanium Grey
	Color8(236,236,232),  # Alpine White
	Color8(92,34,40)  # Chiaretto Red
],
"Kronstadt Viscount":[
	Color8(172,176,180),  # Brilliant Silver (default)
	Color8(14,14,16),  # Obsidian Black
	Color8(34,44,70),  # Tansanite Blue
	Color8(92,96,98),  # Tectite Grey
	Color8(58,72,66),  # Vanadium Green
	Color8(238,238,234)  # Alabaster White
],
"Sochaux Mistral":[
	Color8(150,152,156),  # Aluminium Grey (default)
	Color8(16,16,18),     # Obsidian Black
	Color8(28,40,72),     # Montebello Blue
	Color8(78,80,84),     # Hurricane Grey
	Color8(120,18,22),    # Lucifer Red
	Color8(236,236,232),  # Banquise White
	Color8(104,96,86)     # Thorium Grey
],
"Schroder Prince": [
	Color8(0, 0, 50),      # Midnight Blue (default)
	Color8(185, 185, 175), # Reflex Silver
	Color8(25, 25, 25),    # Black Magic Pearl
	Color8(40, 65, 105),   # Indigo Blue
	Color8(90, 95, 90),    # Platinum Grey
	Color8(65, 75, 65),    # Dark Forest Green
	Color8(125, 115, 105), # Mocha Beige
	Color8(245, 245, 240)  # Alpine White
],

"Schroder Suppressor":[
	Color8(75,78,71),
	Color8(180,180,180),
	Color8(60,60,60),
	Color8(0,70,120),
	Color8(255,255,255)
],

# SPORT COUPE

"Strandberg Pilot":[

	Color8(0,192,192),    # Turquoise Pearl (default)

	Color8(255,255,255),  # Polar White

	Color8(190,190,190),  # Silver Metallic

	Color8(120,20,20),    # Burgundy Red

	Color8(20,20,20),     # Black Sapphire

	Color8(0,50,110),     # Nautic Blue

	Color8(110,70,140),   # Volvo Purple

	Color8(140,140,160)   # Blue Grey Metallic

],

"Eisenach Roadstar":[
	Color8(199,55,47),     # Crimson Red (default)
	Color8(192,192,192),   # Titanium Silver
	Color8(255,255,255),   # Alpine White
	Color8(15,15,15),      # Sapphire Black
	Color8(25,35,80),      # Monaco Blue
	Color8(0,66,37),       # Oxford Green
	Color8(145,145,125),   # Champagne Beige
	Color8(90,70,50)       # Sepang Bronze
],
"Eisenach Monarch":[
	Color8(0,0,80),        # Orient Blue (default)
	Color8(0,0,0),         # Black
	Color8(255,255,255),   # White
	Color8(192,192,192),   # Titanium Silver
	Color8(80,80,80),      # Graphite
	Color8(120,20,20),     # Burgundy
	Color8(0,66,37),       # Oxford Green
	Color8(145,145,125)    # Champagne
],

"Berkshire V12-S":[
	Color8(46,54,64),
	Color8(255,255,255),
	Color8(80,120,160),
	Color8(160,160,160),
	Color8(0,0,0),
	Color8(120,0,0)
],
"Strandberg Sovereign":[

	Color8(255,255,255), # Ice White (default)

	Color8(20,20,20),    # Black Sapphire

	Color8(190,190,190), # Silver Metallic

	Color8(60,60,60),    # Dark Grey

	Color8(0,40,100),    # Nautic Blue

	Color8(125,80,165),  # Volvo Purple

	Color8(120,20,20),   # Burgundy

	Color8(160,180,200)  # Ice Blue Metallic

],

"Kestrel Touring":[
	Color8(255,54,35),
	Color8(160,40,200),
	Color8(120,255,40),
	Color8(255,90,20),
	Color8(255,255,255),
	Color8(20,20,20),
	Color8(255,215,0),
	Color8(0,90,180),
	Color8(180,180,180),
	Color8(120,0,0)
],

# SPORT RACING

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

"Berkshire Tempest":[
	Color8(192,192,192),
	Color8(255,255,255),
	Color8(0,80,120),
	Color8(160,160,160),
	Color8(0,0,0),
	Color8(120,0,0)
],

"Brutus Venom":[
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
"Kronstadt Regent":[
	Color8(176,180,184),  # Brilliant Silver (default)
	Color8(14,14,16),     # Black
	Color8(146,16,26),    # Imperial Red
	Color8(26,36,66),     # Azurite Blue
	Color8(240,240,236),  # Polar White
	Color8(28,62,52)      # Brilliant Emerald
],
"Berkshire Falcon":[
	Color8(12,52,32),     # British Racing Green (default)
	Color8(185,186,182),  # Platinum Silver
	Color8(18,18,20),     # Ebony
	Color8(28,40,78),     # Sapphire Blue
	Color8(140,20,26),    # Phoenix Red
	Color8(62,64,68),     # Anthracite
	Color8(170,150,112)   # Topaz
],
"Mir Cars Blazer": [
	Color8(15, 15, 15),    # Obsidian Black (default)
	Color8(192, 192, 192), # Brilliant Silver
	Color8(255, 255, 255), # Polar White
	Color8(55, 75, 145),   # Tanzanite Blue
	Color8(20, 65, 35),    # Designo Green
	Color8(120, 20, 20)    # Designo Red
],


# SUPERCARS
"Kestrel Guillotine":[
	Color8(120,0,180),     # Default TVR purple
	Color8(255,255,255),   # Crystal white
	Color8(255,220,40),    # Metallic yellow
	Color8(255,140,0),     # Volcano orange
	Color8(220,0,0),       # Rosso red
	Color8(0,170,255),     # Electric blue
	Color8(0,255,180),     # Chameleon turquoise
	Color8(40,40,40),      # Anthracite
	Color8(255,105,180),   # TVR pink madness
	Color8(180,255,120)    # Lime green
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

"Linetti Terror":[
	Color8(65,66,76),
	Color8(255,255,255),
	Color8(255,200,0),
	Color8(160,160,160),
	Color8(255,120,0),
	Color8(200,20,20),
	Color8(20,20,20),
	Color8(140,0,255),
	Color8(0,90,180),
	Color8(0,70,40)
],

# TRACK

"Bartoli Track Cruiser":[
	Color8(0,157,192),
	Color8(255,255,255),
	Color8(180,180,180),
	Color8(0,90,160)
],

"Brutus Thunderbolt":[
	Color8(255,0,0),
	Color8(255,255,255),
	Color8(60,60,60),
	Color8(0,40,120)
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
"Schroder Habanero":[
	Color8(166,170,174),  # Crystal Silver (default)
	Color8(24,26,30),     # Basalt Black
	Color8(92,96,100),    # Titanium Grey
	Color8(236,236,230),  # Sand White
	Color8(112,20,28),    # Carmon Red
	Color8(34,48,88),     # Lapis Blue
	Color8(150,136,108),  # Prosecco
	Color8(60,68,54)      # Olive Green
],
"Kronstadt Atrocity": [
	Color8(190,192,195),  # Brilliant Silver (default)
	Color8(15,15,17),     # Obsidian Black
	Color8(240,240,236),  # Alabaster White
	Color8(28,40,72),     # Ocean Blue
	Color8(98,100,102),   # Tectite Grey
	Color8(120,14,22),    # Magma Red
	Color8(35,52,44)      # Jade Green
],
"Brutus Mammoth": [
	Color8(18,18,20),      # Black (default)
	Color8(185,188,192),   # Silverstone Metallic
	Color8(130,10,20),     # Red Jewel Tintcoat
	Color8(25,55,120),     # Superior Blue Metallic
	Color8(90,92,96),      # Graystone Metallic
	Color8(240,240,236),   # Summit White
	Color8(30,45,35),      # Dark Green Metallic
	Color8(60,40,30)       # Bordeaux Brown
],
	"Brutus Roadstar":[
		Color8(200,20,25),    # Torch Red (default)
		Color8(80,140,190),   # Thunderbird Blue
		Color8(240,238,230),  # Whisper White
		Color8(15,15,18),     # Evening Black
		Color8(200,200,205),  # Platinum Silver
		Color8(240,200,40),   # Inspiration Yellow
		Color8(100,30,25),    # Mahogany
		Color8(210,195,160)   # Light Sand
	],
	"Brutus Matador II":[
		Color8(20,20,22),     # Tuxedo Black (default)
		Color8(170,172,175),  # Ingot Silver
		Color8(95,98,102),    # Sterling Grey
		Color8(140,15,20),    # Red Candy
		Color8(25,40,80),     # Kona Blue
		Color8(235,235,228),  # White Platinum
		Color8(150,125,95),   # Ginger Ale
		Color8(30,60,55)      # Atlantis Green
	],
	"Brutus Ambassador":[
		Color8(18,18,20),      # Black Clearcoat (default)
		Color8(180,182,186),   # Silver Frost
		Color8(238,238,232),   # Performance White
		Color8(110,20,28),     # Autumn Red
		Color8(205,195,170),   # Light Parchment
		Color8(60,62,66),      # Deep Charcoal
		Color8(20,30,60)       # Midnight Blue
	],
	"Schroder Chancellor":[
		Color8(24,58,50),     # Cactus Green (default)
		Color8(178,182,186),  # Polished Aluminium
		Color8(18,18,20),     # Brilliant Black
		Color8(26,36,72),     # Santorin Blue
		Color8(96,22,34),     # Ruby Red
		Color8(236,236,232)   # Casablanca White
	],
	"Brutus Kudu":[
		Color8(62,12,22),     # Dark Cherry (default)
		Color8(16,16,18),     # Black
		Color8(66,78,74),     # Dark Grey Green
		Color8(168,172,176),  # Silver
		Color8(232,232,228),  # Arctic White
		Color8(26,44,86)      # Deep Blue
	],
	"Mir Cars Pillager":[
		Color8(17,17,19),     # Black (default)
		Color8(30,38,62),     # Dark Blue Pearl
		Color8(78,18,30),     # Dark Toreador Red
		Color8(170,173,177),  # Silver Birch
		Color8(92,95,98),     # Dark Shadow Grey
		Color8(232,232,228)   # Vibrant White
	],
	"Brutus Haymaker":[
		Color8(178,20,24),    # Flame Red (default)
		Color8(16,16,18),     # Black
		Color8(178,181,185),  # Bright Silver
		Color8(236,236,232),  # Bright White
		Color8(226,182,24),   # Solar Yellow
		Color8(30,54,112)     # Electric Blue
	],
	"Schroder Touring":[
		Color8(20,40,34),     # Forest Green (default)
		Color8(16,16,18),     # Black
		Color8(170,173,177),  # Polar Silver
		Color8(104,18,40),    # Amaranth Violet
		Color8(24,36,78),     # Midnight Blue
		Color8(178,20,26)     # Guards Red
	],
	"Kronstadt Bogeyman":[
		Color8(184,187,190),  # Brilliant Silver (default)
		Color8(16,16,18),     # Black
		Color8(30,42,74),     # Quartz Blue
		Color8(120,16,28),    # Magma Red
		Color8(92,95,98),     # Tectite Grey
		Color8(236,236,232)   # Polar White
	],
	"Brutus Fighter":[
		Color8(186,188,190),  # Light Platinum (default)
		Color8(16,16,18),     # Black Raven
		Color8(120,14,26),    # Crimson Pearl
		Color8(70,96,132),    # Xenon Blue
		Color8(150,132,104),  # Bronze Mist
		Color8(74,78,84)      # Thunder Grey
	],
	"Haechi Exodus":[
		Color8(158,24,30),    # Tsukuba Red (default)
		Color8(16,16,18),     # Bathurst Black
		Color8(28,62,140),    # Mirabeau Blue
		Color8(172,175,179),  # Silverstone
		Color8(236,236,232),  # Karussell White
		Color8(206,164,30)    # Lime Rock Gold
	],
	"Strandberg Admiral":[
		Color8(46,66,82),      # Slate Blue (default)
		Color8(18,18,20),      # Black
		Color8(182,186,190),   # Silver
		Color8(196,182,156),   # Ash Gold
		Color8(236,236,232),   # White
		Color8(92,20,34)       # Ruby Red
	],
	"Kronstadt Baron":[
		Color8(18,18,20),      # Obsidian Black (default)
		Color8(172,175,180),   # Brilliant Silver
		Color8(236,236,232),   # Alabaster White
		Color8(92,96,102),     # Tectite Grey
		Color8(25,35,60),      # Black Opal
		Color8(190,180,160),   # Desert Silver
		Color8(100,20,30)      # Almandine Red
	],
	"Strandberg Jetstream":[
		Color8(35,85,165),     # Lightning Blue (default)
		Color8(235,190,20),    # Monte Carlo Yellow
		Color8(15,15,17),      # Black
		Color8(175,178,182),   # Silver
		Color8(95,98,104)      # Steel Grey
	],
	"Berkshire Greyhound":[
		Color8(25,50,120),     # Trophy Blue (default)
		Color8(150,20,25),     # Firestorm Red
		Color8(110,112,116),   # X-Power Grey
		Color8(55,58,62),      # Anthracite
		Color8(15,15,17),      # Black
		Color8(20,60,40),      # Le Mans Green
		Color8(185,188,192)    # Starlight Silver
	],
	"Kaze Typhoon":[
		Color8(30,60,140),     # Winning Blue (default)
		Color8(150,20,25),     # Velocity Red
		Color8(95,98,105),     # Titanium Grey
		Color8(15,15,18),      # Onyx Black
		Color8(235,235,232),   # Pearl White
		Color8(170,172,176)    # Sunlight Silver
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
	"Schroder Smokescreen":[
		Color8(170,172,176),   # Light Silver (default)
		Color8(16,16,18),      # Brilliant Black
		Color8(160,20,26),     # Laser Red
		Color8(28,44,92),      # Santorin Blue
		Color8(225,180,30),    # Imola Yellow
		Color8(236,236,232)    # Casablanca White
	],
	"Strandberg Courier":[
		Color8(170,173,177),   # Silver Metallic (default)
		Color8(20,22,26),      # Black Sapphire
		Color8(140,20,25),     # Passion Red
		Color8(238,238,235),   # Ice White
		Color8(100,102,106),   # Titanium Grey
		Color8(35,50,80)       # Barents Blue
	],
	"Brutus Sunstrike":[
		Color8(160,15,20),     # Liquid Red (default)
		Color8(40,45,60),      # Mysterious
		Color8(175,178,182),   # Cool Silver
		Color8(15,15,15),      # Black
		Color8(95,98,102),     # Sly Gray
		Color8(235,190,20)     # Mean Yellow
	],
	"Eisenach Lynx":[
		Color8(25,40,75),      # Monaco Blue (default)
		Color8(240,240,236),   # Alpine White
		Color8(20,22,26),      # Black Sapphire
		Color8(180,183,186),   # Titanium Silver
		Color8(80,82,88),      # Space Grey
		Color8(150,20,25),     # Vermilion Red
		Color8(130,105,80)     # Mojave
	],
	"Kaze Sprite":[
		Color8(180,15,20),     # Classic Red (default)
		Color8(15,15,15),      # Brilliant Black
		Color8(238,238,234),   # Pure White
		Color8(170,172,176),   # Sunlight Silver
		Color8(15,55,35),      # British Racing Green
		Color8(30,60,130),     # Crystal Blue
		Color8(95,98,102)      # Titanium Gray
	],
	"Eisenach Margay":[
		Color8(196,30,34),    # Henna Red (default)
		Color8(238,238,234),  # Alpine White
		Color8(18,18,20),     # Diamond Black
		Color8(176,180,184),  # Salmon Silver
		Color8(38,58,104),    # Royal Blue
		Color8(236,196,40)    # Dakar Yellow
	],
	"Kuro Kitsune":[
		Color8(185,18,24),     # Super Red (default)
		Color8(15,15,17),      # Black
		Color8(238,238,234),   # Super White
		Color8(150,153,158),   # Sonic Shadow
		Color8(20,62,48),      # Dark Green Mica
		Color8(30,55,120),     # Blue Mica
		Color8(30,130,135)     # Turquoise Mica
	],
	"Tsubasa Raiden":[
		Color8(238,236,228),   # Championship White (default)
		Color8(15,15,18),      # Nighthawk Black
		Color8(170,15,20),     # Milano Red
		Color8(175,178,182),   # Satin Silver
		Color8(20,60,150)      # Vivid Blue
	]
}

func _ready() -> void:
	load_color()
	load_unlocked_cars()
	load_money()
	initialize_upgrades()
	load_upgrades()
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
	"Brutus Viper": "Brutus Widowmaker",
	"Strandberg Colosso": "Schroder Nomad",
	"Brutus Stormbird": "Brutus Roadstar",
	"Zenith Panther": "Brutus Haymaker",      # QX56 dropped; owners get the pickup
	"Brutus Grizzly": "Brutus Haymaker",      # Grand Cherokee dropped before release
	"Brutus Dragster": "Schroder Habanero",  # Grand Prix GXP dropped; owners get the Cayenne
	"Berkshire Carbonblower": "Berkshire Carbon",
	"Berkshire Ocelot": "Berkshire Carbon",   # never sold under that name
	"Kronstadt Vesper": "Kronstadt Regent",   # CLK500 dropped; owners get the SL500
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
