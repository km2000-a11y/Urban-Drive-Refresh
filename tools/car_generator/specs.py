from carbody import rrect, ellipse
def P(tag, u0, u1, s0, s1, ease=1.0): return ("patch", tag, u0, u1, s0, s1, ease)
def F(tag, poly, layer=1): return ("cap", tag, True, poly, layer)
def R(tag, poly, layer=1): return ("cap", tag, False, poly, layer)
"""Per-car design specs. Real-world dimensions in metres (approximate), scaled into game units.
u-values are fractions of body length from the front bumper; heights are fractions of total height.
Decals: ("patch", tag, u0, u1, (s_lo, s_hi) at u0, (s_lo, s_hi) at u1[, ease]) sits on the body surface;
s runs 0 (rocker) -> 1 (top centre). ("cap", tag, front?, polygon, layer) sits on the nose / tail face
in normalised (x / half-width, y / face-height) coordinates."""

BASE = dict(kind="closed", sill=.14, nose_bot=.17, nose_top=.46, hood_f=.54, hood_u=.07, cowl=.62,
            belt_r=.65, deck=.66, tail_top=.58, tail_bot=.22,
            ws=.345, rf=.50, rr=.71, bw=.85, roof=1.0, roof_drop=.02, rho=.75, crown=.012, tumble=.32,
            gh_inset=.90, side_glass_end=.45, bpillar=.58, rear_curve=.2, ws_curve=.35, grille="wide", wheel="spoke5", tire_w=.24,
            nose_pinch=.10, tail_pinch=.07, plate_y=.45, nose_bulge=0.0)

