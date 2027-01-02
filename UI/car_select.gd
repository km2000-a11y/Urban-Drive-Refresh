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
	# 4x4 SUV
	"Colossus Titan Max": 50000,
	"Colossus Behemoth": 0,
	"Strandberg Haymaker": 88000,
	"Mir Cars Nightwolf": 25000,
	"Schroder Adventurer": 62000,
	# Classic
	"Brutus Widowmaker": 40000,
	"Mir Cars Hutch": 55000,
	"Eisenach Margay": 52000,
	"Berkshire Classico": 78000,
	# Compact Cars
	"Schroder Compaque": 36000,
	"Schroder Atrix Q32": 55000,
	"Strandberg Fastback": 40000,
	"Kronstadt Kompressor": 34000,
	"Schroder Compaque Turbodiesel": 26000,
	# Executive Cars
	"Brutus Miami": 75000,
	"Kuro Vault": 85000,
	"Zenith Diplomat": 89600,
	"Brutus Hustler": 60000,
	"Hoshi Orion": 62000,
	"Strandberg Aero": 56000,
	# Everyman Performance Cars
	"Schroder 4Terrain": 44000,
	"Zenith Centerback": 58000,
	"Brutus Haymaker": 78000,
	"Sochaux Mistral": 52000,
	# Urban Performance
	"Zenith Trumpet": 68000,
	"Mir Cars Sunstrike": 88000,
	"Zenith Horizon": 65000,
	"Strandberg Brick": 48000,
	"Brutus Pillager": 120000,
	"Brutus Coupe": 62000,
	# Sport Coupe
	"Eisenach Lynx": 92000,
	"Kestrel Seabird": 125000,
	"Kuro Serenity": 140000,
	"Kestrel Speedster": 135000,
	"Berkshire Blunt": 155000,
	"Schroder Comet": 92000,
	# Sport Racing
	"Berkshire Blunt II": 172000,
	"Berkshire L6-S": 160000,
	"Bartoli Cruiser": 175000,
	"Kestrel Battleaxe": 275000,
	"Brutus Swinger": 98000,
	"Kronstadt Suits": 150000,
	# Supercars
	"Brutus R-1Z": 330000,
	"Linetti Shepherd": 300000,
	"Linetti Firestorm": 360000,
	"Mir Cars Raptor": 410000,
	# Track Cars
	"Bartoli Track Cruiser": 600000,
	"Mir Cars Athletic C70": 700000,
	"Kronstadt LeMans": 650000,
}
var car_sell_prices := {
	# 4x4 SUV
	"Colossus Titan Max": 37500,
	"Colossus Behemoth": 0,
	"Strandberg Haymaker": 66000,
	"Mir Cars Nightwolf": 18750,
	"Schroder Adventurer": 46500,
	# Classic
	"Brutus Widowmaker": 30000,
	"Mir Cars Hutch": 41250,
	"Eisenach Margay": 39000,
	"Berkshire Classico": 58500,
	# Compact Cars
	"Schroder Compaque": 27000,
	"Schroder Atrix Q32": 41250,
	"Strandberg Fastback": 30000,
	"Kronstadt Kompressor": 25500,
	"Schroder Compaque Turbodiesel": 19500,
	# Executive Cars
	"Brutus Miami": 56250,
	"Kuro Vault": 63750,
	"Zenith Diplomat": 67200,
	"Brutus Hustler": 45000,
	"Hoshi Orion": 46500,
	"Strandberg Aero": 42000,
	# Everyman Performance Cars
	"Schroder 4Terrain": 33000,
	"Zenith Centerback": 43500,
	"Brutus Haymaker": 58500,
	"Sochaux Mistral": 39000,
	# Urban Performance
	"Zenith Trumpet": 51000,
	"Mir Cars Sunstrike": 66000,
	"Zenith Horizon": 48750,
	"Strandberg Brick": 36000,
	"Brutus Pillager": 90000,
	"Brutus Coupe": 46500,
	# Sport Coupe
	"Eisenach Lynx": 69000,
	"Kestrel Seabird": 93750,
	"Kuro Serenity": 105000,
	"Kestrel Speedster": 101250,
	"Berkshire Blunt": 116250,
	"Schroder Comet": 69000,
	# Sport Racing
	"Berkshire Blunt II": 129000,
	"Berkshire L6-S": 120000,
	"Bartoli Cruiser": 131250,
	"Kestrel Battleaxe": 206250,
	"Brutus Swinger": 73500,
	"Kronstadt Suits": 112500,
	# Supercars
	"Brutus R-1Z": 247500,
	"Linetti Shepherd": 225000,
	"Linetti Firestorm": 270000,
	"Mir Cars Raptor": 307500,
	# Track Cars
	"Bartoli Track Cruiser": 450000,
	"Mir Cars Athletic C70": 525000,
	"Kronstadt LeMans": 487500,
}


