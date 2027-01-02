"""How each car's engine is built, and how its sound is tuned. Keys are the scene names in Cars/.
layout: an entry of LAYOUTS.
size:   how fast the recorded firings are played: below 1 is a bigger, deeper engine
bass / bright: dB below 130 Hz / per octave above 900 Hz
voice:  (Hz, dB) bumps that give the car its own tone
split:  0 = the banks share one exhaust and even out, 1 = two separate exhausts
headers: 0 = equal-length pipes from every cylinder, 1 = short and long ones mixed
loud:   dB; lump: how unevenly it idles; turbo: level of the whistle; whine: dB of supercharger;
air:    how much rushing air comes with each firing (too much is a hair dryer)"""

# The order the cylinders fire in; the degrees the crank turns between one and the next; and
# which cylinders share a bank (or, on a straight engine, a branch of the exhaust manifold).
ODD, HALF = "odd and even", "first and second half"
LAYOUTS = {
    "I4": ("1-3-4-2", [180], [(1, 4), (2, 3)]),
    "H4": ("1-3-2-4", [180], ODD),                                   # boxer
    "H6": ("1-6-2-4-3-5", [120], HALF),                              # boxer
    "I5": ("1-2-4-5-3", [144], [(1, 2, 3), (4, 5)]),
    "I6": ("1-5-3-6-2-4", [120], HALF),
    "V6": ("1-2-3-4-5-6", [120], ODD),                            # 60 degree V
    "V6 Ford": ("1-4-2-5-3-6", [120], HALF),
    "V6 ES9": ("1-6-3-5-2-4", [120], HALF),
    "VR6": ("1-5-3-6-2-4", [120], ODD),                              # 15 degree V under one head
    # Cross-plane cranks: even for the engine, but each bank fires in a gallop.
    "V8 GM": ("1-8-4-3-6-5-7-2", [90], ODD),
    "V8 GM LS": ("1-8-7-2-6-5-4-3", [90], ODD),
    "V8 Ford": ("1-5-4-2-6-3-7-8", [90], HALF),
    "V8 Ford 351": ("1-3-7-2-6-5-4-8", [90], HALF),
    "V8 BMW": ("1-5-4-8-6-3-7-2", [90], HALF),
    "V8 Jaguar": ("1-2-7-3-4-5-6-8", [90], ODD),
    "V8 Mercedes": ("1-5-4-2-6-3-7-8", [90], HALF),
    "V8 Toyota": ("1-8-4-3-6-5-7-2", [90], ODD),
    "V8 Nissan": ("1-8-7-3-6-5-4-2", [90], ODD),
    "V8 Northstar": ("1-2-7-3-4-5-6-8", [90], ODD),
    "V8 Yamaha": ("1-5-4-2-6-3-7-8", [90], HALF),
    "V8 Maserati": ("1-8-6-2-7-3-4-5", [90], HALF),
    "V10": ("1-6-5-10-2-7-3-8-4-9", [72], HALF),                     # split crank pins: even
    "V10 odd": ("1-10-9-4-3-6-5-8-7-2", [90, 54], ODD),              # shared crank pins: uneven
    "V12": ("1-7-5-11-3-9-6-12-2-8-4-10", [60], HALF),
    "V12 M120": ("1-12-5-8-3-10-6-7-2-11-4-9", [60], HALF),
}


def car(layout, size, bass=0, bright=0, voice=(), split=0.5, headers=0.4, loud=0, lump=0.1, turbo=0, whine=0, diesel=False, air=0.3):
    return dict(layout=layout, size=size, bass=bass, bright=bright, voice=voice, split=split, headers=headers, loud=loud, lump=lump, turbo=turbo, whine=whine, diesel=diesel, air=air)


