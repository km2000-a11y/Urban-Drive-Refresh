"""What each car's engine is. Keys are the scene names in Cars/; values override synth.DEFAULT.
turbo: how loud the whistle is, blow: the valve that dumps the boost when you lift (or flutter),
pops: how readily the exhaust crackles on a lifted throttle."""
V8 = dict(layout="V8")
ENGINES = {
    # 4x4 SUV
    "hummer_h1": dict(layout="V8", litres=6.5, diesel=0.75, bright=900, rasp=.1, pipe=3.6, split=.6, headers=.16, valves=.10, intake=.15, lump=.08, body=70, turbo=.35, blow=0),
    "hummer_h2": dict(layout="V8", litres=6.0, bright=1100, rasp=.15, split=.45, headers=.14, pipe=3.8, body=75, lump=.06),
    "volvo_xc90": dict(layout="V8", litres=4.4, bright=1500, rasp=.25, split=.25, headers=.08, pipe=3.4, body=105, intake=.45, trumpet=820),
    "toyota_land_cruiser_80": dict(layout="I6", litres=4.2, diesel=0.85, bright=900, rasp=.08, headers=.12, pipe=3.6, valves=.12, body=75, turbo=.55, blow=0),
    "vw_touareg": dict(layout="V10", litres=4.9, diesel=0.55, bright=1000, rasp=.12, headers=.10, pipe=3.4, body=80, turbo=.6, blow=0),
    # Classic
    "shelby_gt500_1967": dict(layout="V8", litres=7.0, bright=2000, slope=1.4, rasp=.55, split=.95, headers=.14, pipe=2.9, ring=.55, lump=.26, body=80, valves=.11, intake=.4, plenum=210, pops=.5),
    "chevrolet_chevelle_ss": dict(layout="V8", litres=7.4, bright=1700, slope=1.5, rasp=.5, split=1.0, headers=.18, pipe=3.2, ring=.55, lump=.32, body=70, valves=.10, intake=.4, plenum=190, pops=.4),
    "bmw_m3_e30": dict(layout="I4", litres=2.3, bright=2600, slope=1.3, rasp=.6, headers=.03, pipe=2.9, ring=.5, lump=.10, body=130, intake=.95, plenum=330, trumpet=1050, valves=.12, hiss=.16, pops=.35),
    "jaguar_e_type_v12": dict(layout="V12", litres=5.3, bright=1300, rasp=.15, split=.35, headers=.05, pipe=3.3, body=110, intake=.3, valves=.05, lump=.02),
    # Compact Cars
    "audi_s3_8l": dict(layout="I4", litres=1.8, bright=1500, rasp=.25, headers=.08, pipe=3.1, body=125, intake=.3, turbo=.75, blow=.7, pops=.1),
    "audi_tt_roadster": dict(layout="VR6", litres=3.2, bright=1900, rasp=.45, split=.5, headers=.10, pipe=3.0, ring=.55, body=120, intake=.7, plenum=240, trumpet=760, pops=.35),
    "saab_93_viggen": dict(layout="I4", litres=2.3, bright=1400, rasp=.28, headers=.10, pipe=3.2, ring=.5, body=105, intake=.25, turbo=1.0, blow=.8, pops=.1),
    "mercedes_c230_w202": dict(layout="I4", litres=2.3, bright=1200, rasp=.15, headers=.08, pipe=3.3, body=115, intake=.25, valves=.08, blower=((7.2, .28),)),
    "vw_golf_mk5": dict(layout="I4", litres=1.9, diesel=1.0, bright=1000, rasp=.1, headers=.08, pipe=3.1, body=95, valves=.12, lump=.06, turbo=.7, blow=0),
    # Executive Cars
    "cadillac_seville_sts": dict(layout="V8", litres=4.6, bright=1400, rasp=.22, split=.2, headers=.10, pipe=3.5, body=100, intake=.45, trumpet=700),
    "nissan_maxima_2002": dict(layout="V6", litres=3.5, bright=1600, rasp=.38, split=.2, headers=.12, pipe=3.3, body=125, intake=.5, plenum=280, trumpet=850),
    "lexus_ls400": dict(layout="V8", litres=4.3, bright=850, slope=1.9, rasp=.06, split=.12, headers=.05, pipe=3.6, body=95, intake=.25, valves=.03, lump=.01, hiss=.08),
    "infiniti_q45t_1997": dict(layout="V8", litres=4.1, bright=1200, rasp=.18, split=.2, headers=.07, pipe=3.5, body=105, intake=.4, trumpet=780, valves=.05),
    "lincoln_ls": dict(layout="V8", litres=3.9, bright=1250, rasp=.2, split=.25, headers=.08, pipe=3.4, body=110, intake=.35),
    "subaru_legacy_gt": dict(layout="B4", litres=2.0, bright=1500, rasp=.35, split=.9, headers=.30, pipe=3.1, ring=.5, lump=.10, body=95, intake=.25, turbo=.85, blow=.9, pops=.3),
    # Urban Performance
    "infiniti_g35_2006": dict(layout="V6", litres=3.5, bright=1900, rasp=.5, split=.35, headers=.12, pipe=3.1, ring=.5, body=120, intake=.55, plenum=270, trumpet=880, pops=.2),
    "pontiac_gto_2006": dict(layout="V8", litres=6.0, bright=1900, rasp=.45, split=.7, headers=.10, pipe=3.2, ring=.5, body=85, lump=.12, intake=.45, plenum=230, pops=.4),
    "nissan_350z": dict(layout="V6", litres=3.5, bright=2200, slope=1.45, rasp=.62, split=.5, headers=.13, pipe=2.8, ring=.58, body=125, intake=.6, plenum=280, trumpet=900, pops=.3),
    "volvo_850r": dict(layout="I5", litres=2.3, bright=1700, rasp=.42, headers=.14, pipe=3.1, ring=.5, body=110, intake=.35, turbo=.85, blow=.6, pops=.25),
    "ford_taurus_sho_2011": dict(layout="V6", litres=3.5, bright=1400, rasp=.3, split=.3, headers=.05, pipe=3.3, body=105, intake=.3, valves=.08, turbo=.7, blow=.4),
    "dodge_ram_srt10": dict(layout="V10odd", litres=8.3, bright=1500, rasp=.35, split=.75, headers=.12, pipe=3.9, ring=.5, body=75, lump=.10, intake=.4, plenum=200, pops=.3),
    # Sport Coupe
    "bmw_635d": dict(layout="I6", litres=3.0, diesel=0.42, bright=1200, rasp=.18, headers=.06, pipe=3.3, body=100, turbo=.7, blow=0),
    "lotus_exige_s": dict(layout="I4", litres=1.8, bright=2400, slope=1.35, rasp=.5, headers=.05, pipe=2.0, ring=.45, body=150, intake=.8, plenum=360, trumpet=1250, valves=.10, hiss=.16, cam=6000, pops=.35),
    "lexus_sc400": dict(layout="V8", litres=4.0, bright=1150, slope=1.7, rasp=.15, split=.2, headers=.06, pipe=3.4, body=100, intake=.35, valves=.04, lump=.02),
    "morgan_aero_8": dict(layout="V8", litres=4.4, bright=2000, rasp=.45, split=.75, headers=.07, pipe=2.4, ring=.5, body=100, intake=.5, lump=.08, pops=.45),
    "jaguar_s_type_r": dict(layout="V8", litres=4.2, bright=1500, rasp=.3, split=.4, headers=.08, pipe=3.4, body=95, intake=.3, blower=((6.3, .36),), pops=.2),
    "jaguar_xk8_convertible": dict(layout="V8", litres=4.2, bright=1450, rasp=.26, split=.35, headers=.07, pipe=3.4, body=95, intake=.4, pops=.15),
    # Sport Racing
    "mercedes_cls55": dict(layout="V8", litres=5.4, bright=1500, rasp=.42, split=.6, headers=.12, pipe=3.3, ring=.55, body=78, intake=.25, blower=((8.4, .30),), pops=.4),
    "aston_martin_db9": dict(layout="I6", litres=3.2, bright=1600, rasp=.35, headers=.08, pipe=3.3, ring=.5, body=110, intake=.35, blower=((6.0, .33),), pops=.2),
    "maserati_4200_gt": dict(layout="V8", litres=4.2, bright=2700, slope=1.3, rasp=.65, split=.4, headers=.03, pipe=2.8, ring=.5, body=125, intake=.75, plenum=320, trumpet=1100, pops=.5),
    "tvr_sagaris": dict(layout="I6", litres=4.0, bright=3200, slope=1.15, rasp=.85, headers=.04, pipe=2.0, ring=.5, lump=.18, body=125, intake=.9, plenum=330, trumpet=1000, valves=.13, hiss=.2, pops=.95),
    "chevrolet_camaro_z28": dict(layout="V8", litres=5.7, bright=1700, rasp=.42, split=.45, headers=.14, pipe=3.4, ring=.5, body=82, lump=.10, intake=.4, plenum=220, pops=.3),
    "ford_mustang_svt_cobra": dict(layout="V8", litres=4.6, bright=2000, rasp=.5, split=.75, headers=.12, pipe=3.1, ring=.52, body=92, lump=.10, intake=.3, blower=((6.5, .50),), pops=.4),
    # Supercars
    "chevrolet_corvette_z06": dict(layout="V8", litres=6.2, bright=2300, slope=1.4, rasp=.62, split=.75, headers=.06, pipe=2.9, ring=.52, body=82, lump=.14, intake=.45, blower=((9.4, .26),), pops=.6),
    "lamborghini_gallardo": dict(layout="V10", litres=5.0, bright=3000, slope=1.2, rasp=.7, split=.55, headers=.03, pipe=1.9, ring=.5, body=130, intake=.85, plenum=330, trumpet=1150, hiss=.16, pops=.7),
    "lamborghini_diablo_roadster": dict(layout="V12", litres=5.7, bright=2900, slope=1.2, rasp=.75, split=.65, headers=.06, pipe=1.8, ring=.5, lump=.14, body=115, intake=.9, plenum=290, trumpet=950, valves=.13, hiss=.17, pops=.6),
    "saleen_s7": dict(layout="V8", litres=7.0, bright=2500, slope=1.35, rasp=.7, split=.8, headers=.05, pipe=2.0, ring=.55, lump=.22, body=82, intake=.6, plenum=240, valves=.11, pops=.7),
    # Track Cars
    "maserati_mc12": dict(layout="V12", litres=6.0, bright=3600, slope=1.1, rasp=.75, split=.35, headers=.02, pipe=1.9, ring=.45, body=140, intake=.95, plenum=360, trumpet=1300, valves=.09, hiss=.16, pops=.6),
    "pagani_zonda_c12s": dict(layout="V12", litres=7.0, bright=3300, slope=1.15, rasp=.7, split=.45, headers=.03, pipe=1.7, ring=.6, body=125, intake=.8, plenum=310, trumpet=1120, hiss=.15, pops=.8),
    "mercedes_clk_gtr": dict(layout="V12", litres=6.9, bright=3800, slope=1.05, rasp=.9, split=.6, headers=.03, pipe=1.5, ring=.5, lump=.16, body=120, intake=.9, plenum=320, trumpet=1050, valves=.15, hiss=.2, pops=.8),
    # Police
    "police_caprice": dict(layout="V8", litres=5.7, bright=1400, rasp=.3, split=.5, headers=.15, pipe=3.7, body=80, lump=.08),
    "police_crown_victoria": dict(layout="V8", litres=4.6, bright=1350, rasp=.28, split=.5, headers=.11, pipe=3.6, body=90),
    "police_impala": dict(layout="V6", litres=3.9, bright=1300, rasp=.3, split=.25, headers=.14, pipe=3.4, body=105),
    "police_lada_2107": dict(layout="I4", litres=1.6, bright=1500, rasp=.45, headers=.14, pipe=3.0, body=115, valves=.16, lump=.10, intake=.4),
    "police_lancer": dict(layout="I4", litres=2.0, bright=1600, rasp=.35, headers=.07, pipe=3.1, body=125, intake=.35),
    "police_octavia": dict(layout="I4", litres=1.8, bright=1450, rasp=.25, headers=.08, pipe=3.1, body=120, turbo=.6, blow=.5),
    "police_peugeot_406": dict(layout="V6", litres=3.0, bright=1500, rasp=.32, split=.2, headers=.09, pipe=3.3, body=120, intake=.45),
    "police_volvo_s60": dict(layout="I5", litres=2.4, bright=1500, rasp=.35, headers=.12, pipe=3.2, body=108, turbo=.7, blow=.5),
}