# 3D Preview
@onready var preview_holder: Node3D = $SubViewportContainer/SubViewport/CarPreview/CarHolder
var preview_car: Node3D = null
var rotation_speed := 1.0

# -------------------------
# COLOR DATA
# -------------------------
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
		Color8(235,210,95), # 850R Cream Yelloweam Beige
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

# -------------------------
# CAR LISTS
# -------------------------

var suv_list = [
	"Colossus Titan Max",
	"Colossus Behemoth",
	"Strandberg Haymaker",
	"Mir Cars Nightwolf",
	"Schroder Adventurer"
]

var muscle_list = [
	"Brutus Widowmaker",
	"Mir Cars Hutch",
	"Eisenach Margay",
	"Berkshire Classico"
]

var compact_list = [
	"Schroder Compaque",
	"Schroder Atrix Q32",
	"Strandberg Fastback",
	"Kronstadt Kompressor",
	"Schroder Compaque Turbodiesel"
]

var sedans_list = [
	"Brutus Miami",
	"Kuro Vault",
	"Zenith Diplomat",
	"Brutus Hustler",
	"Hoshi Orion",
	"Strandberg Aero"
]

var everyman_list = [
	"Schroder 4Terrain",
	"Zenith Centerback",
	"Brutus Haymaker",
	"Sochaux Mistral"
]

var urban_list = [
	"Zenith Trumpet",
	"Mir Cars Sunstrike",
	"Zenith Horizon",
	"Strandberg Brick",
	"Brutus Pillager",
	"Brutus Coupe"
]

var sport_list = [
	"Eisenach Lynx",
	"Kestrel Seabird",
	"Kuro Serenity",
	"Kestrel Speedster",
	"Berkshire Blunt",
	"Schroder Comet"
]

var sport_racing_list = [
	"Berkshire Blunt II",
	"Berkshire L6-S",
	"Bartoli Cruiser",
	"Kestrel Battleaxe",
	"Brutus Swinger",
	"Kronstadt Suits"
]

var supercars_list = [
	"Brutus R-1Z",
	"Linetti Shepherd",
	"Linetti Firestorm",
	"Mir Cars Raptor"
]

var track_cars_list = [
	"Bartoli Track Cruiser",
	"Mir Cars Athletic C70",
	"Kronstadt LeMans"
]