ARCH = {
 "sedan": {},
 "lux": dict(nose_top=.48, hood_f=.56, cowl=.63, belt_r=.66, deck=.67, tail_top=.60, ws=.34, rf=.49, rr=.70, bw=.85, rho=.65, tumble=.30),
 "box_sedan": dict(rho=.35, nose_top=.47, hood_f=.56, cowl=.62, belt_r=.64, deck=.66, tail_top=.62, ws=.36, rf=.48, rr=.71, bw=.84, tumble=.25, nose_pinch=.06, tail_pinch=.04, ws_curve=.15),
 "gt": dict(sill=.12, nose_bot=.15, nose_top=.36, hood_f=.50, hood_u=.08, cowl=.60, belt_r=.66, deck=.66, tail_top=.62, tail_bot=.24,
            ws=.40, rf=.56, rr=.66, bw=.88, rear_curve=.45, side_glass_end=.30, bpillar=None, flare=.03, flare_f=.6, flare_r=1.4, waist=.012, tumble=.36,
            nose_pinch=.2, nose_round=.15, fender=.015, wheel="spoke10", tire_w=.26, roof_drop=.03),
 "coupe": dict(sill=.13, ws=.38, rf=.53, rr=.66, bw=.86, rear_curve=.35, side_glass_end=.35, bpillar=None, tumble=.34, flare=.012),
 "muscle_fb": dict(sill=.13, nose_bot=.20, nose_top=.50, hood_f=.58, hood_u=.04, cowl=.63, belt_r=.64, deck=.64, tail_top=.60, tail_bot=.26,
                   ws=.43, rf=.56, rr=.63, bw=.95, rear_curve=.1, side_glass_end=.20, bpillar=None, rho=.45, tumble=.30, nose_pinch=.05, tail_pinch=.03, wheel="classic", tire_w=.22, ws_curve=.2),
 "muscle_co": dict(sill=.13, nose_bot=.20, nose_top=.50, hood_f=.57, hood_u=.04, cowl=.62, belt_r=.63, deck=.64, tail_top=.60, tail_bot=.26,
                   ws=.42, rf=.55, rr=.66, bw=.82, rear_curve=.0, side_glass_end=.15, bpillar=None, rho=.45, tumble=.28, nose_pinch=.05, tail_pinch=.03, wheel="classic", tire_w=.22, ws_curve=.2),
 "mid": dict(sill=.11, nose_bot=.13, nose_top=.30, hood_f=.40, hood_u=.10, cowl=.47, belt_r=.62, deck=.66, tail_top=.62, tail_bot=.24,
             ws=.27, rf=.47, rr=.56, bw=.80, rear_curve=.25, side_glass_end=.30, bpillar=None, fender=.13, fender_base=.03, crown=-.01, min_thick=.12, lift=False,
             tumble=.42, grille="intake", grille_scale=.5, flare=.03, waist=.02, wheel="y5", tire_w=.30, roof_drop=.04, ws_curve=.15, rho=.7),
 "roadster": dict(kind="roadster", sill=.14, nose_top=.42, hood_f=.55, cowl=.70, belt_r=.72, deck=.72, tail_top=.64, ws=.42, bw=.70,
                  screen_h=.30, screen_len=.07, cockpit=(.47, .70), bpillar=None, tumble=.3, wheel="spoke5"),
 "suv": dict(kind="wagon", sill=.26, nose_bot=.24, nose_top=.50, hood_f=.58, hood_u=.06, cowl=.62, belt_r=.62, deck=.62, tail_top=.60, tail_bot=.28,
             ws=.33, rf=.43, rr=.93, bw=.97, rear_end=.80, rear_curve=0.0, roof_drop=.01, side_glass_end=.80, bpillar=.53, tumble=.18,
             rho=.55, arch_gap=1.15, min_thick=.18, tire_w=.27, wheel="spoke7", ws_curve=.15,
             nose_pinch=.07, tail_pinch=.04, glass_top=.86),
 "box_suv": dict(kind="wagon", sill=.27, nose_bot=.25, nose_top=.54, hood_f=.58, hood_u=.04, cowl=.60, belt_r=.60, deck=.60, tail_top=.60, tail_bot=.30,
                 ws=.36, rf=.42, rr=.955, bw=.985, rear_end=.92, rear_curve=0.0, roof_drop=0, side_glass_end=.85, bpillar=.60, tumble=.06,
                 rho=.08, crown=0.0, arch_gap=1.10, min_thick=.20, lift=False, tire_w=.33, wheel="dish",
                 nose_pinch=.02, tail_pinch=.01, nose_round=.04, tail_round=.03, ws_curve=0.0, glass_top=.88, roof_crown=.004, grille="wide", grille_scale=.7),
 "hatch": dict(kind="wagon", ws=.37, rf=.53, rr=.86, bw=.93, rear_end=.78, rear_curve=0.0, side_glass_end=.60, bpillar=.60, deck=.66, tail_top=.62),
 "wagon": dict(kind="wagon", rho=.3, ws=.35, rf=.47, rr=.93, bw=.97, rear_end=.88, rear_curve=0.0, side_glass_end=.85, bpillar=.53, tumble=.22,
               deck=.64, belt_r=.64, tail_top=.62, nose_pinch=.05, tail_pinch=.03, ws_curve=.12, roof_drop=.0),
}