ENGINES = {
    "hummer_h1": car("V8 GM LS", 0.8, 5, -1, ((300, 4),), split=.8, headers=0.7, turbo=.3, diesel=True),
    "hummer_h2": car("V8 GM LS", 0.83, 6, -2, ((240, 4),), split=.5, loud=-1),
    "volvo_xc90": car("V8 Yamaha", 1.02, 2, -1, ((520, 4),), split=.35, loud=-1),
    "toyota_land_cruiser_80": car("I6", 0.93, 4, -1, ((420, 4),), split=.3, turbo=.5, diesel=True),
    "shelby_gt500_1967": car("V8 Ford", 0.84, 7, 0, ((330, 5), (1500, 3)), split=.95, headers=0.6, loud=2, lump=0.35),
    "chevrolet_chevelle_ss": car("V8 GM", 0.76, 9, -1, ((210, 5), (900, 3)), split=1.0, headers=0.8, loud=2, lump=0.45),
    "bmw_m3_e30": car("I4", 1.29, -3, 1, ((950, 6), (2400, 3)), split=.3, headers=0.15, loud=1),
    "audi_s3_8l": car("I4", 1.14, 0, -1, ((700, 5),), split=.35, loud=-1, turbo=.8),
    "audi_tt_roadster": car("VR6", 1.04, 3, 0, ((380, 6), (1100, 4)), split=.8, headers=0.7),
    "saab_93_viggen": car("I4", 1.02, 3, -2, ((480, 6),), split=.5, loud=-1, turbo=1.0),
    "mercedes_c230_w202": car("I4", 1.09, 1, -2, ((820, 3),), split=.2, loud=-2, whine=9),
    "cadillac_seville_sts": car("V8 Northstar", 0.98, 3, -1, ((440, 3), (1000, 3)), split=.4, loud=-1),
    "lexus_ls400": car("V8 Toyota", 0.88, 2, -4, ((280, 2),), split=.15, headers=0.15, loud=-5, lump=0.02),
    "infiniti_q45t_1997": car("V8 Nissan", 0.95, 2, -2, ((650, 4),), split=.25, loud=-3),
    "lincoln_ls": car("V8 Jaguar", 1.05, 1, -1, ((350, 3), (1300, 2)), split=.35, loud=-2),
    "subaru_legacy_gt": car("H4", 0.97, 5, -1, ((260, 5), (780, 3)), split=1.0, headers=1, turbo=.8),
    "saab_95_aero_2003": car("I4", 0.96, 5, -2, ((390, 6), (1050, 3)), split=.5, turbo=1.0),
    "vw_passat_tdi_2003": car("V6 Ford", 1.03, 3, -1, ((560, 5),), split=.45, loud=-1, turbo=.6, diesel=True),
    "nissan_maxima_2002": car("V6", 1.1, 0, 0, ((1000, 5),), split=.4, loud=-1),
    "chevrolet_silverado_ss_2003": car("V8 GM LS", 0.85, 7, -1, ((290, 5), (1150, 3)), split=.7, headers=0.5, loud=1, lump=0.14),
    "peugeot_607": car("V6", 0.94, 3, -2, ((430, 4), (900, 2)), split=.25, loud=-2, turbo=.7, diesel=True),
    "infiniti_g35_2006": car("V6", 1.07, 2, 0, ((820, 5), (1800, 3)), split=.55),
    "pontiac_gto_2006": car("V8 GM LS", 0.87, 6, 0, ((400, 4), (1700, 3)), split=.75, loud=1, lump=0.16),
    "nissan_350z": car("V6", 1.07, 1, 1, ((620, 5), (1500, 6)), split=.7, loud=1),
    "volvo_850r": car("I5", 1.11, 1, 0, ((540, 6), (1250, 4)), split=.9, headers=0.7, turbo=.8),
    "ford_taurus_sho_2011": car("V6 Ford", 0.97, 3, -2, ((500, 4),), split=.35, loud=-1, turbo=.7),
    "lotus_exige_s": car("I4", 1.4, -5, 2, ((1350, 6), (3000, 3)), split=.25, headers=0.2, loud=1, whine=6),
    "lexus_sc400": car("V8 Toyota", 0.98, 2, -2, ((380, 4), (850, 2)), split=.25, loud=-3),
    "morgan_aero_8": car("V8 BMW", 0.98, 4, 1, ((560, 5), (2000, 3)), split=.7, loud=1),
    "jaguar_s_type_r": car("V8 Jaguar", 0.96, 4, -1, ((480, 4),), split=.45, whine=10),
    "porsche_911_targa_1997": car("H6", 1.10, 0, 1, ((520, 5), (1550, 6)), split=.5, headers=0.2, loud=1),
    "jaguar_xfr_2010": car("V8 Jaguar", 0.91, 5, 0, ((430, 5), (1250, 5)), split=.6, headers=0.25, loud=1, whine=7),
    "maserati_4200_gt": car("V8 Maserati", 1.23, 0, 2, ((880, 5), (2200, 5)), split=.45, headers=0.15, loud=1),
    "tvr_sagaris": car("I6", 1.2, 1, 3, ((700, 5), (1900, 6)), split=.45, headers=0.2, loud=2, lump=0.25),
    "vw_golf_mk4": car("I4", 1.13, 1, 0, ((1050, 5),), split=.5, turbo=.7, diesel=True),
    "volvo_740_turbo": car("I4", 0.98, 4, -2, ((430, 6), (1150, 3)), split=.6, headers=0.6, turbo=.8, lump=0.15),
    "ford_contour_svt": car("V6 Ford", 1.14, 0, 1, ((720, 5), (1700, 4)), split=.5),
    "jaguar_x_type": car("V6 Ford", 1.06, 1, -1, ((600, 4), (1250, 2)), split=.35, loud=-1),
    "ford_taurus_sho_1993": car("V6 Ford", 1.10, 1, 1, ((860, 6), (2100, 4)), split=.5, headers=0.2),
    "ford_mustang_gt_2005": car("V8 Ford 351", 0.90, 6, 0, ((330, 5), (1450, 4)), split=.9, headers=0.5, loud=2, lump=0.22),
    "gmc_typhoon": car("V6", 0.90, 6, -1, ((340, 5), (980, 4)), split=.6, headers=0.6, turbo=.9, lump=0.2),
    "dodge_ram_srt10": car("V10 odd", 0.81, 8, -1, ((270, 4), (720, 4)), split=.9, headers=0.6, loud=1),
    "lincoln_continental": car("V8 Ford 351", 0.95, 3, -3, ((380, 3),), split=.3, loud=-3),
    "alfa_romeo_gt": car("V6 Ford", 1.09, 1, 2, ((680, 6), (1850, 5)), split=.6, headers=0.2, loud=1),
    "mercedes_e55_w210": car("V8 Mercedes", 0.91, 6, -1, ((340, 5), (1050, 3)), split=.6),
    "aston_martin_db7": car("I6", 1.11, 2, 0, ((560, 3), (1400, 4)), split=.3, whine=8),
    "bmw_850ci": car("V12", 1.14, 1, -1, ((470, 4), (1350, 3)), split=.25, headers=0.15),
    "mercedes_cl600": car("V12 M120", 1.06, 4, -2, ((420, 4),), split=.2, headers=0.15, loud=-1, turbo=.5),
    "porsche_911_turbo_996": car("H6", 1.03, 3, 0, ((430, 5), (1350, 4)), split=.5, headers=0.25, loud=1, turbo=.9),
    "bmw_m5_e60": car("V10", 1.30, 0, 1, ((700, 5), (1900, 5)), split=.55, headers=0.1, loud=1),
    "mercedes_sl65_black": car("V12 M120", 1.0, 6, 0, ((350, 5), (1150, 4)), split=.45, headers=0.25, loud=2, turbo=.7),
    # Police
    "police_caprice": car("V8 GM", 0.86, 5, -1, ((330, 4),), split=.6),
    "police_crown_victoria": car("V8 Ford 351", 0.93, 4, -1, ((450, 4),), split=.55),
    "police_impala": car("V6", 0.99, 2, -1, ((640, 4),), split=.5),
    "police_lada_2107": car("I4", 1.11, -2, 1, ((1200, 5),), split=.5, headers=0.8),
    "police_lancer": car("I4", 1.15, 0, 0, ((850, 4),), split=.35),
    "police_octavia": car("I4", 1.11, 1, -1, ((680, 5),), split=.35),
    "police_peugeot_406": car("V6 ES9", 1.11, 0, 0, ((900, 4),), split=.35),
    "police_volvo_s60": car("I5", 1.07, 1, -1, ((560, 6),), split=.85),
}