# -------------------------
# CAR STATS (PP omitted)
# -------------------------
var suv = {
	"Colossus Titan Max":[
		"", "Country: USA", "HP: 195", "WEIGHT: 3500 KG",
		"0-100 KM/H: 15.0s", "TOP SPEED: 180 KM/H",
		"ENGINE: V8 6.5L DIESEL", "ASPIRATION: Turbo", "TORQUE: 583 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Colossus Behemoth":[
		"", "Country: USA", "HP: 316", "WEIGHT: 2900 KG",
		"0-100 KM/H: 10.2s", "TOP SPEED: 198 KM/H",
		"ENGINE: V8 6.0L", "ASPIRATION: NA", "TORQUE: 488 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Strandberg Haymaker":[
		"", "Country: Sweden", "HP: 315", "WEIGHT: 2180 KG",
		"0-100 KM/H: 6.9s", "TOP SPEED: 235 KM/H",
		"ENGINE: V8 4.4L", "ASPIRATION: NA", "TORQUE: 440 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Mir Cars Nightwolf":[
		"", "Country: UAE", "HP: 168", "WEIGHT: 2220 KG",
		"0-100 KM/H: 11.4s", "TOP SPEED: 190 KM/H",
		"ENGINE: L6 4.2L DIESEL", "ASPIRATION: Turbo", "TORQUE: 380 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Schroder Adventurer":[
		"", "Country: Germany", "HP: 313", "WEIGHT: 2550 KG",
		"0-100 KM/H: 8.0s", "TOP SPEED: 216 KM/H",
		"ENGINE: V10 5.0L DIESEL", "ASPIRATION: Twin-Turbo", "TORQUE: 750 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	]
}

var muscle = {
	"Brutus Widowmaker":[
		"", "Country: USA", "HP: 355", "WEIGHT: 1650 KG",
		"0-100 KM/H: 5.8s", "TOP SPEED: 216 KM/H",
		"ENGINE: V8 7.0L", "ASPIRATION: NA", "TORQUE: 540 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Mir Cars Hutch":[
		"", "Country: UAE", "HP: 372", "WEIGHT: 1780 KG",
		"0-100 KM/H: 5.6s", "TOP SPEED: 221 KM/H",
		"ENGINE: V8 7.4L", "ASPIRATION: NA", "TORQUE: 560 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Eisenach Margay":[
		"", "Country: Germany", "HP: 200", "WEIGHT: 1165 KG",
		"0-100 KM/H: 6.7s", "TOP SPEED: 235 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: NA", "TORQUE: 240 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Berkshire Classico":[
		"", "Country: UK", "HP: 272", "WEIGHT: 1520 KG",
		"0-100 KM/H: 6.8s", "TOP SPEED: 235 KM/H",
		"ENGINE: V12 5.3L", "ASPIRATION: NA", "TORQUE: 412 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	]
}

var compact = {
	"Schroder Compaque":[
		"", "Country: Germany", "HP: 207", "WEIGHT: 1375 KG",
		"0-100 KM/H: 6.9s", "TOP SPEED: 238 KM/H",
		"ENGINE: L4 1.8L", "ASPIRATION: Turbo", "TORQUE: 270 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Schroder Atrix Q32":[
		"", "Country: Germany", "HP: 247", "WEIGHT: 1470 KG",
		"0-100 KM/H: 6.4s", "TOP SPEED: 250 KM/H",
		"ENGINE: V6 3.2L", "ASPIRATION: NA", "TORQUE: 320 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Strandberg Fastback":[
		"", "Country: Sweden", "HP: 230", "WEIGHT: 1435 KG",
		"0-100 KM/H: 6.8s", "TOP SPEED: 250 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: Turbo", "TORQUE: 350 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Kronstadt Kompressor":[
		"", "Country: Germany", "HP: 193", "WEIGHT: 1390 KG",
		"0-100 KM/H: 7.3s", "TOP SPEED: 239 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: Supercharged", "TORQUE: 280 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Schroder Compaque Turbodiesel":[
		"", "Country: Germany", "HP: 150", "WEIGHT: 1300 KG",
		"0-100 KM/H: 8.6s", "TOP SPEED: 216 KM/H",
		"ENGINE: L4 1.9L DIESEL", "ASPIRATION: Turbo", "TORQUE: 320 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	]
}

var sedans = {
	"Brutus Miami":[
		"", "Country: USA", "HP: 300", "WEIGHT: 1810 KG",
		"0-100 KM/H: 6.2s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 4.6L", "ASPIRATION: NA", "TORQUE: 400 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Kuro Vault":[
		"", "Country: Japan", "HP: 290", "WEIGHT: 1760 KG",
		"0-100 KM/H: 6.1s", "TOP SPEED: 256 KM/H",
		"ENGINE: V8 4.0L", "ASPIRATION: NA", "TORQUE: 410 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Zenith Diplomat":[
		"", "Country: Japan", "HP: 278", "WEIGHT: 1840 KG",
		"0-100 KM/H: 6.7s", "TOP SPEED: 240 KM/H",
		"ENGINE: V8 4.1L", "ASPIRATION: NA", "TORQUE: 400 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Brutus Hustler":[
		"", "Country: USA", "HP: 280", "WEIGHT: 1711 KG",
		"0-100 KM/H: 6.6s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 3.9L", "ASPIRATION: NA", "TORQUE: 388 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Hoshi Orion":[
		"", "Country: Japan", "HP: 276", "WEIGHT: 1430 KG",
		"0-100 KM/H: 5.9s", "TOP SPEED: 240 KM/H",
		"ENGINE: H4 2.0L", "ASPIRATION: Turbo", "TORQUE: 343 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Strandberg Aero":[
		"", "Country: Sweden", "HP: 250", "WEIGHT: 1560 KG",
		"0-100 KM/H: 6.9s", "TOP SPEED: 250 KM/H",
		"ENGINE: L4 2.3L", "ASPIRATION: Turbo", "TORQUE: 350 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	]
}

var everyman = {
	"Schroder 4Terrain":[
		"", "Country: Germany", "HP: 180", "WEIGHT: 1625 KG",
		"0-100 KM/H: 8.6s", "TOP SPEED: 223 KM/H",
		"ENGINE: V6 2.5L DIESEL", "ASPIRATION: Turbo", "TORQUE: 370 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Zenith Centerback":[
		"", "Country: Japan", "HP: 265", "WEIGHT: 1475 KG",
		"0-100 KM/H: 5.9s", "TOP SPEED: 253 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: NA", "TORQUE: 340 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Brutus Haymaker":[
		"", "Country: USA", "HP: 345", "WEIGHT: 2390 KG",
		"0-100 KM/H: 6.6s", "TOP SPEED: 195 KM/H",
		"ENGINE: V8 6.0L", "ASPIRATION: NA", "TORQUE: 515 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Sochaux Mistral":[
		"", "Country: France", "HP: 204", "WEIGHT: 1795 KG",
		"0-100 KM/H: 8.7s", "TOP SPEED: 230 KM/H",
		"ENGINE: V6 2.7L DIESEL", "ASPIRATION: Twin-Turbo", "TORQUE: 440 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	]
}

var urban_racers = {
	"Zenith Trumpet":[
		"", "Country: Japan", "HP: 260", "WEIGHT: 1540 KG",
		"0-100 KM/H: 6.3s", "TOP SPEED: 240 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: NA", "TORQUE: 353 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Mir Cars Sunstrike":[
		"", "Country: UAE", "HP: 400", "WEIGHT: 1690 KG",
		"0-100 KM/H: 5.0s", "TOP SPEED: 255 KM/H",
		"ENGINE: V8 6.0L", "ASPIRATION: NA", "TORQUE: 542 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Zenith Horizon":[
		"", "Country: Japan", "HP: 287", "WEIGHT: 1460 KG",
		"0-100 KM/H: 6.4s", "TOP SPEED: 250 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: NA", "TORQUE: 340 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Strandberg Brick":[
		"", "Country: Sweden", "HP: 250", "WEIGHT: 1540 KG",
		"0-100 KM/H: 6.7s", "TOP SPEED: 254 KM/H",
		"ENGINE: L5 2.3L", "ASPIRATION: Turbo", "TORQUE: 350 NM",
		"TRANSMISSION: FRONT-WHEEL DRIVE"
	],
	"Brutus Pillager":[
		"", "Country: USA", "HP: 365", "WEIGHT: 1980 KG",
		"0-100 KM/H: 5.6s", "TOP SPEED: 250 KM/H",
		"ENGINE: V6 3.5L", "ASPIRATION: Twin-Turbo", "TORQUE: 475 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Brutus Coupe":[
		"", "Country: USA", "HP: 260", "WEIGHT: 1500 KG",
		"0-100 KM/H: 5.9s", "TOP SPEED: 232 KM/H",
		"ENGINE: V8 4.6L", "ASPIRATION: NA", "TORQUE: 410 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	]
}

var sport = {
	"Eisenach Lynx":[
		"", "Country: Germany", "HP: 286", "WEIGHT: 1725 KG",
		"0-100 KM/H: 6.3s", "TOP SPEED: 250 KM/H",
		"ENGINE: L6 3.0L DIESEL", "ASPIRATION: Twin-Turbo", "TORQUE: 580 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kestrel Seabird":[
		"", "Country: UK", "HP: 192", "WEIGHT: 875 KG",
		"0-100 KM/H: 5.2s", "TOP SPEED: 246 KM/H",
		"ENGINE: L4 1.8L", "ASPIRATION: NA", "TORQUE: 181 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kuro Serenity":[
		"", "Country: Japan", "HP: 290", "WEIGHT: 1640 KG",
		"0-100 KM/H: 6.4s", "TOP SPEED: 253 KM/H",
		"ENGINE: V8 4.0L", "ASPIRATION: NA", "TORQUE: 407 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kestrel Speedster":[
		"", "Country: UK", "HP: 286", "WEIGHT: 1145 KG",
		"0-100 KM/H: 5.0s", "TOP SPEED: 257 KM/H",
		"ENGINE: V8 4.4L", "ASPIRATION: NA", "TORQUE: 440 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Berkshire Blunt":[
		"", "Country: UK", "HP: 406", "WEIGHT: 1785 KG",
		"0-100 KM/H: 5.3s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 4.2L", "ASPIRATION: Supercharged", "TORQUE: 553 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Schroder Comet":[
		"", "Country: Germany", "HP: 285", "WEIGHT: 1400 KG",
		"0-100 KM/H: 5.5s", "TOP SPEED: 267 KM/H",
		"ENGINE: H6 3.6L", "ASPIRATION: NA", "TORQUE: 340 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	]
}

var sport_racing = {
	"Berkshire Blunt II":[
		"", "Country: UK", "HP: 503", "WEIGHT: 1891 KG",
		"0-100 KM/H: 4.9s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 5.0L", "ASPIRATION: Supercharged", "TORQUE: 625 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Berkshire L6-S":[
		"", "Country: UK", "HP: 335", "WEIGHT: 1700 KG",
		"0-100 KM/H: 5.8s", "TOP SPEED: 266 KM/H",
		"ENGINE: L6 3.2L", "ASPIRATION: Supercharged", "TORQUE: 490 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Bartoli Cruiser":[
		"", "Country: Italy", "HP: 385", "WEIGHT: 1720 KG",
		"0-100 KM/H: 5.3s", "TOP SPEED: 283 KM/H",
		"ENGINE: V8 4.2L", "ASPIRATION: NA", "TORQUE: 451 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kestrel Battleaxe":[
		"", "Country: UK", "HP: 406", "WEIGHT: 1078 KG",
		"0-100 KM/H: 3.9s", "TOP SPEED: 293 KM/H",
		"ENGINE: L6 4.0L", "ASPIRATION: NA", "TORQUE: 475 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Brutus Swinger":[
		"", "Country: USA", "HP: 310", "WEIGHT: 1530 KG",
		"0-100 KM/H: 5.5s", "TOP SPEED: 255 KM/H",
		"ENGINE: V8 5.7L", "ASPIRATION: NA", "TORQUE: 460 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kronstadt Suits":[
		"", "Country: Germany", "HP: 469", "WEIGHT: 1835 KG",
		"0-100 KM/H: 4.7s", "TOP SPEED: 250 KM/H",
		"ENGINE: V8 5.4L", "ASPIRATION: Supercharged", "TORQUE: 700 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	]
}

var supercars = {
	"Brutus R-1Z":[
		"", "Country: USA", "HP: 638", "WEIGHT: 1512 KG",
		"0-100 KM/H: 3.5s", "TOP SPEED: 330 KM/H",
		"ENGINE: V8 6.2L", "ASPIRATION: Supercharged", "TORQUE: 819 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Linetti Shepherd":[
		"", "Country: Italy", "HP: 500", "WEIGHT: 1430 KG",
		"0-100 KM/H: 4.2s", "TOP SPEED: 305 KM/H",
		"ENGINE: V10 5.0L", "ASPIRATION: NA", "TORQUE: 510 NM",
		"TRANSMISSION: FOUR-WHEEL DRIVE"
	],
	"Linetti Firestorm":[
		"", "Country: Italy", "HP: 493", "WEIGHT: 1625 KG",
		"0-100 KM/H: 4.2s", "TOP SPEED: 328 KM/H",
		"ENGINE: V12 5.7L", "ASPIRATION: NA", "TORQUE: 580 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Mir Cars Raptor":[
		"", "Country: USA", "HP: 532", "WEIGHT: 1378 KG",
		"0-100 KM/H: 3.8s", "TOP SPEED: 327 KM/H",
		"ENGINE: V8 7.0L", "ASPIRATION: NA", "TORQUE: 700 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	]
}

var track_cars = {
	"Bartoli Track Cruiser":[
		"", "Country: Italy", "HP: 621", "WEIGHT: 1335 KG",
		"0-100 KM/H: 3.4s", "TOP SPEED: 335 KM/H",
		"ENGINE: V12 6.0L", "ASPIRATION: NA", "TORQUE: 652 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Mir Cars Athletic C70":[
		"", "Country: UAE", "HP: 655", "WEIGHT: 1378 KG",
		"0-100 KM/H: 3.65s", "TOP SPEED: 342 KM/H",
		"ENGINE: V12 7.5L", "ASPIRATION: NA", "TORQUE: 650 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	],
	"Kronstadt LeMans":[
		"", "Country: Germany", "HP: 604", "WEIGHT: 1440 KG",
		"0-100 KM/H: 3.8s", "TOP SPEED: 320 KM/H",
		"ENGINE: V12 6.9L", "ASPIRATION: NA", "TORQUE: 775 NM",
		"TRANSMISSION: REAR-WHEEL DRIVE"
	]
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
	if suv.has(name):
		return suv[name]
	if compact.has(name):
		return compact[name]
	if muscle.has(name):
		return muscle[name]
	if urban_racers.has(name):
		return urban_racers[name]
	if sedans.has(name):
		return sedans[name]
	if everyman.has(name):
		return everyman[name]
	if sport.has(name):
		return sport[name]
	if sport_racing.has(name):
		return sport_racing[name]
	if supercars.has(name):
		return supercars[name]
	if track_cars.has(name):
		return track_cars[name]

	return []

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
		var sale_price: int = car_sell_prices.get(name, 0)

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

func _on_4x4suv_pressed():
	
	car_class = "suv"

	var list = _get_filtered_list(suv_list)
	car_index = 0

	if list.is_empty():
		return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()
func _on_compact_cars_pressed():
	car_class = "compact"

	var list = _get_filtered_list(compact_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()

func _on_muscle_cars_pressed():
	car_class = "muscle"

	var list = _get_filtered_list(muscle_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()
func _on_urban_racers_pressed():
	car_class = "urban"

	var list = _get_filtered_list(urban_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()

func _on_sedans_pressed():
	car_class = "sedans"

	var list = _get_filtered_list(sedans_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()

func _on_everyman_pressed():
	car_class = "everyman"

	var list = _get_filtered_list(everyman_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()

func _on_sport_coupe_pressed():
	car_class = "sport"

	var list = _get_filtered_list(sport_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()

func _on_supercars_pressed():
	car_class = "supercars"

	var list = _get_filtered_list(supercars_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()
func _on_sport_racing_pressed():
	car_class = "sport_racing"

	var list = _get_filtered_list(sport_racing_list)
	car_index = 0
	if list.is_empty(): return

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
		var sale_price: int = car_sell_prices.get(car_name, 0)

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
func _on_track_cars_pressed():
	car_class = "track_cars"

	var list = _get_filtered_list(track_cars_list)
	car_index = 0
	if list.is_empty(): return

	car_name = list[car_index]
	update_car_ui(get_base_stats_for(car_name), car_name)
	load_preview_car(car_scene_paths[car_name])
	_reset_color()


func _update_class_locks():
	# Free Race and Road Challenge share unlocks
	RoadChallengeSave.load_progress()
	if GameMode.game_mode == "Road Challenge":
		await get_tree().process_frame
		$Control/ClassList/SUV.disabled = false
		$Control/ClassList/MuscleCars.disabled = not RoadChallengeSave.unlocked["muscle"]
		$Control/ClassList/CompactCars.disabled = not RoadChallengeSave.unlocked["compact"]
		$Control/ClassList/Sedans.disabled = not RoadChallengeSave.unlocked["sedans"]
		$Control/ClassList/Everyman.disabled = not RoadChallengeSave.unlocked["everyman"]
		$Control/ClassList/UrbanRacers.disabled = not RoadChallengeSave.unlocked["urban"]
		$Control/ClassList/SportCoupe.disabled = not RoadChallengeSave.unlocked["sport"]
		$Control/ClassList/SportRacing.disabled = not RoadChallengeSave.unlocked["sport_racing"]
		$Control/ClassList/Supercars.disabled = not RoadChallengeSave.unlocked["supercars"]
		$Control/ClassList/TrackCars.disabled = not RoadChallengeSave.unlocked["track_cars"]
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
	match class_id:
		"suv":
			return suv_list
		"compact":
			return compact_list
		"muscle":
			return muscle_list
		"urban":
			return urban_list
		"sedans":
			return sedans_list
		"everyman":
			return everyman_list
		"sport":
			return sport_list
		"sport_racing":
			return sport_racing_list
		"supercars":
			return supercars_list
		"track_cars":
			return track_cars_list
		_:
			return []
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
	"suv": "SUV", "muscle": "MuscleCars", "compact": "CompactCars", "sedans": "Sedans", "everyman": "Everyman", "urban": "UrbanRacers",
	"sport": "SportCoupe", "sport_racing": "SportRacing", "supercars": "Supercars", "track_cars": "TrackCars",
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
	classes.add_theme_constant_override("separation", 1)
	_set_rect.call_deferred(classes, Kit.MARGIN, 100, 272, 528)   # once the buttons have their new width
	for b: Button in classes.get_children():
		b.clip_text = true
		b.text = b.text.strip_edges()
		Kit.style_button(b, 17, false, 4)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(272, 30)
		b.pressed.connect(_mark_class.bind(b))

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
		"Strandberg Haymaker",
		"Brutus Widowmaker",
		"Mir Cars Hutch",
		"Eisenach Margay",
		"Berkshire Classico",
		"Schroder Compaque",
		"Schroder Atrix Q32",
		"Strandberg Fastback",
		"Kronstadt Kompressor",
		"Schroder Compaque Turbodiesel",
		"Hoshi Orion",
		"Strandberg Aero",
		"Schroder 4Terrain",
		"Brutus Haymaker",
		"Sochaux Mistral",
		"Zenith Trumpet",
		"Mir Cars Sunstrike",
		"Zenith Horizon",
		"Strandberg Brick",
		"Brutus Pillager",
		"Brutus Coupe",
		"Eisenach Lynx",
		"Kestrel Speedster",
		"Berkshire Blunt",
		"Schroder Comet",
		"Berkshire Blunt II",
		"Brutus Swinger",
		"Kronstadt Suits"
	]