# name: (scene, arch, L, W, H, WB, FO, tyreD, overrides)
CARS = {
 "Colossus Titan Max":   ("hummer_h1", "box_suv", 4.69, 2.20, 1.90, 3.30, 0.62, 0.94, dict(wheel="dish", sill=.30, tire_w=.36, nose_top=.56, hood_f=.63, hood_u=.14, cowl=.68, fender=.03, fender_base=.03, fender_len=3.0, belt_r=.67, deck=.67, tail_top=.66, ws=.41, rf=.45, rr=.97, bw=.99, rear_end=.98, glass_top=.80, tumble=.03, roof_crown=.0, bpillar=.62, side_glass_end=.9, nose_round=.03, decals=[F("grille", rrect(x, .58, .08, .48, .5), 1) for x in (0.0, .20, .40)] + [F("headlight", ellipse(.74, .62, .16, .27, 12), 2), F("trim", rrect(0, .12, 1.9, .2, .1)), R("taillight", rrect(.88, .70, .10, .26, .2)), R("trim", rrect(0, .14, 1.9, .2, .1))])),
 "Colossus Behemoth":    ("hummer_h2", "box_suv", 4.82, 2.06, 2.01, 3.12, 0.74, 0.88, dict(wheel="spoke7", rho=.18, tumble=.10, ws=.34, rf=.45, rr=.90, bw=.975, rear_end=.86, rear_curve=.1, glass_top=.86, belt_r=.60, cowl=.60, deck=.60, nose_top=.52, hood_f=.58, hood_u=.06, roof_crown=.01, extras=["roof_rack", "flares", "running_boards", "spare"], decals=[F("chrome", rrect(0, .62, 1.24, .54, .1), 1)] + [F("grille", rrect(x, .62, .10, .40, .5), 2) for x in (0.0, .22, .44)] + [F("headlight", rrect(.82, .64, .20, .26, .9), 2), F("chrome", rrect(.82, .64, .25, .32, .9), 1), F("trim", rrect(0, .14, 1.9, .2, .1)), R("taillight", rrect(.88, .72, .12, .34, .2)), R("trim", rrect(0, .14, 1.9, .2, .1))])),
 "Strandberg Colosso":   ("audi_q7", "suv", 4.80, 1.90, 1.78, 2.86, 0.92, 0.76, dict(wheel="spoke5", rho=.80, rr=.78, bw=.965, rear_end=.66, rear_curve=.35, roof_drop=.035, ws=.33, rf=.45, side_glass_end=.55, dark_rocker=True, extras=["roof_rails", ("grille_bars", 3, .42, .86, .34)], decals=[F("headlight", rrect(.70, .70, .48, .22, .6), 2), F("grille", rrect(0, .64, .62, .40, .3)), F("chrome", rrect(0, .64, .68, .46, .3), 1), F("trim", rrect(0, .18, 1.6, .22, .3)), P("taillight", .93, 1.0, (.26, .86), (.26, .88)), R("taillight", rrect(.86, .66, .16, .56, .3)), R("trim", rrect(0, .12, 1.6, .18, .2))])),
 "Mir Cars Nightwolf":   ("lexus_lx470", "suv", 4.89, 1.94, 1.85, 2.85, 0.88, 0.78, dict(rho=.30, tumble=.12, rr=.94, bw=.975, rear_end=.92, rear_curve=0, ws=.34, rf=.44, nose_top=.56, hood_f=.60, hood_u=.05, roof_crown=.01, wheel="spoke7", extras=["roof_rails", "running_boards", ("grille_bars", 5, .34, .88, .52)], decals=[F("headlight", rrect(.78, .66, .32, .30, .2), 2), F("grille", rrect(0, .62, 1.0, .56, .15)), F("chrome", rrect(0, .62, 1.08, .62, .15), 1), F("chrome", rrect(0, .20, 1.7, .05, .2), 2), F("trim", rrect(0, .12, 1.7, .14, .2)), P("taillight", .955, 1.0, (.22, .48), (.22, .48)), R("taillight", rrect(.80, .66, .26, .26, .2)), R("chrome", rrect(0, .70, 1.2, .06, .2)), R("trim", rrect(0, .12, 1.7, .16, .2))])),
 "Brutus Viper":         ("gt500", "muscle_fb", 4.75, 1.83, 1.30, 2.74, 0.98, 0.66, dict(scoopless=True)),
 "Mir Cars Hutch":       ("chevelle_ss", "muscle_co", 5.15, 1.92, 1.35, 2.84, 1.00, 0.68, dict(rr=.64, bw=.80, rear_curve=.3, side_glass_end=.1)),
 "Straeda Volant":       ("cooper_s", "roadster", 3.72, 1.68, 1.41, 2.47, 0.62, 0.61, dict(nose_top=.48, hood_f=.60, hood_u=.06, cowl=.66, belt_r=.68, deck=.68, tail_top=.62, ws=.36, bw=.80, cockpit=(.40, .86), rear_seats=True, drive="R", hoops_tag="trim", sill=.16, screen_h=.36, screen_len=.12, rho=.6, wheel="spoke5", nose_round=.15)),
 "Eisenach Bengal":      ("bmw_135", "hatch", 4.24, 1.75, 1.42, 2.66, 0.70, 0.64, dict(ws=.39, rf=.55, nose_top=.42, hood_f=.52, cowl=.62, belt_r=.66, wheel="spoke10",
        decals=[F("headlight", rrect(.72, .68, .40, .24, .5), 2), F("chrome", rrect(0, .58, .64, .30, .45), 1), F("grille", rrect(0, .58, .58, .24, .45), 2),
                F("grille", rrect(0, .22, 1.0, .16, .5)), F("trim", rrect(.62, .22, .16, .14, .6), 2),
                P("taillight", .955, 1.0, (.24, .48), (.26, .48)), R("taillight", rrect(.78, .70, .30, .26, .4))])),
 "Schroder Atrix Q32":   ("audi_tt", "roadster", 4.04, 1.76, 1.35, 2.42, 0.82, 0.64, dict(rho=1.0, nose_top=.40, hood_f=.55, cowl=.66, belt_r=.70, deck=.70, tail_top=.62, ws=.39, cockpit=(.44, .72), drive="L", flare=.02, wheel="y5", nose_round=.18, tail_round=.12)),
 "Berkshire Siamese":    ("jaguar_x_type", "sedan", 4.67, 1.79, 1.39, 2.71, 0.88, 0.64, dict(rho=.9, nose_top=.40, hood_f=.53, wheel="spoke5")),
 "Mir Cars Goblin":      ("ford_mondeo", "sedan", 4.93, 1.86, 1.45, 2.91, 0.92, 0.66, dict(wheel="spoke7")),
 "Brutus Miami":         ("mg_zt_260", "lux", 5.10, 1.90, 1.40, 2.85, 1.05, 0.68, dict(rho=.55, bw=.83, rr=.68, wheel="multi")),
 "Kuro Vault":           ("lexus_ls430", "lux", 4.99, 1.83, 1.42, 2.85, 0.98, 0.66, dict(wheel="spoke7")),
 "Zenith Diplomat":      ("q45", "lux", 5.07, 1.83, 1.45, 2.87, 1.00, 0.66, dict(wheel="multi")),
 "Strandberg Regent":    ("e320", "sedan", 4.82, 1.83, 1.45, 2.79, 0.95, 0.66, dict(rho=.7, bw=.84, wheel="spoke5")),
 "Berkshire Mocha":      ("jaguar_s_type", "lux", 4.91, 1.82, 1.44, 2.91, 0.95, 0.66, dict(rho=.95, rr=.68, bw=.84, rear_curve=.3, tail_top=.56, wheel="spoke7")),
 "Brutus Mammoth":       ("crown_vic", "box_sedan", 5.39, 1.99, 1.47, 2.91, 1.10, 0.69, dict(wheel="spoke5")),
 "Strandberg Predator":  ("s60r", "wagon", 4.71, 1.76, 1.43, 2.66, 0.92, 0.64, dict(wheel="spoke5", grille="wide")),
 "Zenith Stingray":      ("infiniti_m56", "sedan", 4.92, 1.78, 1.41, 2.70, 1.00, 0.66, dict(rho=.9, rr=.69, wheel="spoke7")),
 "Kronstadt Atrocity":   ("sl_65", "sedan", 4.82, 1.82, 1.45, 2.85, 0.92, 0.66, dict(rho=.8, wheel="multi", flare=.01,
        decals=[F("chrome", ellipse(.61, .66, .22, .42, 14), 1), F("chrome", ellipse(.80, .67, .25, .46, 14), 1),
                F("headlight", ellipse(.61, .66, .18, .35, 14), 2), F("headlight", ellipse(.80, .67, .21, .39, 14), 2),
                F("grille", rrect(0, .60, .38, .34, .25)), F("chrome", rrect(0, .60, .42, .38, .25), .5), F("grille", rrect(0, .22, 1.0, .14, .6)),
                P("taillight", .962, 1.0, (.20, .44), (.20, .46)), R("taillight", rrect(.72, .70, .40, .24, .4))])),
 "Schroder Prince":      ("passat", "sedan", 4.70, 1.74, 1.46, 2.70, 0.92, 0.64, dict(rho=.9, rf=.48, rr=.68, roof_drop=.04, wheel="spoke5")),
 "Zenith Horizon":       ("nissan_350z", "coupe", 4.31, 1.82, 1.32, 2.65, 0.85, 0.66, dict(ws=.36, rf=.52, rr=.62, bw=.88, rear_curve=.5, rho=.9, roof_drop=.05, wheel="spoke7", flare=.03, tail_top=.62)),
 "Brutus Dragster":      ("pontiac_gto", "coupe", 4.82, 1.84, 1.39, 2.79, 0.95, 0.66, dict(rear_curve=.2, rr=.68, bw=.84, rho=.85, wheel="spoke5")),
 "Kestrel Seabird":      ("lotus_exige_s", "mid", 3.80, 1.72, 1.16, 2.30, 0.75, 0.60, dict(ws=.30, rf=.48, rr=.58, bw=.84, wing=(.92, .10, .07, .92), wheel="spoke5")),
 "Kuro Serenity":        ("lexus_sc", "coupe", 4.89, 1.80, 1.35, 2.69, 1.05, 0.64, dict(rho=1.0, rr=.65, bw=.86, rear_curve=.35, wheel="spoke7")),
 "Kestrel Speedster":    ("morgan_aero_8", "roadster", 4.15, 1.77, 1.20, 2.53, 0.68, 0.64, dict(flare=.05, waist=.03, rho=1.0, nose_top=.40, hood_f=.50, cowl=.66, belt_r=.66, ws=.47, cockpit=(.52, .74), drive="R", bw=.74, wheel="multi", nose_round=.2, tail_round=.12,
        decals=[F("grille", ellipse(0, .40, .46, .40, 16)), F("chrome", ellipse(0, .40, .52, .46, 16), 0.5),
                F("chrome", ellipse(.60, .64, .36, .44, 14, -22), 1), F("headlight", ellipse(.60, .64, .30, .38, 14, -22), 2),
                F("trim", ellipse(.52, .62, .10, .13, 10), 3),
                P("taillight", .958, 1.0, (.22, .44), (.22, .46)), R("taillight", ellipse(.72, .68, .22, .26, 12))])),
 "Berkshire Blunt":      ("jaguar_xkr", "gt", 4.76, 1.83, 1.29, 2.59, 1.05, 0.68, dict(rho=1.0, ws=.42, rf=.57, rr=.66, wheel="spoke5", flare=.01)),
 "Berkshire V12-S":      ("aston_db9", "gt", 4.71, 1.875, 1.27, 2.74, 0.93, 0.68, dict()),
 "Bartoli Cruiser":      ("4200_gt", "gt", 4.52, 1.82, 1.31, 2.44, 0.95, 0.66, dict(rr=.67, bw=.86, rear_curve=.3, wheel="spoke7", flare=.015)),
 "Berkshire Tempest":    ("vanquish", "gt", 4.67, 1.92, 1.32, 2.69, 0.95, 0.68, dict(wheel="spoke7", flare=.03)),
 "Brutus Venom":         ("corvette_z06", "gt", 4.46, 1.94, 1.24, 2.69, 0.95, 0.68, dict(ws=.45, rf=.59, rr=.67, bw=.89, nose_top=.32, hood_f=.45, wheel="spoke10", flare=.03, grille="intake")),
 "Kestrel Battleaxe":    ("sagaris", "gt", 4.05, 1.85, 1.20, 2.36, 0.85, 0.64, dict(ws=.43, rf=.58, rr=.66, bw=.88, wheel="race", flare=.03, wing=(.94, .02, .05, .7))),
 "Linetti Shepherd":     ("gallardo", "mid", 4.30, 1.90, 1.165, 2.56, 0.95, 0.66, dict()),
 "Linetti Firestorm":    ("diablo_road", "mid", 4.47, 2.04, 1.12, 2.65, 1.00, 0.68, dict(kind="roadster", screen_h=.22, screen_len=.11, cockpit=(.33, .55), hoops=False, drive="L", wheel="spoke5")),
 "Linetti Terror":       ("murcielago", "mid", 4.58, 2.05, 1.135, 2.665, 1.00, 0.68, dict(wheel="spoke5")),
 "Mir Cars Raptor":      ("saleen_s7", "mid", 4.77, 1.99, 1.04, 2.70, 1.05, 0.68, dict(ws=.29, rf=.45, rr=.52, bw=.66, wing=(.88, .06, .08, .8), wheel="multi")),
 "Kestrel Guillotine":   ("tvr_tuscan", "gt", 4.24, 1.81, 1.20, 2.36, 0.90, 0.64, dict(ws=.42, rf=.58, rr=.66, bw=.86, wheel="spoke5", flare=.035)),
 "Brutus Thunderbolt":   ("ford_cobra", "roadster", 4.19, 1.92, 1.15, 2.50, 0.85, 0.70, dict(flare=.06, waist=.03, rho=.95, nose_top=.40, hood_f=.53, cowl=.66, belt_r=.66, ws=.48, bw=.74, cockpit=(.53, .74), drive="L", helmet=True, wheel="spoke5", grille="wide")),
 "Mir Cars Athletic C70":("zonda", "mid", 4.35, 2.06, 1.15, 2.73, 0.85, 0.68, dict(rf=.44, rr=.55, bw=.74, roof_drop=.06, rear_curve=.4, wing=(.93, .04, .05, .5), wheel="multi")),
 "Bartoli Track Cruiser":("mc12", "mid", 5.14, 2.10, 1.21, 2.80, 1.25, 0.70, dict(ws=.32, rf=.47, rr=.55, bw=.70, wing=(.93, .10, .07, .98), wheel="race")),
}



DECALS = {
 "sedan": [F("headlight", rrect(.72, .68, .42, .24, .3), 2),
           F("grille", rrect(0, .64, .62, .26, .5)), F("grille", rrect(0, .24, 1.0, .14, .6)),
           P("taillight", .962, 1.0, (.20, .44), (.20, .46)), R("taillight", rrect(.72, .70, .40, .24, .4))],
 "lux": [F("headlight", rrect(.72, .68, .42, .24, .3), 2),
         F("grille", rrect(0, .62, .50, .32, .3)), F("grille", rrect(0, .22, .9, .12, .6)),
         P("taillight", .962, 1.0, (.18, .44), (.20, .46)), R("taillight", rrect(.72, .70, .40, .24, .4))],
 "box_sedan": [F("headlight", rrect(.74, .66, .36, .26, .2), 2), F("grille", rrect(0, .64, .70, .30, .2)),
               F("trim", rrect(0, .22, 1.2, .16, .2)),
               P("taillight", .965, 1.0, (.15, .48), (.15, .48)), R("taillight", rrect(.74, .66, .40, .34, .2))],
 "gt": [P("headlight", .006, .075, (.30, .56), (.45, .55), .8), F("grille", rrect(0, .44, .80, .42, .7)),
        F("trim", rrect(.72, .18, .3, .1, .6)),
        P("taillight", .955, 1.0, (.24, .42), (.22, .44)), R("taillight", rrect(.74, .74, .34, .18, .6))],
 "coupe": [P("headlight", .006, .07, (.30, .54), (.38, .52), .8), F("grille", rrect(0, .50, .60, .30, .5)),
           F("grille", rrect(0, .20, .9, .12, .6)),
           P("taillight", .958, 1.0, (.22, .44), (.22, .46)), R("taillight", rrect(.72, .70, .40, .22, .5))],
 "muscle_fb": [F("grille", rrect(0, .56, 1.5, .56, .25)), F("headlight", ellipse(.62, .56, .22, .40, 12), 2),
               F("trim", rrect(0, .12, 1.7, .10, .2)), R("taillight", rrect(.55, .62, .55, .30, .3)), R("trim", rrect(0, .62, .5, .3, .3))],
 "muscle_co": [F("grille", rrect(0, .56, 1.6, .50, .2)), F("headlight", ellipse(.74, .56, .18, .34, 12), 2),
               F("headlight", ellipse(.50, .56, .16, .30, 12), 2),
               F("trim", rrect(0, .12, 1.7, .10, .2)), R("taillight", rrect(.62, .58, .34, .24, .3))],
 "mid": [P("headlight", .01, .11, (.33, .53), (.41, .51), .8), F("grille", rrect(0, .30, 1.3, .34, .4)),
         P("trim", .585, .665, (.06, .42), (.08, .34)), P("glass", .81, .93, (.72, 1.0), (.74, 1.0)),
         P("taillight", .965, 1.0, (.22, .38), (.22, .40)), R("taillight", rrect(.72, .64, .40, .18, .5)), R("grille", rrect(0, .25, 1.2, .25, .3))],
 "roadster": [P("headlight", .006, .07, (.32, .52), (.40, .50), .8), F("grille", ellipse(0, .45, .80, .42, 14)),
              P("taillight", .958, 1.0, (.22, .44), (.22, .46)), R("taillight", rrect(.72, .70, .36, .22, .6))],
 "suv": [F("headlight", rrect(.72, .68, .42, .26, .3), 2),
         F("grille", rrect(0, .64, .70, .34, .3)), F("trim", rrect(0, .18, 1.5, .18, .3)),
         P("taillight", .955, 1.0, (.18, .58), (.18, .58)), R("taillight", rrect(.86, .64, .18, .42, .3)), R("trim", rrect(0, .12, 1.6, .16, .2))],
 "box_suv": [F("grille", rrect(0, .62, .95, .55, .1)), F("headlight", ellipse(.76, .62, .20, .30, 12), 2),
             F("trim", rrect(0, .14, 1.9, .2, .1)),
             R("taillight", rrect(.86, .68, .12, .30, .2)), R("trim", rrect(0, .14, 1.9, .2, .1))],
 "hatch": [F("headlight", rrect(.70, .68, .44, .24, .5), 2), F("grille", rrect(.13, .62, .20, .30, .5)),
           F("grille", rrect(0, .22, 1.0, .16, .5)),
           P("taillight", .955, 1.0, (.24, .48), (.26, .48)), R("taillight", rrect(.78, .70, .30, .26, .4))],
 "wagon": [F("headlight", rrect(.68, .68, .50, .24, .1), 2), F("grille", rrect(0, .68, .34, .24, .1)),
           F("trim", rrect(0, .22, 1.4, .18, .1)),
           P("taillight", .955, 1.0, (.20, .55), (.20, .55)), R("taillight", rrect(.86, .62, .16, .46, .1))],
 "wagon_gh": [],
}

def spec_decals(arch, ov):
    d = list(DECALS[arch]) if "decals" not in ov else list(ov["decals"])
    return d + list(ov.get("extra_decals", []))


# ---------------------------------------------------------------- body kits
# Hidden by default; Body Kit 1 / Body Kit 2 in the garage switch them on.
# Kit 2 is the race livery (the game paints the car white for it).
def C(h): return "col:" + h
KITS = {
 "Zenith Horizon":      {1: [("splitter",), ("skirts",), ("wing", .93, .05, .05, .85)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .92, .09, .06, .95), ("stripes", C("1a3fd1"), .05, .03)]},
 "Berkshire Blunt":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .9), ("stripes", C("c41e2a"), .05, .03)]},
 "Eisenach Bengal":     {1: [("splitter",), ("skirts",), ("roof_wing",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("roof_wing",), ("stripes", C("1c3f94"), .035, .02), ("stripes", C("d62828"), .02, .11)]},
 "Schroder Prince":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .935, .06, .05, .85), ("stripes", C("b3121d"), .05, .03)]},
 "Brutus Viper":        {1: [("splitter",), ("ducktail",), ("scoop",)],
                         2: [("splitter",), ("ducktail",), ("scoop", "trim", True), ("stripes", C("0d2a73"), .07, .03)]},
 "Mir Cars Hutch":      {1: [("splitter",), ("ducktail",), ("scoop",)],
                         2: [("ducktail",), ("scoop", "trim", True), ("stripes", C("151515"), .06, .03)]},
 "Kestrel Speedster":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("roll_hoop",), ("wing", .93, .08, .05, .8), ("stripes", C("0a5c2e"), .05, .03)]},
 "Schroder Atrix Q32":  {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("roll_hoop",), ("wing", .93, .08, .05, .85), ("stripes", C("c41e2a"), .05, .03)]},
 "Strandberg Predator": {1: [("splitter",), ("roof_wing",)],
                         2: [("splitter",), ("skirts",), ("roof_wing",), ("stripes", C("0b4ea2"), .05, .03), ("stripes", C("ffcc00"), .025, .13)]},
 "Brutus Dragster":     {1: [("splitter",), ("ducktail",), ("scoop",)],
                         2: [("splitter",), ("skirts",), ("wing", .93, .08, .05, .9), ("scoop", "trim", True), ("stripes", C("151515"), .06, .03)]},
 "Brutus Mammoth":      {1: [("splitter",), ("ducktail",)],
                         2: [("pushbar",), ("lightbar",), ("side_band", C("1a3fa0"))]},
 "Straeda Volant":      {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("stripes", C("151515"), .045, .035, 0.0, 0.5)]},
}
