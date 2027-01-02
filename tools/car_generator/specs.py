from carbody import rrect, ellipse
import math


def peanut(a, b, n=32):
    """One outline around two overlapping ellipses (x, y, w, h): twin-lamp "peanut" housings."""
    def inside(p, e):
        return ((p[0] - e[0]) / (e[2] / 2)) ** 2 + ((p[1] - e[1]) / (e[3] / 2)) ** 2 < 1.0
    pts = [p for p in ellipse(*a, n) if not inside(p, b)] + [p for p in ellipse(*b, n) if not inside(p, a)]
    cx, cy = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    return sorted(pts, key=lambda p: math.atan2(p[1] - cy, p[0] - cx))
def P(tag, u0, u1, s0, s1, ease=1.0): return ("patch", tag, u0, u1, s0, s1, ease)
def N(tag, ln, y0, y1): return ("corner", tag, True, ln, y0, y1)     # lamp wrapping round the front corner; y as on the nose face
def T(tag, ln, y0, y1): return ("corner", tag, False, ln, y0, y1)    # same for the tail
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
 "pickup": dict(kind="wagon", sill=.13, nose_bot=.17, nose_top=.52, hood_f=.62, hood_u=.05, cowl=.66, belt_r=.66, deck=.66, tail_top=.66, tail_bot=.24,
                ws=.31, rf=.37, rr=.53, bw=.56, rear_end=.97, rear_curve=0.0, roof_drop=0.0, roof_crown=.015, side_glass_end=0.0, bpillar=None,
                tumble=.14, rho=.65, crown=.01, glass_top=.86, ws_curve=.35, bed=(.58, .985), min_thick=.16, arch_gap=1.10,
                nose_pinch=.10, tail_pinch=.02, nose_round=.10, tail_round=.025, plate_y=.30),
 "hatch": dict(kind="wagon", ws=.37, rf=.53, rr=.86, bw=.93, rear_end=.78, rear_curve=0.0, side_glass_end=.60, bpillar=.60, deck=.66, tail_top=.62),
 "wagon": dict(kind="wagon", rho=.3, ws=.35, rf=.47, rr=.93, bw=.97, rear_end=.88, rear_curve=0.0, side_glass_end=.85, bpillar=.53, tumble=.22,
               deck=.64, belt_r=.64, tail_top=.62, nose_pinch=.05, tail_pinch=.03, ws_curve=.12, roof_drop=.0),
}

# name: (scene, arch, L, W, H, WB, FO, tyreD, overrides)
CARS = {
 "Colossus Titan Max":   ("hummer_h1", "box_suv", 4.69, 2.20, 1.90, 3.30, 0.62, 0.94, dict(wheel="dish", sill=.30, tire_w=.36, nose_top=.56, hood_f=.63, hood_u=.14, cowl=.68, fender=.03, fender_base=.03, fender_len=3.0, belt_r=.67, deck=.67, tail_top=.66, ws=.41, rf=.45, rr=.97, bw=.99, rear_end=.98, glass_top=.80, tumble=.03, roof_crown=.0, bpillar=.62, side_glass_end=.9, nose_round=.03, decals=[F("grille", rrect(x, .58, .08, .48, .5), 1) for x in (0.0, .20, .40)] + [F("headlight", ellipse(.74, .62, .16, .27, 12), 2), F("trim", rrect(0, .12, 1.9, .2, .1)), R("taillight", rrect(.88, .70, .10, .26, .2)), R("trim", rrect(0, .14, 1.9, .2, .1))])),
 "Colossus Behemoth":    ("hummer_h2", "box_suv", 4.82, 2.06, 2.01, 3.12, 0.74, 0.88, dict(wheel="spoke7", rho=.18, tumble=.10, ws=.34, rf=.45, rr=.90, bw=.975, rear_end=.86, rear_curve=.1, glass_top=.86, belt_r=.60, cowl=.60, deck=.60, nose_top=.52, hood_f=.58, hood_u=.06, roof_crown=.01, extras=["roof_rack", "flares", "running_boards", "spare"], decals=[F("chrome", rrect(0, .62, 1.24, .54, .1), 1)] + [F("grille", rrect(x, .62, .10, .40, .5), 2) for x in (0.0, .22, .44)] + [F("headlight", rrect(.82, .64, .20, .26, .9), 2), F("chrome", rrect(.82, .64, .25, .32, .9), 1), F("trim", rrect(0, .14, 1.9, .2, .1)), R("taillight", rrect(.88, .72, .12, .34, .2)), R("trim", rrect(0, .14, 1.9, .2, .1))])),
 # 1997 Toyota Land Cruiser 80 4.2 TD: big soft-edged box, oblong lamps with corner indicators, barred
 # grille between them, grey bumpers and lower flanks, bulged arches, tall corner tail lamps.
 "Mir Cars Nightwolf":   ("toyota_land_cruiser_80", "suv", 4.82, 1.93, 1.86, 2.85, 0.86, 0.80, dict(rho=.45, tumble=.16, rr=.92, bw=.975, rear_end=.88, rear_curve=.05, ws=.335, rf=.43, nose_top=.58, hood_f=.61, hood_u=.05,
        cowl=.64, belt_r=.64, deck=.64, tail_top=.62, roof_crown=.012, flare=.03, flare_f=1.0, flare_r=1.0, dark_rocker=True, nose_round=.08, tail_round=.05, wheel="spoke5", tire_w=.29,
        extras=["roof_rails", ("grille_bars", 4, .60, .84, .44), ("exhaust", 1, .34, .06, .024)],
        decals=[F("trim", rrect(0, .71, 1.78, .33, .25), 1), F("headlight", rrect(.62, .71, .32, .24, .25), 2), F("lit:e0861c", rrect(.86, .71, .11, .24, .25), 2),
                F("grille", rrect(0, .71, .90, .27, .15), 2),
                F("trim", rrect(0, .32, 1.84, .30, .3), 1), F("grille", rrect(0, .30, .80, .13, .3), 2), F("headlight", rrect(.66, .32, .18, .09, .4), 2),
                P("trim", .30, .68, (.10, .22), (.10, .22)),
                P("taillight", .965, 1.0, (.08, .30), (.08, .30)),
                R("taillight", rrect(.87, .66, .17, .40, .2), 1), R("lit:e0861c", rrect(.87, .78, .13, .10, .3), 2), R("lit:ffffff", rrect(.87, .55, .13, .08, .3), 2),
                R("chrome", rrect(0, .60, .56, .05, .3), 1), R("trim", rrect(0, .20, 1.84, .28, .2), 1)])),
 "Brutus Viper":         ("shelby_gt500_1967", "muscle_fb", 4.75, 1.83, 1.30, 2.74, 0.98, 0.66, dict(scoopless=True, text_out=.022)),
 "Mir Cars Hutch":       ("chevrolet_chevelle_ss", "muscle_co", 5.15, 1.92, 1.35, 2.84, 1.00, 0.68, dict(rr=.64, bw=.80, rear_curve=.3, side_glass_end=.1)),
 # 2000 Saab 9-3 Viggen: five-door hatch with a wraparound windscreen and long sloping tailgate,
 # wide lamps, the three-port centre grille, big lower intakes and a hatch spoiler.
 "Strandberg Fastback": ("saab_93_viggen", "sedan", 4.63, 1.71, 1.43, 2.60, 0.90, 0.64, dict(ws=.33, rf=.47, rr=.70, bw=.86, rear_curve=.70, roof_drop=.04, tumble=.32, nose_top=.50, hood_f=.56, cowl=.60,
        belt_r=.64, deck=.70, tail_top=.69, ws_curve=.35, nose_round=.10, tail_round=.10, wheel="spoke5", tire_w=.24, wing=(.95, .02, .05, .85), extras=[("exhaust", 1, .30, .08)],
        decals=[F("chrome", rrect(.64, .66, .58, .25, .35), 1), F("headlight", rrect(.64, .66, .54, .21, .35), 2), F("lit:e0861c", rrect(.88, .66, .07, .17, .3), 3),
                F("chrome", [(-.20, .52), (.20, .52), (.25, .74), (-.25, .74)], 1), F("grille", [(-.17, .55), (.17, .55), (.21, .71), (-.21, .71)], 2),
                F("chrome", rrect(-.07, .63, .02, .16, .2), 3), F("chrome", rrect(.07, .63, .02, .16, .2), 3),
                F("grille", rrect(0, .26, .62, .16, .4), 2), F("grille", rrect(.68, .26, .26, .14, .4), 2), F("trim", rrect(0, .10, 1.4, .08, .4)),
                P("taillight", .955, 1.0, (.46, .62), (.46, .64)),
                R("taillight", rrect(.72, .62, .44, .14, .25), 1), R("lit:ffffff", rrect(.62, .62, .10, .08, .2), 2), R("trim", rrect(0, .62, .92, .12, .2), 1),
                R("trim", rrect(0, .22, 1.5, .14, .3))])),
 "Schroder Atrix Q32":   ("audi_tt_roadster", "roadster", 4.04, 1.76, 1.35, 2.42, 0.82, 0.64, dict(rho=1.0, nose_top=.40, hood_f=.55, cowl=.66, belt_r=.70, deck=.70, tail_top=.62, ws=.39, cockpit=(.44, .72), drive="L", flare=.02, wheel="y5", nose_round=.18, tail_round=.12)),
 "Brutus Hustler":      ("lincoln_ls", "sedan", 4.93, 1.86, 1.45, 2.91, 0.92, 0.66, dict(rho=.5, ws=.35, rf=.49, rr=.70, bw=.86, deck=.69, tail_top=.64, ws_curve=.2, roof_drop=.01, wheel="spoke7",
        extras=[("grille_bars", -4, .40, .82, .38, "chrome")],
        decals=[F("headlight", rrect(.74, .68, .36, .22, .2), 2), F("grille", rrect(0, .61, .44, .36, .15)), F("chrome", rrect(0, .61, .50, .42, .15), .5),
                F("trim", rrect(0, .22, 1.2, .12, .5)), P("taillight", .965, 1.0, (.24, .50), (.24, .50)),
                R("taillight", rrect(.80, .66, .24, .36, .15)), R("chrome", rrect(0, .74, 1.1, .05, .2), 2)])),
 "Brutus Miami":         ("cadillac_seville_sts", "lux", 5.10, 1.90, 1.40, 2.85, 1.05, 0.68, dict(rho=.55, nose_top=.44, hood_f=.55, ws=.37, rf=.52, rr=.63, bw=.91, rear_curve=.45, deck=.70, tail_top=.66, side_glass_end=.25, wheel="multi",
        decals=[F("headlight", rrect(.76, .66, .28, .34, .3), 2), F("grille", rrect(0, .60, .66, .34, .1)), F("chrome", rrect(0, .60, .72, .40, .1), .5),
                F("trim", rrect(0, .20, 1.4, .14, .3)), P("taillight", .955, 1.0, (.24, .80), (.24, .82)), R("taillight", rrect(.89, .64, .12, .52, .3)),
                R("chrome", rrect(0, .74, 1.4, .04, .2), 2)])),
 "Kuro Vault":           ("lexus_ls400", "lux", 4.99, 1.83, 1.42, 2.85, 0.98, 0.66, dict(rho=.75, ws=.34, rf=.49, rr=.70, bw=.86, wheel="spoke7",
        extras=[("grille_bars", 3, .44, .80, .25, "trim")],
        decals=[F("headlight", rrect(.74, .70, .40, .18, .5), 2), F("chrome", rrect(0, .62, .50, .38, .25), 1), F("trim", rrect(0, .22, 1.3, .12, .5)),
                R("taillight", rrect(.62, .70, .64, .17, .3)), R("chrome", rrect(.16, .70, .32, .17, .3)), R("chrome", rrect(.45, .56, .90, .03, .2), 2)])),
 # 1997 Q45t (Y33): wide one-piece rectangular headlamps with amber corners, upright chrome
 # waterfall grille, full-width tail lamps with a centre garnish, small boot spoiler.
 "Zenith Diplomat":      ("infiniti_q45t_1997", "lux", 5.00, 1.82, 1.45, 2.83, 1.00, 0.66, dict(rho=.55, ws=.35, rf=.47, rr=.73, bw=.85, roof_drop=0.0, deck=.68, tail_top=.64, ws_curve=.2, wheel="multi",
        extras=["ducktail", ("grille_bars", -4, .50, .74, .125, "chrome")],
        decals=[F("chrome", rrect(.69, .685, .60, .29, .3), 1), F("headlight", rrect(.635, .685, .45, .24, .35), 2), F("lit:e0861c", rrect(.91, .685, .09, .24, .3), 2),
                F("chrome", rrect(0, .62, .36, .36, .12), 1), F("grille", rrect(0, .62, .30, .30, .12), 2), F("trim", rrect(0, .22, 1.3, .12, .3)),
                R("taillight", rrect(.66, .68, .62, .23, .15)), R("lit:5c0606", rrect(0, .68, .36, .19, .15), 1), R("chrome", rrect(0, .79, 1.6, .025, .2), 2),
                R("lit:e0861c", rrect(.86, .68, .14, .23, .15), 2)])),
 # 2006 Infiniti G35 saloon: short overhangs on a long wheelbase, arched cabin set well back, short high boot, L-shaped lamps
 # and upright tail lamps. Own face: a slim full-width slot with level bars; no arched grille, no badge.
 "Zenith Trumpet":    ("infiniti_g35_2006", "sedan", 4.74, 1.753, 1.465, 2.85, 0.80, 0.69, dict(rho=.58, tumble=.28, ws=.335, rf=.475, rr=.735, bw=.895, ws_curve=.38, rear_curve=.20, roof_drop=.045, roof_crown=.025, side_glass_end=.50, nose_top=.53, hood_f=.59, hood_u=.055, hood_ridge=.03, cowl=.655, belt_r=.695,
        deck=.745, tail_top=.71, nose_round=.10, tail_round=.07, nose_pinch=.08, tail_pinch=.05, flare=.026, flare_r=1.2, waist=.012, frame_tag="trim", chin="paint", dark_rocker=True, wheel="spoke5", tire_w=.29, extras=[("grille_bars", 2, .58, .69, .30, "chrome"), ("exhaust", 2, .32, .08)],
        decals=[F("trim", [(.48, .58), (.97, .56), (.985, .86), (.80, .81), (.50, .70)], 1), F("headlight", [(.51, .60), (.955, .58), (.97, .84), (.81, .785), (.53, .68)], 2), F("lit:ffffff", ellipse(.62, .645, .12, .08, 12), 3), F("lit:ffffff", ellipse(.82, .67, .13, .12, 14), 3), F("lit:e0861c", rrect(.885, .78, .06, .05, .4), 3),
                F("chrome", rrect(0, .635, .74, .15, .25), 1), F("grille", rrect(0, .635, .69, .11, .25), 2), F("grille", rrect(0, .27, .98, .20, .25), 2), F("trim", rrect(.76, .27, .26, .14, .3), 1), F("lit:fff2c8", ellipse(.76, .27, .13, .10, 12), 2),
                P("taillight", .955, 1.0, (.30, .44), (.30, .44)),
                R("taillight", [(.70, .52), (.95, .50), (.95, .90), (.76, .90)], 1), R("lit:ff4040", rrect(.84, .79, .13, .12, .3), 2), R("lit:ffffff", rrect(.83, .62, .14, .07, .3), 2), R("chrome", rrect(0, .72, .60, .03, .3), 1), R("trim", rrect(0, .20, 1.45, .17, .3), 1)])),
 "Brutus Matador II":    ("ford_taurus_sho_2011", "lux", 5.15, 1.94, 1.54, 2.87, 1.05, 0.71, dict(rho=.62, nose_round=.08, tail_round=.08, nose_top=.60, hood_f=.58, hood_u=.035, cowl=.64, plate_y=.28,
        belt_r=.71, deck=.71, tail_top=.67, tail_bot=.24, ws=.34, rf=.47, rr=.72, bw=.87, rear_curve=.30, ws_curve=.30, roof_drop=.05, tumble=.24,
        glass_top=.86, sill=.17, nose_pinch=.07, tail_pinch=.05, wheel="spoke5", tire_w=.26, extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", rrect(.68, .72, .46, .20, .45), 1), F("headlight", rrect(.68, .72, .41, .15, .45), 2),
                F("chrome", rrect(0, .56, .70, .44, .22), 1), F("grille", rrect(0, .56, .63, .37, .22), 2),
                F("grille", rrect(0, .22, .95, .14, .4), 2), F("trim", rrect(.76, .26, .13, .08, .4), 3), F("trim", rrect(0, .10, 1.4, .08, .4)),
                P("taillight", .958, 1.0, (.30, .48), (.30, .50)),
                R("taillight", rrect(.70, .68, .44, .18, .35)), R("chrome", rrect(0, .69, .40, .05, .3), 1), R("trim", rrect(0, .16, 1.5, .12, .3))])),
 # 2003 Saab 9-5 Aero saloon: long arched cabin, deep wraparound screen, high boot, low skirts. Own face: a plain
 # slim grille with level bars between one-piece lamps; no split or winged grille, no badge.
 "Strandberg Turbo":     ("saab_95_aero_2003", "sedan", 4.83, 1.79, 1.45, 2.70, 0.97, 0.65, dict(rho=.62, tumble=.30, ws=.325, rf=.475, rr=.715, bw=.875, rear_curve=.24, ws_curve=.42, roof_drop=.04, roof_crown=.02, side_glass_end=.48, pillars=[(.690, .011, "trim")],
        nose_top=.535, hood_f=.585, hood_u=.05, hood_ridge=.02, cowl=.65, belt_r=.695, deck=.735, tail_top=.71, nose_round=.13, tail_round=.09, nose_pinch=.11, tail_pinch=.06, sill=.11, flare=.014,
        frame_tag="trim", chin="paint", rear_chin="paint", dark_rocker=True, belt_strip="trim", wheel="spoke5", tire_w=.25, plate_y=.37, extras=[("exhaust", 1, .32, .07, .026)],
        decals=[F("trim", [(.37, .60), (.93, .61), (.955, .74), (.91, .85), (.42, .82)], 1), F("headlight", [(.395, .62), (.915, .63), (.935, .74), (.895, .83), (.44, .80)], 2),
                F("lit:ffffff", ellipse(.55, .715, .15, .13, 14), 3), F("lit:ffffff", ellipse(.74, .73, .15, .13, 14), 3), F("lit:e0861c", rrect(.88, .735, .05, .13, .3), 3),
                F("chrome", rrect(0, .715, .58, .17, .35), 1), F("grille", rrect(0, .715, .53, .125, .3), 2), F("chrome", rrect(0, .715, .52, .018, .3), 3),
                F("grille", rrect(0, .29, .86, .18, .35), 2), F("grille", rrect(.72, .29, .26, .15, .4), 2), F("lit:f2f5fa", ellipse(.72, .29, .11, .09, 12), 3), F("trim", rrect(0, .09, 1.6, .07, .4)),
                P("trim", .31, .69, (.13, .17), (.13, .17)),
                R("taillight", [(.50, .60), (.95, .58), (.95, .84), (.54, .82)], 1), R("lit:ff5a4a", rrect(.84, .75, .18, .09, .3), 2), R("lit:ffffff", rrect(.64, .68, .15, .09, .3), 2), R("lit:e0861c", rrect(.85, .645, .16, .06, .3), 2),
                R("chrome", rrect(0, .80, .78, .03, .3), 1), R("trim", rrect(0, .36, 1.9, .05, .2), 1), R("trim", rrect(0, .15, 1.4, .13, .3), 1)])),
 # 2003 Volkswagen Passat B5.5 2.5 TDI V6: arched roof, short even overhangs, tidy rounded ends. Own face: two-bar
 # slot and lamps with one big and one small reflector; no round badge.
 "Schroder 4Terrain":   ("vw_passat_tdi_2003", "sedan", 4.70, 1.746, 1.462, 2.703, 0.93, 0.645, dict(rho=.75, tumble=.32, ws=.315, rf=.47, rr=.70, bw=.865, ws_curve=.45, rear_curve=.28, roof_drop=.055, roof_crown=.02, side_glass_end=.42, pillars=[(.705, .011, "trim")],
        nose_top=.55, hood_f=.60, hood_u=.05, cowl=.655, belt_r=.69, deck=.725, tail_top=.69, nose_round=.12, tail_round=.09, nose_pinch=.10, tail_pinch=.06, sill=.145, flare=.016,
        frame_tag="chrome", glass_top=.90, chin="paint", rear_chin="paint", dark_rocker=True, wheel="multi", tire_w=.23, plate_y=.38, extras=[("exhaust", 1, .34, .065, .024)],
        decals=[F("chrome", [(.41, .585), (.93, .595), (.955, .72), (.93, .84), (.44, .825)], 1), F("headlight", [(.43, .605), (.915, .615), (.935, .72), (.91, .82), (.46, .805)], 2),
                F("chrome", ellipse(.74, .715, .17, .16, 16), 3), F("lit:ffffff", ellipse(.74, .715, .13, .12, 14), 4), F("chrome", ellipse(.56, .71, .12, .11, 14), 3), F("lit:ffffff", ellipse(.56, .71, .08, .075, 12), 4), F("lit:e0861c", rrect(.88, .72, .05, .14, .3), 3),
                F("chrome", rrect(0, .705, .72, .22, .2), 1), F("grille", rrect(0, .705, .67, .175, .18), 2), F("chrome", rrect(0, .74, .66, .02, .3), 3), F("chrome", rrect(0, .67, .66, .02, .3), 3),
                F("trim", rrect(0, .43, 1.9, .05, .2), 1), F("chrome", rrect(0, .435, 1.84, .014, .2), 2), F("grille", rrect(0, .27, 1.0, .15, .3), 2), F("headlight", ellipse(.74, .27, .13, .11, 12), 2), F("trim", rrect(0, .10, 1.5, .08, .4)),
                P("trim", .31, .69, (.16, .205), (.16, .205)), P("chrome", .31, .69, (.178, .188), (.178, .188), 1.0),
                R("taillight", rrect(.77, .68, .36, .31, .25), 1), R("lit:ff5a4a", ellipse(.77, .745, .15, .12, 14), 2), R("lit:ffffff", ellipse(.70, .625, .09, .075, 12), 2), R("lit:e0861c", ellipse(.85, .625, .09, .075, 12), 2),
                R("trim", rrect(0, .41, 1.9, .05, .2), 1), R("chrome", rrect(0, .415, 1.84, .014, .2), 2), R("trim", rrect(0, .16, 1.4, .12, .3), 1)])),
 # 2005 Peugeot 607 2.7 HDi: long French saloon, narrow lamps swept up onto the wings, high rounded tail. Own face:
 # a slim upper slot and a wide low intake; no lion, no badge.
 "Sochaux Mistral":     ("peugeot_607", "sedan", 4.90, 1.84, 1.46, 2.80, 1.00, 0.67, dict(rho=.78, tumble=.33, ws=.315, rf=.47, rr=.70, bw=.885, ws_curve=.45, rear_curve=.30, roof_drop=.05, roof_crown=.02, side_glass_end=.44, pillars=[(.708, .011, "chrome")],
        nose_top=.51, hood_f=.59, hood_u=.05, hood_ridge=.025, cowl=.66, belt_r=.695, deck=.735, tail_top=.70, nose_round=.15, tail_round=.10, nose_pinch=.14, tail_pinch=.08, flare=.016,
        frame_tag="chrome", glass_top=.90, chin="paint", rear_chin="paint", dark_rocker=True, wheel="spoke7", tire_w=.25, plate_y=.40, extras=[("exhaust", 1, .34, .065, .026)],
        decals=[F("trim", [(.36, .62), (.93, .67), (.955, .90), (.84, .88), (.40, .77)], 1), F("headlight", [(.385, .64), (.915, .69), (.935, .875), (.84, .86), (.42, .755)], 2),
                F("lit:ffffff", ellipse(.56, .725, .14, .095, 14), 3), F("lit:ffffff", ellipse(.74, .765, .14, .105, 14), 3), F("lit:e0861c", rrect(.885, .79, .05, .10, .3), 3),
                N("trim", .070, (.68, .90), (.86, .95)), N("headlight", .060, (.70, .88), (.865, .94)),
                F("chrome", rrect(0, .72, .50, .075, .5), 1), F("grille", rrect(0, .72, .46, .045, .5), 2),
                F("grille", [(-.62, .24), (.62, .24), (.54, .46), (-.54, .46)], 2), F("chrome", rrect(0, .35, 1.10, .016, .3), 3), F("trim", rrect(.80, .33, .20, .14, .4), 1), F("lit:f2f5fa", ellipse(.80, .33, .12, .09, 12), 2), F("trim", rrect(0, .11, 1.4, .08, .4)),
                P("chrome", .31, .69, (.155, .172), (.155, .172)),
                R("taillight", [(.46, .62), (.95, .64), (.95, .87), (.50, .80)], 1), R("lit:ff5a4a", rrect(.80, .78, .24, .07, .3), 2), R("lit:ffffff", rrect(.62, .69, .18, .07, .3), 2), R("lit:e0861c", rrect(.85, .69, .15, .06, .3), 2),
                R("chrome", rrect(0, .71, .80, .03, .3), 1), R("trim", rrect(0, .17, 1.4, .12, .4), 1)])),
 # 2003 Chevrolet Silverado SS: lowered extended-cab street pickup, all in body colour, 20" wheels. Own face: one wide
 # dark opening with two body-colour bars and upright square lamps; no cross bar, no badge.
 "Brutus Haymaker":     ("chevrolet_silverado_ss_2003", "pickup", 5.78, 1.99, 1.80, 3.645, 0.97, 0.78, dict(rho=.32, tumble=.17, sill=.165, nose_bot=.145, tail_bot=.20, ws=.285, rf=.360, rr=.555, bw=.585, rear_end=.95, roof_drop=.012, ws_curve=.25, side_glass_end=0.0, bpillar=.475,
        doors=2, pillars=[(.562, .010, "paint")], nose_top=.575, hood_f=.625, hood_u=.045, hood_ridge=.03, cowl=.65, belt_r=.645, deck=.645, tail_top=.645, nose_round=.075, tail_round=.03, nose_pinch=.06, tail_pinch=.012,
        bed=(.615, .972), bed_depth=.19, lift=False, flare=.026, flare_f=1.1, flare_r=1.1, chin="paint", rear_chin="paint", dark_rocker=True, frame_tag="trim", wheel="spoke5", tire_w=.33, plate_y=.24, extras=[("exhaust", 1, .34, .08, .034)],
        decals=[F("trim", rrect(0, .70, 1.10, .33, .10), 1), F("grille", rrect(0, .70, 1.05, .285, .08), 2), F("paint", rrect(0, .755, 1.05, .028, .1), 3), F("paint", rrect(0, .645, 1.05, .028, .1), 3),
                F("trim", rrect(.755, .70, .38, .33, .10), 1), F("headlight", rrect(.745, .765, .33, .155, .12), 2), F("headlight", rrect(.745, .605, .33, .105, .12), 2), F("lit:ffffff", rrect(.72, .765, .19, .105, .3), 3), F("lit:ffffff", rrect(.72, .605, .19, .06, .3), 3), F("lit:e0861c", rrect(.885, .605, .06, .09, .2), 3), F("lit:e0861c", rrect(.885, .765, .06, .13, .2), 3),
                F("grille", rrect(0, .27, 1.20, .17, .2), 2), F("trim", rrect(.78, .27, .22, .13, .4), 1), F("lit:f2f5fa", ellipse(.78, .27, .13, .09, 14), 2),
                P("taillight", .982, 1.0, (.34, .60), (.34, .60)), P("trim", .30, .565, (.16, .20), (.16, .20)),
                R("taillight", rrect(.90, .68, .15, .44, .12), 1), R("lit:ffffff", rrect(.90, .68, .11, .08, .2), 2), R("lit:ff5a4a", rrect(.90, .80, .11, .10, .2), 2),
                R("trim", rrect(0, .80, .26, .06, .4), 1), R("trim", rrect(0, .20, 1.7, .10, .2), 1)])),
 "Hoshi Orion":          ("subaru_legacy_gt", "sedan", 4.67, 1.73, 1.43, 2.67, 0.92, 0.63, dict(rho=.72, nose_round=.12, tail_round=.12, nose_top=.53, hood_f=.56, hood_u=.04, cowl=.63, plate_y=.40,
        belt_r=.66, deck=.68, tail_top=.63, ws=.35, rf=.50, rr=.73, bw=.86, rear_curve=.35, ws_curve=.35, roof_drop=.03, tumble=.30, nose_pinch=.10, tail_pinch=.07,
        wheel="spoke5", tire_w=.24, extras=[("scoop", True), ("exhaust", 2, .30, .07)],
        decals=[F("chrome", [(.40, .62), (.94, .58), (.92, .76), (.50, .78)], 1), F("headlight", [(.44, .64), (.90, .61), (.88, .74), (.52, .75)], 2), F("lit:e0861c", rrect(.86, .64, .05, .06, .4), 3),
                F("chrome", [(-.30, .50), (.30, .50), (.36, .62), (.26, .70), (-.26, .70), (-.36, .62)], 1), F("grille", [(-.26, .53), (.26, .53), (.31, .62), (.23, .67), (-.23, .67), (-.31, .62)], 2),
                F("chrome", rrect(0, .60, .66, .03, .3), 3), F("chrome", ellipse(0, .60, .11, .08, 12), 4),
                F("grille", rrect(0, .23, .70, .15, .4), 2), F("headlight", ellipse(.74, .24, .09, .09, 10), 3), F("trim", rrect(.74, .24, .15, .14, .6), 2), F("trim", rrect(0, .09, 1.4, .07, .4)),
                P("taillight", .955, 1.0, (.30, .50), (.30, .52)),
                R("taillight", [(.40, .58), (.96, .56), (.96, .78), (.56, .76)]), R("chrome", ellipse(.78, .67, .14, .12, 12), 2), R("lit:5c0606", ellipse(.78, .67, .10, .08, 10), 3),
                R("chrome", rrect(0, .68, .40, .04, .3), 2), R("trim", rrect(0, .16, 1.5, .12, .3))])),
 # 1997 targa sports coupe: roof panel off over the front seats, body-coloured roll hoop, fixed roof and hatch glass over the
 # two rear seats. Low wedge nose with slim lamps and one wide intake; square tail with separate lamp blocks and a lip.
 "Schroder Comet":    ("porsche_911_targa_1997", "coupe", 4.245, 1.735, 1.28, 2.272, 0.94, 0.64, dict(rho=.72, tumble=.34, ws=.325, rf=.435, rr=.690, bw=.895, ws_curve=.12, rear_curve=.22, roof_drop=.03, side_glass_end=.40,
        nose_top=.43, hood_f=.56, hood_u=.06, fender=.030, fender_base=.01, cowl=.66, belt_r=.70, deck=.70, tail_top=.685, nose_round=.15, tail_round=.09, nose_pinch=.13, tail_pinch=.07, sill=.12, flare=.030, flare_f=.8, flare_r=1.2, waist=.012,
        targa=(.437, .590, .635), cockpit=(.365, .760), bed=(.365, .760), bed_depth=.24, rear_seats=True, seat_drop=.02, seat_tag="col:8f6f4e", glass_top=.88, chin="trim", rear_chin="trim", dark_rocker=True, wheel="spoke5", tire_w=.27, extras=[("exhaust", 2, .32, .06, .026)],
        decals=[F("grille", rrect(0, .30, 1.10, .26, .25), 1), F("trim", rrect(0, .30, 1.06, .03, .3), 2),
                F("headlight", [(.50, .66), (.97, .62), (.97, .84), (.50, .80)], 1), F("lit:ffffff", rrect(.64, .73, .15, .10, .3), 2), F("lit:ffffff", rrect(.81, .73, .11, .10, .3), 2), F("lit:e0861c", rrect(.93, .73, .06, .14, .2), 2),
                F("lit:f2f5fa", rrect(.76, .30, .17, .13, .3), 2),
                R("trim", rrect(.70, .70, .50, .25, .2), 1), R("taillight", rrect(.80, .70, .25, .19, .2), 2), R("taillight", rrect(.56, .735, .17, .11, .2), 2), R("lit:ffffff", rrect(.56, .64, .17, .06, .2), 2), R("lit:e0861c", rrect(.80, .635, .25, .05, .2), 3),
                R("trim", rrect(0, .18, 1.5, .18, .3), 1)])),
 "Strandberg Brick":  ("volvo_850r", "wagon", 4.71, 1.76, 1.43, 2.66, 0.92, 0.64, dict(wheel="spoke5", grille="wide")),
 # 2002 Nissan Maxima SE: rounded front-drive saloon with a long bow of a roof, big swept one-piece lamps and tall corner
 # tail lamps. Own face: a wide low slot with plain level bars; no badge.
 "Zenith Centerback":      ("nissan_maxima_2002", "sedan", 4.87, 1.785, 1.435, 2.75, 0.96, 0.67, dict(rho=.72, tumble=.30, ws=.335, rf=.475, rr=.695, bw=.885, ws_curve=.42, rear_curve=.22, roof_drop=.05, roof_crown=.025, side_glass_end=.48, nose_top=.52, hood_f=.575, hood_u=.055, hood_ridge=.02, cowl=.65, belt_r=.685,
        deck=.725, tail_top=.69, nose_round=.13, tail_round=.10, nose_pinch=.10, tail_pinch=.07, flare=.016, frame_tag="trim", chin="paint", dark_rocker=True, wheel="spoke7", tire_w=.26, extras=[("grille_bars", 2, .56, .70, .28), ("exhaust", 2, .32, .07)],
        decals=[F("trim", [(.42, .56), (.92, .60), (.97, .84), (.76, .82), (.48, .72)], 1), F("headlight", [(.45, .585), (.89, .62), (.94, .81), (.77, .79), (.50, .70)], 2), F("lit:ffffff", ellipse(.60, .665, .12, .10, 14), 3), F("lit:ffffff", ellipse(.77, .705, .14, .13, 14), 3), F("lit:e0861c", rrect(.90, .72, .045, .10, .4), 3),
                F("chrome", rrect(0, .63, .66, .18, .4), 1), F("grille", rrect(0, .63, .61, .14, .4), 2), F("grille", rrect(0, .25, 1.05, .16, .4), 2), F("lit:fff2c8", ellipse(.74, .25, .15, .11, 14), 2),
                P("taillight", .945, 1.0, (.30, .44), (.30, .44)),
                R("taillight", [(.62, .54), (.96, .52), (.96, .90), (.78, .88), (.66, .74)], 1), R("lit:ffffff", ellipse(.74, .64, .11, .10, 12), 2), R("lit:e0861c", ellipse(.86, .78, .12, .11, 12), 2), R("trim", rrect(0, .21, 1.4, .10, .3), 1)])),
 "Zenith Horizon":       ("nissan_350z", "coupe", 4.31, 1.82, 1.32, 2.65, 0.85, 0.66, dict(ws=.36, rf=.52, rr=.60, bw=.87, rear_curve=.55, rho=.9, roof_drop=.07, wheel="spoke7", flare=.035, flare_r=2.0, tail_top=.62,
        decals=[P("headlight", .0, .13, (.30, .56), (.46, .56), .7), F("grille", rrect(0, .34, .80, .36, .6)),
                P("taillight", .955, 1.0, (.24, .74), (.30, .72)), R("taillight", rrect(.86, .70, .10, .40, .5))])),
 # 1988 BMW M3 (E30): small upright three-box coupe, big glass, squared blistered arches, high boot with a
 # tall wing, four round lamps in one black panel with a single slim bar (no kidneys), deep front bumper.
 "Eisenach Margay":      ("bmw_m3_e30", "coupe", 4.345, 1.68, 1.37, 2.565, 0.79, 0.63, dict(rho=.14, tumble=.20, ws=.345, rf=.465, rr=.69, bw=.80, rear_curve=.05, ws_curve=.10, roof_drop=.01, side_glass_end=.30, bpillar=.555,
        nose_top=.56, hood_f=.60, hood_u=.03, cowl=.64, belt_r=.65, deck=.72, tail_top=.70, nose_round=.04, tail_round=.03, nose_pinch=.04, tail_pinch=.02, sill=.12, flare=.055, flare_f=1.0, flare_r=1.2,
        wheel="multi", tire_w=.29, wing=(.925, .075, .055, .90), frame_tag="trim", belt_strip="trim", chin="paint", dark_rocker=True, extras=[("exhaust", 2, .30, .06)],
        decals=[F("trim", rrect(0, .70, 1.80, .32, .1), 1)] + [d for x in (.50, .76) for d in (F("chrome", ellipse(x, .70, .23, .27, 16), 2), F("lit:ffffff", ellipse(x, .70, .18, .21, 16), 3))] +
               [F("chrome", rrect(0, .70, .62, .035, .3), 2), F("trim", rrect(0, .47, 1.86, .045, .2), 1), F("lit:e0861c", rrect(.74, .385, .28, .08, .2), 2),
                F("grille", rrect(0, .22, 1.00, .20, .2), 2), F("lit:ffffff", rrect(.72, .22, .24, .12, .3), 2),
                P("trim", .33, .66, (.20, .25), (.20, .25)),
                P("taillight", .972, 1.0, (.27, .41), (.27, .41)),
                R("taillight", rrect(.70, .72, .50, .26, .1), 1), R("lit:e0861c", rrect(.86, .72, .15, .24, .1), 2), R("lit:ffffff", rrect(.52, .66, .13, .11, .1), 2),
                R("trim", rrect(0, .46, 1.86, .05, .2), 1), R("trim", rrect(0, .20, 1.5, .14, .2), 1)])),
 # 1997 Mercedes C 230 Kompressor (W202): upright compact saloon, one-piece rectangular lamps with amber corners,
 # ribbed three-corner tail lamps, body-coloured rubbing strip. Own face: plain wide level bars, no upright shell, no star.
 "Kronstadt Kompressor": ("mercedes_c230_w202", "box_sedan", 4.487, 1.72, 1.42, 2.69, 0.79, 0.63, dict(rho=.48, nose_top=.52, hood_f=.58, hood_u=.045, cowl=.64, belt_r=.67, deck=.69, tail_top=.655, ws=.345, rf=.475, rr=.715, bw=.86, ws_curve=.28, rear_curve=.18, roof_drop=.035, tumble=.28,
        nose_round=.08, tail_round=.08, nose_pinch=.05, tail_pinch=.05, side_glass_end=.40, frame_tag="trim", chin="paint", wheel="multi", tire_w=.25, extras=[("grille_bars", 3, .56, .76, .30), ("exhaust", 1, .34, .07, .03)],
        decals=[F("trim", rrect(.67, .67, .56, .27, .2), 1), F("headlight", rrect(.62, .67, .42, .22, .2), 2), F("lit:ffffff", rrect(.55, .67, .18, .16, .3), 3), F("lit:e0861c", rrect(.895, .67, .10, .22, .2), 2),
                F("chrome", rrect(0, .66, .68, .26, .15), 1), F("grille", rrect(0, .66, .63, .21, .15), 2), F("grille", rrect(0, .24, .90, .13, .3), 2), F("lit:ffffff", rrect(.68, .24, .20, .10, .3), 2),
                P("trim", .30, .69, (.20, .24), (.20, .24)), P("taillight", .965, 1.0, (.30, .42), (.30, .42)),
                R("taillight", [(.50, .56), (.96, .56), (.96, .88), (.78, .88)], 1), R("lit:e0861c", [(.80, .78), (.95, .78), (.95, .85), (.80, .85)], 2), R("lit:ffffff", rrect(.68, .61, .24, .06, .2), 2), R("trim", rrect(0, .26, 1.7, .05, .2), 1)])),
 # 2007 Volvo XC90 V8: tall soft-shouldered SUV in an urban body; short sloping nose, tall narrow lamps climbing
 # the rear pillars, dark lower cladding. Own face: a plain dark grille with thin level bars, no badge or slash.
 "Strandberg Colosso":   ("volvo_xc90", "suv", 4.807, 1.898, 1.74, 2.857, 0.92, 0.76, dict(rho=.62, tumble=.24, ws=.315, rf=.45, rr=.905, bw=.975, rear_end=.80, rear_curve=.02, ws_curve=.35, roof_drop=.03, side_glass_end=.55, bpillar=.525,
        pillars=[(.70, .012, "trim"), (.86, .012, "paint")], sill=.19, nose_bot=.17, tail_bot=.21, nose_top=.565, hood_f=.605, hood_u=.07, cowl=.655, belt_r=.675, deck=.67, tail_top=.655, nose_round=.14, tail_round=.09, nose_pinch=.12, tail_pinch=.05, flare=.018,
        frame_tag="trim", chin="paint", rear_chin="paint", dark_rocker=True, lower_tag="trim", wheel="spoke5", tire_w=.28, extras=["roof_rails", ("grille_bars", 3, .60, .80, .27, "chrome"), ("exhaust", 1, .34, .07, .03)],
        decals=[F("trim", [(.42, .58), (.90, .60), (.95, .72), (.91, .86), (.48, .82)], 1), F("headlight", [(.45, .60), (.885, .62), (.93, .72), (.895, .84), (.50, .80)], 2), F("lit:ffffff", ellipse(.60, .71, .18, .13, 14), 3), F("lit:ffffff", ellipse(.77, .73, .15, .13, 14), 3), F("lit:e0861c", rrect(.895, .74, .04, .11, .3), 3),
                F("chrome", rrect(0, .70, .64, .27, .3), 1), F("grille", rrect(0, .70, .58, .22, .28), 2), F("grille", rrect(0, .30, .90, .15, .3), 2), F("trim", rrect(0, .09, 1.9, .16, .3), 1), F("chrome", ellipse(.70, .31, .19, .14, 14), 2), F("lit:f2f5fa", ellipse(.70, .31, .13, .10, 14), 3),
                P("chrome", .33, .67, (.125, .145), (.125, .145)),
                R("taillight", [(.74, .50), (.95, .50), (.95, .97), (.80, .97)], 1), R("lit:ff5a4a", rrect(.875, .84, .10, .18, .3), 2), R("lit:ffffff", rrect(.86, .59, .12, .08, .3), 2), R("trim", rrect(0, .14, 1.9, .24, .2), 1), R("chrome", rrect(0, .72, .80, .03, .3), 1)])),
 "Kestrel Seabird":      ("lotus_exige_s", "mid", 3.80, 1.72, 1.16, 2.30, 0.75, 0.60, dict(ws=.30, rf=.48, rr=.58, bw=.84, wing=(.92, .10, .07, .92), wheel="spoke5")),
 "Kuro Serenity":        ("lexus_sc400", "coupe", 4.89, 1.80, 1.35, 2.69, 1.05, 0.64, dict(rho=1.0, rr=.63, bw=.88, rear_curve=.5, tail_top=.56, deck=.64, tail_round=.12, nose_round=.15, wheel="spoke7",
        decals=[P("headlight", .006, .07, (.30, .54), (.38, .52), .8), F("grille", rrect(0, .40, .60, .20, .5)),
                P("taillight", .965, 1.0, (.34, .44), (.34, .44)), R("taillight", rrect(0, .66, 1.80, .10, .5))])),
 "Kestrel Speedster":    ("morgan_aero_8", "roadster", 4.15, 1.77, 1.20, 2.53, 0.68, 0.64, dict(flare=.05, waist=.03, rho=1.0, nose_top=.40, hood_f=.50, cowl=.66, belt_r=.66, ws=.47, cockpit=(.52, .74), drive="R", bw=.74, wheel="multi", nose_round=.2, tail_round=.12,
        decals=[F("grille", ellipse(0, .40, .46, .40, 16)), F("chrome", ellipse(0, .40, .52, .46, 16), 0.5),
                F("chrome", ellipse(.60, .64, .36, .44, 14, -22), 1), F("headlight", ellipse(.60, .64, .30, .38, 14, -22), 2),
                F("trim", ellipse(.52, .62, .10, .13, 10), 3),
                P("taillight", .958, 1.0, (.22, .44), (.22, .46)), R("taillight", ellipse(.72, .68, .22, .26, 12))])),
 "Berkshire Blunt":      ("jaguar_s_type_r", "lux", 4.91, 1.82, 1.43, 2.91, 0.95, 0.68, dict(rho=1.0, nose_round=.16, nose_top=.42, hood_f=.55, fender=.035, fender_base=.0, rr=.66, bw=.84, rear_curve=.35, deck=.62, tail_top=.52, tail_round=.11, tail_pinch=.12,
        flare=.012, sill=.13, wheel="spoke5", tire_w=.26, extras=[("exhaust", 2, .30, .06)],
        decals=[F("headlight", ellipse(.58, .64, .15, .30, 14), 2), F("headlight", ellipse(.80, .64, .17, .33, 14), 2), F("chrome", ellipse(.58, .64, .19, .36, 14), 1), F("chrome", ellipse(.80, .64, .21, .39, 14), 1),
                F("chrome", ellipse(0, .46, .50, .48, 16), .5), F("grille", ellipse(0, .46, .45, .43, 16), 2),
                F("grille", rrect(0, .17, .60, .12, .5), 2), F("grille", rrect(.68, .19, .24, .14, .5), 2), F("trim", rrect(0, .09, 1.5, .07, .4)),
                R("taillight", rrect(.76, .60, .30, .24, .9)), R("chrome", rrect(0, .66, .9, .04, .2), 2), R("trim", rrect(0, .14, 1.5, .10, .3))])),
 "Bartoli Cruiser":      ("maserati_4200_gt", "gt", 4.52, 1.82, 1.31, 2.44, 0.95, 0.66, dict(rr=.68, bw=.83, rear_curve=.1, deck=.68, tail_top=.66, roof_drop=.02, wheel="spoke7", flare=.015, extras=[("exhaust", 2, .26, .06)],
        decals=[P("headlight", .006, .085, (.28, .58), (.34, .56), .8), F("grille", rrect(0, .40, .58, .36, .8)), F("chrome", rrect(0, .40, .64, .42, .8), .5),
                R("taillight", rrect(.86, .66, .10, .44, .5)), R("taillight", rrect(.74, .84, .30, .10, .5)), R("taillight", rrect(.74, .48, .30, .10, .5))])),
 "Kestrel Battleaxe":    ("tvr_sagaris", "gt", 4.05, 1.85, 1.20, 2.36, 0.85, 0.64, dict(ws=.43, rf=.58, rr=.63, bw=.86, rear_curve=.6, roof_drop=.07, wheel="race", flare=.04, wing=(.94, .02, .05, .7), extras=["side_exhaust"],
        decals=[P("headlight", .01, .08, (.36, .56), (.42, .54)), F("grille", rrect(0, .36, 1.1, .30, .5)),
                P("trim", .12, .16, (.62, .72), (.62, .72)), P("trim", .17, .21, (.62, .72), (.62, .72)), P("trim", .22, .26, (.62, .72), (.62, .72)), P("trim", .27, .31, (.62, .72), (.62, .72)),
                P("trim", .14, .28, (.84, .92), (.84, .92)), ("fvent", "trim", .002, .03, .20, .44), ("fvent", "trim", .035, .03, .20, .44),
                R("taillight", ellipse(.66, .70, .14, .24, 12)), R("taillight", ellipse(.84, .70, .14, .24, 12))])),
 # 1999 Audi S3: tidy three-door hatch; upright rounded nose, clear one-piece lamps, slim barred grille, wide plain lower
 # intake with round fogs, swollen arches, small upright tail lamps, short roof spoiler, twin tips on the left.
 "Schroder Compaque":    ("audi_s3_8l", "hatch", 4.152, 1.763, 1.415, 2.513, 0.86, 0.645, dict(doors=2, rho=.70, tumble=.30, ws=.330, rf=.500, rr=.860, bw=.965, rear_end=.70, rear_curve=.14, ws_curve=.36, roof_drop=.045, side_glass_end=.04,
        nose_top=.55, hood_f=.61, hood_u=.05, cowl=.67, belt_r=.70, deck=.72, tail_top=.69, nose_round=.13, tail_round=.10, nose_pinch=.10, tail_pinch=.07, bpillar=.600,
        sill=.12, flare=.034, wheel="y5", tire_w=.27, chin="paint", dark_rocker=True, frame_tag="trim", extras=[("exhaust", 1, .34, .07, .030), ("roof_wing", "paint", "rr", .74)],
        decals=[F("trim", [(.40, .61), (.90, .59), (.95, .70), (.92, .84), (.44, .82)], 1), F("headlight", [(.43, .63), (.885, .61), (.93, .70), (.90, .82), (.47, .80)], 2), F("lit:ffffff", ellipse(.58, .715, .16, .13, 14), 3), F("lit:ffffff", ellipse(.75, .72, .15, .13, 14), 3), F("lit:e0861c", rrect(.875, .72, .06, .13, .3), 3),
                F("chrome", rrect(0, .715, .74, .20, .25), 1), F("grille", rrect(0, .715, .69, .155, .22), 2), F("trim", rrect(0, .715, .69, .02, .2), 3),
                F("grille", rrect(0, .28, 1.20, .19, .3), 2), F("trim", ellipse(.76, .28, .21, .17, 14), 2), F("lit:f2f5fa", ellipse(.76, .28, .14, .12, 14), 3),
                P("trim", .32, .68, (.14, .17), (.14, .17)), P("taillight", .955, 1.0, (.28, .42), (.28, .42)),
                R("taillight", [(.66, .56), (.95, .54), (.95, .86), (.70, .86)], 1), R("lit:e0861c", rrect(.82, .79, .22, .07, .2), 2), R("lit:ffffff", rrect(.80, .63, .18, .06, .2), 2),
                R("trim", rrect(0, .20, 1.4, .13, .4), 1)])),
 # 2006 Pontiac GTO: smooth rounded coupe; twin oval nostrils, swept clear lamps, twin bonnet scoops, deep lower mouth,
 # plain flanks, high boot with low spoiler, wide wedge tail lamps, twin tips.
 "Brutus Swinger":     ("pontiac_gto_2006", "coupe", 4.82, 1.842, 1.394, 2.788, 0.92, 0.68, dict(rho=.75, tumble=.32, ws=.335, rf=.480, rr=.655, bw=.835, ws_curve=.36, rear_curve=.20, roof_drop=.040, side_glass_end=.24,
        nose_top=.54, hood_f=.61, hood_u=.06, hood_ridge=.020, cowl=.67, belt_r=.70, deck=.735, tail_top=.69, nose_round=.16, tail_round=.10, nose_pinch=.13, tail_pinch=.07, sill=.12, flare=.026, flare_f=.9, flare_r=1.3, waist=.012,
        frame_tag="trim", chin="paint", dark_rocker=True, wheel="spoke5", tire_w=.30, extras=["ducktail", ("exhaust", 2, .32, .08, .032)],
        decals=[F("trim", [(.46, .60), (.92, .58), (.95, .70), (.91, .84), (.56, .81)], 1), F("headlight", [(.49, .62), (.90, .60), (.93, .70), (.895, .82), (.58, .79)], 2), F("lit:ffffff", ellipse(.63, .705, .15, .13, 14), 3), F("lit:ffffff", ellipse(.79, .71, .14, .13, 14), 3), F("lit:e0861c", rrect(.895, .70, .05, .12, .3), 3),
                F("grille", ellipse(.225, .69, .36, .16, 18), 2), F("chrome", ellipse(.225, .69, .39, .19, 18), 1),
                F("grille", [(-.48, .15), (.48, .15), (.56, .40), (-.56, .40)], 2), F("grille", rrect(.75, .28, .26, .17, .3), 2), F("lit:f2f5fa", ellipse(.77, .28, .13, .11, 12), 3),
                P("trim", .215, .275, (.72, .82), (.73, .82)), P("taillight", .955, 1.0, (.29, .42), (.29, .42)),
                R("taillight", [(.42, .62), (.95, .56), (.95, .84), (.50, .80)], 1), R("lit:ff5a4a", ellipse(.80, .70, .15, .15, 14), 2), R("lit:ffffff", rrect(.56, .70, .13, .09, .3), 2),
                R("trim", rrect(0, .20, 1.5, .16, .3), 1)])),
 # 2009 Jaguar XFR: big four-door with a coupe's roof; high short boot, twin-lobe lamps under a creased bonnet, upright rounded
 # mesh mouth, deep bumper with side intakes, bright vent behind the front wheel, slim wide tail lamps and a bright boot strip.
 "Berkshire Blunt II":    ("jaguar_xfr_2010", "lux", 4.961, 1.877, 1.46, 2.909, 0.90, 0.71, dict(rho=.85, tumble=.36, ws=.330, rf=.480, rr=.660, bw=.890, ws_curve=.46, rear_curve=.26, roof_drop=.050, side_glass_end=.38, bpillar=.56,
        nose_top=.56, hood_f=.615, hood_u=.06, hood_ridge=.032, cowl=.68, belt_r=.715, deck=.745, tail_top=.70, nose_round=.17, tail_round=.10, nose_pinch=.15, tail_pinch=.09, sill=.11, flare=.022, waist=.018, glass_top=.90,
        frame_tag="chrome", chin="paint", dark_rocker=True, wheel="twin", tire_w=.31, extras=[("exhaust", 2, .32, .08, .032)],
        decals=[F("trim", peanut((.79, .745, .29, .29), (.53, .70, .26, .21)), 1), F("headlight", peanut((.79, .745, .25, .25), (.53, .70, .22, .17)), 2), F("lit:ffffff", ellipse(.79, .745, .15, .15, 14), 3), F("lit:ffffff", ellipse(.53, .70, .11, .10, 14), 3),
                N("trim", .070, (.62, .86), (.80, .92)), N("headlight", .060, (.64, .84), (.80, .905)), N("lit:e0861c", .030, (.66, .71), (.72, .76)),
                F("chrome", rrect(0, .66, .60, .40, .45), 1), F("grille", rrect(0, .66, .54, .345, .45), 2), F("col:3c3f43", rrect(0, .70, .54, .012, .1), 3), F("col:3c3f43", rrect(0, .62, .54, .012, .1), 3),
                F("grille", rrect(0, .24, .74, .19, .4), 2), F("grille", [(.50, .14), (.90, .20), (.88, .40), (.60, .33)], 2), F("chrome", [(.55, .225), (.88, .285), (.88, .31), (.56, .25)], 3),
                P("trim", .17, .24, (.72, .78), (.72, .78)), ("fvent", "chrome", .004, .040, .36, .42), P("trim", .31, .70, (.29, .305), (.36, .375)), P("taillight", .945, 1.0, (.33, .40), (.29, .42)),
                R("taillight", [(.46, .64), (.95, .58), (.95, .86), (.50, .82)], 1), R("lit:ff4040", [(.52, .70), (.91, .66), (.91, .70), (.52, .74)], 2), R("lit:ffffff", rrect(.72, .785, .24, .04, .3), 2),
                R("chrome", rrect(0, .73, .92, .045, .3), 2), R("trim", rrect(0, .18, 1.5, .18, .4), 1)])),
 # 2002 Volkswagen Golf GT TDI: upright five-door hatch with thick rear pillars and short overhangs. Own face: lamps
 # with one big and one small reflector under clear glass, two-bar slot; no badge.
 "Schroder Smokescreen": ("vw_golf_mk4", "hatch", 4.149, 1.735, 1.444, 2.511, 0.86, 0.635, dict(rho=.66, tumble=.28, ws=.330, rf=.490, rr=.850, bw=.968, rear_end=.70, rear_curve=.06, ws_curve=.34, roof_drop=.035, side_glass_end=.06,
        nose_top=.56, hood_f=.62, hood_u=.05, cowl=.67, belt_r=.69, deck=.71, tail_top=.68, nose_round=.12, tail_round=.10, nose_pinch=.09, tail_pinch=.07, sill=.135, flare=.022, pillars=[(.810, .070, "paint")],
        wheel="multi", tire_w=.24, chin="paint", rear_chin="paint", dark_rocker=True, frame_tag="trim", extras=[("exhaust", 1, .34, .07, .026), ("roof_wing", "paint", "rr", .70)],
        decals=[F("trim", [(.44, .60), (.93, .59), (.955, .72), (.93, .84), (.46, .83)], 1), F("headlight", [(.465, .62), (.915, .61), (.935, .72), (.91, .82), (.485, .81)], 2), F("chrome", ellipse(.76, .715, .18, .17, 16), 3), F("lit:ffffff", ellipse(.76, .715, .13, .12, 14), 4), F("lit:ffffff", ellipse(.58, .71, .10, .10, 12), 3), F("lit:e0861c", rrect(.58, .635, .14, .035, .3), 4),
                F("chrome", rrect(0, .715, .82, .17, .2), 1), F("grille", rrect(0, .715, .78, .135, .18), 2), F("trim", rrect(0, .74, .76, .02, .3), 3), F("trim", rrect(0, .69, .76, .02, .3), 3),
                F("trim", rrect(0, .44, 1.9, .06, .2), 1), F("grille", rrect(0, .27, 1.1, .14, .3), 2), F("lit:f2f5fa", ellipse(.74, .27, .14, .11, 12), 2), P("trim", .30, .70, (.17, .22), (.17, .22)), P("taillight", .968, 1.0, (.28, .42), (.28, .42)),
                R("taillight", [(.70, .55), (.95, .53), (.95, .90), (.76, .90)], 1), R("lit:ff5a4a", ellipse(.85, .80, .14, .13, 14), 2), R("lit:ffffff", rrect(.84, .605, .13, .07, .3), 2), R("lit:e0861c", rrect(.84, .69, .14, .05, .3), 2),
                R("trim", rrect(0, .36, 1.9, .05, .2), 1), R("trim", rrect(0, .18, 1.4, .13, .3), 1)])),
 # 1986 Volvo 740 Turbo: a brick with a nearly upright rear window, flat bonnet and black belt-line bumpers. Own face:
 # wide square lamps beside a plain barred grille; no diagonal bar, no badge.
 "Strandberg Artifact": ("volvo_740_turbo", "box_sedan", 4.785, 1.76, 1.43, 2.77, 0.88, 0.63, dict(rho=.12, tumble=.20, ws=.345, rf=.455, rr=.735, bw=.795, ws_curve=.05, rear_curve=.0, roof_drop=.0, roof_crown=.010, side_glass_end=.10, pillars=[(.700, .012, "trim")],
        nose_top=.575, hood_f=.62, hood_u=.02, cowl=.655, belt_r=.66, deck=.68, tail_top=.665, nose_round=.03, tail_round=.03, nose_pinch=.02, tail_pinch=.02, nose_bulge=.0, crown=.004, sill=.15, wheel="spoke5", tire_w=.22, frame_tag="trim", chin="trim", rear_chin="trim", belt_strip="trim", plate_y=.60,
        extras=[("exhaust", 1, .30, .07, .024)],
        decals=[F("trim", rrect(0, .71, 1.94, .30, .05), 1), F("headlight", rrect(.67, .71, .40, .23, .05), 2), F("lit:ffffff", rrect(.62, .71, .22, .17, .08), 3), F("lit:e0861c", rrect(.915, .71, .07, .23, .08), 2), F("chrome", rrect(0, .71, .88, .27, .05), 2), F("grille", rrect(0, .71, .83, .22, .04), 3)] + [F("chrome", rrect(x, .71, .012, .21, .1), 4) for x in (-.3, -.2, -.1, 0, .1, .2, .3)] +
               [F("trim", rrect(0, .38, 1.98, .24, .05), 1), F("chrome", rrect(0, .42, 1.96, .02, .1), 2), F("grille", rrect(0, .15, 1.3, .12, .1), 1), F("lit:f2f5fa", rrect(.70, .15, .24, .09, .1), 2),
                P("trim", .0, .085, (.05, .20), (.05, .20)), P("trim", .895, 1.0, (.05, .20), (.05, .20)), P("trim", .29, .71, (.24, .29), (.24, .29)),
                R("taillight", rrect(.78, .71, .36, .32, .05), 1), R("lit:e0861c", rrect(.78, .82, .33, .07, .05), 2), R("lit:ffffff", rrect(.66, .68, .10, .14, .05), 2), R("lit:ff5a4a", rrect(.84, .68, .20, .07, .05), 2), R("trim", rrect(0, .36, 1.98, .24, .05), 1), R("chrome", rrect(0, .40, 1.96, .02, .1), 2)])),
 # 1995 Ford Contour SVT: compact rounded saloon, oval lamps, deep sports bumper with big fogs. Own face: one thin
 # level slot and a wide lower mouth; no oval, no badge.
 "Brutus Eurocar":      ("ford_contour_svt", "sedan", 4.67, 1.76, 1.39, 2.705, 0.93, 0.64, dict(rho=.85, tumble=.33, ws=.325, rf=.475, rr=.705, bw=.880, ws_curve=.44, rear_curve=.28, roof_drop=.05, side_glass_end=.46, pillars=[(.706, .011, "trim")],
        nose_top=.50, hood_f=.58, hood_u=.06, hood_ridge=.015, cowl=.65, belt_r=.685, deck=.715, tail_top=.675, nose_round=.17, tail_round=.13, nose_pinch=.15, tail_pinch=.09, sill=.115, flare=.018, frame_tag="trim", chin="paint", rear_chin="paint", dark_rocker=True, wheel="spoke5", tire_w=.25, plate_y=.38,
        extras=[("exhaust", 2, .33, .065, .025)],
        decals=[F("trim", ellipse(.69, .71, .54, .24, 22, 6), 1), F("headlight", ellipse(.69, .71, .50, .20, 22, 6), 2), F("lit:ffffff", ellipse(.65, .705, .18, .14, 14), 3), F("lit:e0861c", ellipse(.865, .725, .09, .11, 12), 3),
                F("grille", rrect(0, .72, .52, .05, .6), 2), F("grille", [(-.55, .22), (.55, .22), (.48, .46), (-.48, .46)], 2), F("trim", rrect(0, .34, 1.0, .02, .3), 3), F("trim", ellipse(.77, .31, .25, .20, 16), 1), F("lit:f2f5fa", ellipse(.77, .31, .18, .14, 14), 2), F("trim", rrect(0, .11, 1.4, .07, .4)),
                P("trim", .31, .69, (.17, .20), (.17, .20)),
                R("taillight", ellipse(.70, .68, .50, .26, 22, -4), 1), R("lit:ff5a4a", ellipse(.79, .71, .20, .13, 14), 2), R("lit:ffffff", ellipse(.58, .68, .13, .10, 12), 2), R("lit:e0861c", ellipse(.79, .61, .18, .05, 12), 2), R("trim", rrect(0, .17, 1.4, .15, .4), 1)])),
 # 2002 Jaguar X-Type 3.0 saloon: small, curvy, falling tail, four oval lamps of two sizes. Own grille: a slim level
 # slot, no cat, no badge.
 "Berkshire Siamese":   ("jaguar_x_type", "lux", 4.672, 1.789, 1.392, 2.71, 0.87, 0.65, dict(rho=.90, tumble=.34, ws=.320, rf=.470, rr=.690, bw=.880, ws_curve=.44, rear_curve=.28, roof_drop=.055, side_glass_end=.48, pillars=[(.700, .011, "chrome")],
        nose_top=.47, hood_f=.565, hood_u=.06, hood_ridge=.028, cowl=.655, belt_r=.685, deck=.70, tail_top=.63, nose_round=.15, tail_round=.13, nose_pinch=.13, tail_pinch=.10, fender=.02, flare=.016, frame_tag="chrome", glass_top=.90, chin="paint", rear_chin="paint", dark_rocker=True, wheel="spoke7", tire_w=.26,
        extras=[("grille_bars", 2, .56, .68, .28), ("exhaust", 1, .34, .07, .026)],
        decals=[F("chrome", ellipse(.50, .66, .19, .23, 16), 1), F("headlight", ellipse(.50, .66, .155, .19, 16), 2), F("lit:ffffff", ellipse(.50, .66, .09, .11, 12), 3), F("chrome", ellipse(.77, .68, .25, .29, 16), 1), F("headlight", ellipse(.77, .68, .21, .25, 16), 2), F("lit:ffffff", ellipse(.77, .68, .13, .15, 12), 3),
                F("chrome", rrect(0, .62, .62, .17, .5), 1), F("grille", rrect(0, .62, .57, .13, .5), 2), F("grille", rrect(0, .22, .90, .13, .5), 2), F("lit:ffffff", ellipse(.70, .23, .13, .10, 12), 2), F("trim", rrect(0, .09, 1.4, .06, .4)),
                P("chrome", .30, .69, (.13, .145), (.13, .145)), P("taillight", .955, 1.0, (.28, .38), (.28, .38)),
                R("taillight", [(.58, .60), (.95, .50), (.95, .84), (.74, .84)], 1), R("lit:ff5a4a", rrect(.84, .74, .16, .09, .3), 2), R("lit:ffffff", rrect(.80, .63, .16, .07, .3), 2), R("chrome", rrect(0, .74, .66, .035, .3), 1), R("trim", rrect(0, .20, 1.5, .10, .4), 1)])),
 # 1993 Ford Taurus SHO: smooth saloon with one long low lamp each side. Own face, no badge.
 "Brutus Matador":       ("ford_taurus_sho_1993", "sedan", 4.88, 1.81, 1.38, 2.69, 0.98, 0.65, dict(rho=.78, nose_round=.08, tail_round=.08, nose_top=.56, hood_f=.58, ws=.34, rf=.47, rr=.72, bw=.86,
        rear_curve=.30, ws_curve=.35, roof_drop=.03, deck=.67, tail_top=.62, tail_pinch=.06, chin="paint", rear_chin="paint", dark_rocker=True, frame_tag="trim", wheel="spoke5", extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", rrect(.66, .76, .54, .30, .3), 1), F("headlight", rrect(.63, .76, .46, .24, .3), 2), F("lit:e0861c", rrect(.92, .76, .10, .24, .3), 2),
                F("grille", rrect(0, .78, .40, .05, .5), 2),
                F("grille", rrect(0, .52, .80, .16, .4), 2), F("chrome", ellipse(.74, .52, .12, .12, 12), 2), F("lit:ffffff", ellipse(.74, .52, .09, .09, 12), 3),
                F("trim", rrect(0, .36, 1.3, .06, .5)),
                P("taillight", .962, 1.0, (.28, .40), (.28, .40)),
                R("taillight", rrect(.70, .68, .48, .26, .25)), R("lit:5c0606", rrect(0, .68, .50, .12, .25), 1), R("lit:ffffff", rrect(.80, .64, .10, .07, .2), 2),
                R("trim", rrect(0, .40, .48, .17, .3)), R("trim", rrect(0, .22, 1.3, .10, .5))])),
 # 2005 Ford Mustang GT Convertible: long flat bonnet, roof down, high shoulders with a side crease kicking up at the
 # back wheels. Own face: a dark slot with two lamps in it and square outer lamps; one wide lens each side at the back.
 "Brutus Pillager":     ("ford_mustang_gt_2005", "roadster", 4.775, 1.88, 1.40, 2.72, 0.94, 0.68, dict(rho=.42, nose_top=.56, hood_f=.625, hood_u=.035, hood_ridge=.025, cowl=.675, belt_r=.70, deck=.725, tail_top=.70, ws=.385, bw=.755, cockpit=(.445, .745), screen_h=.285, screen_len=.085, rear_seats=True, seat_tag="col:7a1f1c",
        nose_round=.07, tail_round=.05, nose_pinch=.07, tail_pinch=.03, sill=.12, flare=.028, flare_f=.9, flare_r=1.3, waist=.018, chin="paint", rear_chin="paint", dark_rocker=True, drive="L", wheel="spoke5", tire_w=.30, extras=[("exhaust", 1, .34, .08, .032)],
        decals=[F("trim", rrect(0, .70, 1.88, .28, .12), 1), F("grille", rrect(0, .70, 1.02, .24, .12), 2), F("lit:ffffff", ellipse(.37, .70, .17, .17, 16), 3), F("headlight", rrect(.73, .70, .36, .22, .15), 2), F("lit:ffffff", ellipse(.69, .70, .18, .18, 16), 3), F("lit:e0861c", rrect(.875, .70, .05, .18, .3), 3),
                F("trim", rrect(0, .44, 1.9, .03, .2), 1), F("grille", rrect(0, .26, 1.16, .18, .25), 2), P("trim", .33, .64, (.25, .265), (.36, .375)), ("rvent", "trim", .012, .032, .24, .42),
                R("trim", rrect(0, .71, 1.9, .30, .15), 1), R("taillight", rrect(.72, .71, .44, .24, .15), 2), R("lit:ff5a4a", rrect(.78, .75, .28, .07, .3), 3), R("lit:ffffff", rrect(.57, .67, .10, .11, .3), 3), R("lit:e0861c", rrect(.80, .65, .24, .05, .3), 3), R("trim", rrect(0, .20, 1.5, .16, .3), 1)])),
 # 1992 GMC Typhoon: a small two-door truck on its belly, square corners, thick body-colour cladding along the sides.
 # Own face: one dark band with square lamps and two thin bars; no letters, no badge.
 "Brutus Haymaker Mini": ("gmc_typhoon", "box_suv", 4.33, 1.73, 1.52, 2.553, 0.82, 0.69, dict(doors=2, rho=.20, tumble=.14, sill=.15, nose_bot=.14, tail_bot=.17, ws=.385, rf=.470, rr=.945, bw=.985, rear_end=.90, ws_curve=.10, roof_drop=.01, roof_crown=.012, side_glass_end=.84, bpillar=.625, pillars=[],
        nose_top=.60, hood_f=.63, hood_u=.03, cowl=.655, belt_r=.655, deck=.655, tail_top=.655, nose_round=.05, tail_round=.04, nose_pinch=.05, tail_pinch=.02, flare=.030, waist=.008, chin="paint", rear_chin="paint", lift=False, frame_tag="trim", wheel="spoke5", tire_w=.30, plate_y=.28,
        extras=[("exhaust", 1, .34, .07, .030), ("roof_wing", "paint", "rr", .80)],
        decals=[F("trim", rrect(0, .74, 1.94, .28, .08), 1), F("grille", rrect(0, .74, 1.06, .23, .06), 2), F("chrome", rrect(0, .78, 1.04, .018, .2), 3), F("chrome", rrect(0, .70, 1.04, .018, .2), 3), F("headlight", rrect(.735, .74, .37, .21, .08), 2), F("lit:ffffff", rrect(.70, .74, .22, .15, .12), 3), F("lit:e0861c", rrect(.895, .74, .05, .19, .1), 3),
                F("grille", rrect(0, .28, 1.0, .22, .2), 2), F("trim", rrect(.76, .29, .26, .18, .3), 1), F("lit:f2f5fa", ellipse(.76, .29, .16, .13, 14), 2), P("trim", .30, .70, (.33, .345), (.33, .345)), P("paint", .28, .71, (.05, .30), (.05, .30)),
                R("taillight", rrect(.88, .70, .16, .36, .1), 1), R("lit:e0861c", rrect(.88, .82, .13, .08, .1), 2), R("lit:ffffff", rrect(.88, .59, .13, .08, .1), 2), R("trim", rrect(0, .55, 1.5, .012, .2), 1), R("trim", rrect(0, .12, 1.6, .12, .2), 1)])),
 # 2005 Dodge Ram SRT-10 Quad Cab: lowered street pickup, high bonnet with a scoop, 22" wheels, blade on the bed. Own face: three level bars.
 "Brutus Monstertruck":      ("dodge_ram_srt10", "pickup", 5.79, 2.03, 1.87, 3.57, 0.97, 0.82, dict(rho=.55, tumble=.19, sill=.155, nose_bot=.14, tail_bot=.20, ws=.275, rf=.365, rr=.60, bw=.635, rear_end=.93, roof_drop=.02, ws_curve=.30, side_glass_end=0.0, bpillar=.485,
        pillars=[(.605, .012, "paint")], nose_top=.58, hood_f=.63, hood_u=.05, hood_ridge=.05, cowl=.655, belt_r=.65, deck=.65, tail_top=.65, nose_round=.11, tail_round=.03, nose_pinch=.09, tail_pinch=.015,
        bed=(.655, .965), bed_depth=.17, lift=False, flare=.04, flare_f=1.1, flare_r=1.1, chin="paint", rear_chin="paint", dark_rocker=True, frame_tag="trim", wheel="y5", tire_w=.34, plate_y=.22,
        wing=(.955, .05, .06, .86), extras=[("scoop", True), ("exhaust", 2, .30, .08, .03)],
        decals=[F("trim", rrect(0, .67, .96, .37, .2), 1), F("grille", rrect(0, .67, .90, .32, .18), 2), F("chrome", rrect(0, .75, .88, .022, .3), 3), F("chrome", rrect(0, .67, .88, .022, .3), 3), F("chrome", rrect(0, .59, .88, .022, .3), 3),
                F("trim", [(.53, .55), (.95, .61), (.96, .84), (.53, .78)], 1), F("headlight", [(.555, .575), (.93, .63), (.94, .815), (.555, .755)], 2), F("lit:ffffff", ellipse(.66, .675, .15, .12, 14), 3), F("lit:ffffff", ellipse(.82, .71, .13, .11, 14), 3), F("lit:e0861c", [(.89, .645), (.925, .65), (.935, .80), (.89, .79)], 3),
                F("grille", rrect(0, .24, 1.10, .22, .25), 2), F("trim", rrect(.76, .26, .26, .17, .4), 1), F("lit:f2f5fa", ellipse(.76, .26, .15, .11, 14), 2),
                P("taillight", .978, 1.0, (.32, .60), (.32, .60)),
                R("taillight", rrect(.88, .69, .19, .40, .4), 1), R("lit:ffffff", rrect(.88, .69, .13, .07, .3), 2), R("lit:ff5a4a", rrect(.88, .80, .13, .09, .3), 2),
                R("trim", rrect(0, .82, .28, .06, .4), 1), R("trim", rrect(0, .18, 1.6, .13, .3), 1)])),
 # 1999 Lincoln Continental: big soft saloon, long tail with one lamp band across it. Own grille, no badge.
 "Brutus BR9":    ("lincoln_continental", "lux", 5.29, 1.87, 1.42, 2.77, 1.12, 0.68, dict(rho=.72, nose_round=.14, tail_round=.14, nose_top=.50, hood_f=.58, cowl=.64,
        belt_r=.66, deck=.68, tail_top=.64, ws=.34, rf=.47, rr=.73, bw=.85, roof_drop=.02, ws_curve=.25, chin="paint", rear_chin="paint", frame_tag="chrome", belt_strip="chrome", wheel="multi", tire_w=.24,
        extras=[("exhaust", 1, .32, .07, .026), ("grille_bars", -5, .48, .76, .14, "chrome")],
        decals=[F("chrome", rrect(.66, .67, .58, .27, .5), 1), F("headlight", rrect(.66, .67, .54, .23, .5), 2), F("lit:e0861c", rrect(.90, .66, .07, .20, .4), 3),
                F("chrome", rrect(0, .62, .36, .34, .25), 1), F("grille", rrect(0, .62, .31, .29, .25), 2),
                F("chrome", rrect(0, .30, 1.6, .03, .3), 1), F("trim", rrect(0, .12, 1.5, .10, .4)),
                P("taillight", .962, 1.0, (.29, .38), (.29, .38)),
                R("taillight", rrect(0, .70, 1.90, .17, .35), 1), R("lit:ff4040", rrect(0, .70, 1.80, .04, .3), 2), R("chrome", rrect(0, .58, 1.4, .03, .3), 1),
                R("trim", rrect(0, .22, 1.5, .12, .4))])),
 # 2006 Alfa Romeo GT 3.2: high-tailed coupe, narrow slanted lamps. Own slot in place of the shield, no badge.
 "Bartoli Serpent":      ("alfa_romeo_gt", "coupe", 4.49, 1.763, 1.39, 2.596, 0.93, 0.66, dict(rho=.90, tumble=.36, ws=.355, rf=.50, rr=.655, bw=.90, ws_curve=.42, rear_curve=.16, roof_drop=.05, side_glass_end=.55, hood_f=.575, hood_u=.05, hood_ridge=.03, cowl=.66, belt_r=.72,
        nose_top=.50, nose_round=.13, tail_round=.10, nose_pinch=.12, tail_pinch=.10, deck=.80, tail_top=.74, flare=.022, flare_f=1.2, flare_r=1.2, waist=.02, sill=.13, frame_tag="trim", chin="paint", dark_rocker=True,
        wheel="spoke7", tire_w=.27, plate_y=.34, extras=[("exhaust", 1, .34, .075, .03)],
        decals=[F("trim", [(.46, .72), (.95, .66), (.96, .82), (.50, .82)], 1), F("headlight", [(.50, .735), (.92, .685), (.935, .80), (.53, .805)], 2), F("lit:ffffff", ellipse(.62, .765, .07, .06, 12), 3), F("lit:ffffff", ellipse(.78, .755, .08, .07, 12), 3), F("lit:e0861c", rrect(.90, .745, .04, .07, .4), 3),
                F("grille", rrect(0, .50, .62, .08, .4), 1), F("grille", rrect(0, .24, 1.05, .16, .35), 1), F("trim", rrect(.82, .26, .18, .13, .5), 1), F("lit:f4f8ff", ellipse(.82, .26, .08, .08, 12), 2), F("trim", rrect(0, .10, 1.4, .07, .3), 1),
                P("taillight", .955, 1.0, (.30, .41), (.30, .41)),
                R("taillight", [(.42, .74), (.95, .70), (.95, .82), (.46, .82)], 1), R("lit:ffffff", rrect(.56, .78, .12, .05, .4), 2), R("trim", rrect(0, .17, 1.3, .20, .4), 1)])),
 # 2000 Mercedes-Benz E55 AMG (W210): upright rounded saloon, soft shoulders, deep sill skirts. Own face: two slanted
 # lens-shaped lamps each side and a plain barred grille; no star, no badge.
 "Kronstadt Atrocity":  ("mercedes_e55_w210", "lux", 4.818, 1.799, 1.42, 2.833, 0.83, 0.69, dict(rho=.70, tumble=.30, ws=.320, rf=.462, rr=.690, bw=.868, ws_curve=.36, rear_curve=.22, roof_drop=.040, side_glass_end=.34, pillars=[(.703, .011, "trim")],
        nose_top=.53, hood_f=.60, hood_u=.06, hood_ridge=.020, cowl=.655, belt_r=.68, deck=.705, tail_top=.655, nose_round=.15, tail_round=.11, nose_pinch=.12, tail_pinch=.08, sill=.105, flare=.018, waist=.010, glass_top=.90, frame_tag="trim", chin="paint", rear_chin="paint", dark_rocker=True, wheel="spoke5", tire_w=.29, plate_y=.42,
        extras=[("exhaust", 2, .33, .07, .029), ("grille_bars", 3, .54, .78, .25)],
        decals=[F("trim", ellipse(.77, .69, .31, .33, 22, -8), 1), F("headlight", ellipse(.77, .69, .27, .29, 22, -8), 2), F("lit:ffffff", ellipse(.77, .69, .15, .16, 14), 3), F("trim", ellipse(.49, .68, .25, .27, 22, -8), 1), F("headlight", ellipse(.49, .68, .21, .23, 22, -8), 2), F("lit:ffffff", ellipse(.49, .68, .11, .12, 14), 3),
                F("chrome", [(-.24, .50), (.24, .50), (.29, .82), (-.29, .82)], 1), F("grille", [(-.205, .53), (.205, .53), (.25, .79), (-.25, .79)], 2), F("grille", rrect(0, .22, .96, .17, .3), 2), F("trim", ellipse(.76, .24, .20, .15, 14), 1), F("lit:f2f5fa", ellipse(.76, .24, .14, .10, 14), 2),
                P("trim", .30, .69, (.20, .235), (.20, .235)), P("taillight", .945, 1.0, (.29, .39), (.27, .39)),
                R("taillight", [(.50, .58), (.95, .52), (.95, .86), (.62, .86)], 1), R("lit:ff5a4a", rrect(.82, .74, .22, .08, .3), 2), R("lit:ffffff", rrect(.72, .63, .22, .06, .3), 2), R("lit:e0861c", rrect(.84, .815, .18, .05, .3), 2), R("chrome", rrect(0, .74, .56, .030, .3), 2), R("trim", rrect(0, .18, 1.5, .15, .4), 1)])),
 # 1996 Aston Martin DB7: long low bonnet, small cabin far back, hips over the rear wheels, tiny boot. Own face: a wide
 # low letterbox mouth and upright oval lamps in the wings; no winged grille shape, no badge.
 "Berkshire L6-S":      ("aston_martin_db7", "gt", 4.646, 1.83, 1.24, 2.591, 0.95, 0.67, dict(rho=1.0, tumble=.40, ws=.400, rf=.535, rr=.650, bw=.880, ws_curve=.44, rear_curve=.32, roof_drop=.05, side_glass_end=.34,
        nose_top=.44, hood_f=.55, hood_u=.10, hood_ridge=.035, cowl=.645, belt_r=.685, deck=.70, tail_top=.60, nose_round=.24, tail_round=.18, nose_pinch=.22, tail_pinch=.18, sill=.115, flare=.036, flare_f=.7, flare_r=1.6, waist=.022, fender=.03, fender_base=.01, frame_tag="chrome", chin="paint", rear_chin="paint", dark_rocker=True, wheel="multi", tire_w=.28, plate_y=.42,
        extras=[("exhaust", 2, .32, .065, .028)],
        decals=[P("headlight", .035, .094, (.375, .545), (.415, .565), .8), P("lit:ffffff", .048, .076, (.42, .51), (.43, .52), .8), F("grille", rrect(0, .40, 1.00, .30, .55), 1), F("chrome", rrect(0, .44, .94, .022, .3), 2), F("chrome", rrect(0, .36, .94, .022, .3), 2), F("lit:e0861c", rrect(.76, .55, .24, .07, .5), 2),
                F("grille", rrect(0, .13, .70, .08, .5), 1), F("lit:f2f5fa", ellipse(.68, .22, .15, .12, 14), 2), ("fvent", "trim", .010, .030, .26, .42), P("chrome", .31, .64, (.15, .165), (.15, .165)),
                R("trim", ellipse(.70, .68, .46, .27, 22, -6), 1), R("taillight", ellipse(.70, .68, .42, .23, 22, -6), 2), R("lit:ff5a4a", ellipse(.78, .69, .17, .13, 14), 3), R("lit:ffffff", ellipse(.58, .67, .12, .10, 12), 3), R("trim", rrect(0, .18, 1.4, .14, .5), 1)])),
 # 1994 BMW 850Ci: a long low wedge without middle pillars, hidden lamps under flush lids, slim nose. Own face: one
 # narrow slot between the lamp lids; no kidneys, no badge.
 "Eisenach Batwing":    ("bmw_850ci", "coupe", 4.78, 1.855, 1.34, 2.684, 0.96, 0.67, dict(rho=.50, tumble=.38, ws=.370, rf=.520, rr=.655, bw=.860, ws_curve=.26, rear_curve=.12, roof_drop=.035, side_glass_end=.24,
        nose_top=.455, hood_f=.555, hood_u=.07, hood_ridge=.020, cowl=.655, belt_r=.69, deck=.715, tail_top=.69, nose_round=.14, tail_round=.07, nose_pinch=.12, tail_pinch=.05, sill=.12, flare=.026, flare_f=.9, flare_r=1.2, waist=.012, frame_tag="trim", chin="paint", rear_chin="paint", dark_rocker=True, wheel="multi", tire_w=.29, plate_y=.42,
        extras=[("exhaust", 2, .32, .075, .027)],
        decals=[P("trim", .047, .050, (.405, .645), (.405, .645)), P("trim", .120, .123, (.415, .655), (.415, .655)), P("trim", .050, .120, (.405, .411), (.415, .421)), P("trim", .050, .120, (.639, .645), (.649, .655)), F("trim", rrect(0, .74, 1.84, .15, .3), 1), F("headlight", rrect(.66, .74, .42, .11, .3), 2), F("lit:ffffff", rrect(.60, .74, .18, .085, .3), 3), F("lit:e0861c", rrect(.84, .74, .10, .10, .3), 3), F("grille", rrect(0, .74, .52, .10, .4), 2),
                F("grille", rrect(0, .30, 1.20, .22, .25), 1), F("trim", rrect(0, .30, 1.16, .02, .3), 2), F("lit:f2f5fa", rrect(.76, .31, .20, .12, .3), 2), P("trim", .30, .67, (.15, .19), (.15, .19)),
                R("trim", rrect(0, .68, 1.90, .28, .15), 1), R("taillight", [(.40, .58), (.93, .58), (.93, .79), (.60, .79), (.52, .70), (.40, .70)], 2), R("lit:ff5a4a", rrect(.77, .745, .28, .05, .3), 3), R("lit:ffffff", rrect(.52, .64, .18, .05, .3), 3), R("lit:e0861c", rrect(.80, .64, .22, .05, .3), 3), R("trim", rrect(0, .18, 1.4, .15, .3), 1)])),
 # 2004 Mercedes-Benz CL600: big pillarless coupe, one long arch of glass, soft full flanks. Own face: lamps of two
 # overlapping lenses in one outline and a wide low barred grille; no star, no badge.
 "Kronstadt President": ("mercedes_cl600", "coupe", 4.993, 1.857, 1.398, 2.885, 0.89, 0.70, dict(rho=.88, tumble=.35, ws=.335, rf=.490, rr=.640, bw=.880, ws_curve=.46, rear_curve=.30, roof_drop=.055, side_glass_end=.50,
        nose_top=.52, hood_f=.59, hood_u=.07, hood_ridge=.022, cowl=.655, belt_r=.69, deck=.70, tail_top=.64, nose_round=.17, tail_round=.15, nose_pinch=.15, tail_pinch=.12, sill=.11, flare=.018, waist=.012, glass_top=.90, frame_tag="chrome", chin="paint", rear_chin="paint", dark_rocker=True, wheel="spoke10", tire_w=.29, plate_y=.40,
        extras=[("exhaust", 2, .33, .08, .030), ("grille_bars", 3, .52, .74, .30)],
        decals=[F("trim", peanut((.77, .68, .33, .32), (.53, .66, .28, .25)), 1), F("headlight", peanut((.77, .68, .29, .28), (.53, .66, .24, .21)), 2), F("lit:ffffff", ellipse(.77, .68, .15, .15, 14), 3), F("lit:ffffff", ellipse(.53, .66, .11, .11, 14), 3),
                F("chrome", [(-.29, .48), (.29, .48), (.33, .78), (-.33, .78)], 1), F("grille", [(-.255, .51), (.255, .51), (.295, .75), (-.295, .75)], 2), F("grille", rrect(0, .21, 1.0, .15, .4), 2), F("lit:f2f5fa", ellipse(.77, .22, .15, .10, 14), 2),
                P("chrome", .30, .68, (.20, .212), (.20, .212)), P("taillight", .945, 1.0, (.28, .38), (.26, .38)),
                R("taillight", [(.52, .68), (.95, .48), (.95, .80), (.60, .86)], 1), R("lit:ff5a4a", [(.66, .70), (.91, .61), (.91, .67), (.66, .77)], 2), R("lit:ffffff", rrect(.84, .57, .14, .05, .3), 2), R("chrome", rrect(0, .72, .70, .030, .3), 2), R("trim", rrect(0, .17, 1.5, .14, .4), 1)])),
 # 2002 Porsche 911 Turbo (996): rounded rear-engined coupe with wide hips, side intakes ahead of the back wheels and a
 # low tail wing. Own face: slanted one-piece lamps and three big lower intakes; no badge.
 "Schroder Predator":   ("porsche_911_turbo_996", "coupe", 4.435, 1.83, 1.295, 2.35, 0.97, 0.67, dict(rho=.85, tumble=.38, ws=.305, rf=.440, rr=.545, bw=.930, ws_curve=.34, rear_curve=.34, roof_drop=.045, side_glass_end=.34,
        nose_top=.43, hood_f=.53, hood_u=.07, fender=.035, fender_base=.01, cowl=.625, belt_r=.675, deck=.67, tail_top=.62, nose_round=.20, tail_round=.13, nose_pinch=.20, tail_pinch=.09, sill=.115, flare=.042, flare_f=.6, flare_r=1.6, waist=.022, frame_tag="trim", chin="trim", rear_chin="trim", dark_rocker=True, wheel="spoke5", tire_w=.34, plate_y=.42,
        wing=(.935, .020, .060, .76), extras=[("exhaust", 2, .32, .065, .030)],
        decals=[P("headlight", .036, .118, (.365, .545), (.44, .575), .8), P("lit:ffffff", .050, .085, (.43, .525), (.46, .54), .8), P("lit:e0861c", .038, .070, (.37, .40), (.41, .44), .8),
                F("grille", rrect(0, .28, .66, .30, .25), 1), F("grille", [(.42, .14), (.94, .20), (.92, .48), (.46, .44)], 1), F("trim", rrect(.68, .31, .42, .022, .3), 2), F("lit:f2f5fa", rrect(.72, .40, .26, .05, .4), 2), ("rvent", "trim", .012, .050, .30, .48), P("taillight", .950, 1.0, (.28, .38), (.26, .38)),
                R("taillight", [(.48, .62), (.95, .54), (.95, .80), (.56, .80)], 1), R("lit:ff5a4a", rrect(.80, .73, .24, .07, .3), 2), R("lit:ffffff", rrect(.62, .68, .14, .06, .3), 2), R("lit:e0861c", rrect(.82, .635, .20, .05, .3), 2), R("grille", rrect(.72, .36, .22, .16, .2), 1), R("trim", rrect(0, .16, 1.7, .18, .3), 1)])),
 # 2007 BMW M5 (E60): broad-shouldered saloon, slanted lamps with brows, big lower intakes. Own slot in place of kidneys, no badge.
 "Eisenach Formula":     ("bmw_m5_e60", "sedan", 4.855, 1.86, 1.455, 2.889, 0.84, 0.71, dict(rho=.66, ws=.345, rf=.485, rr=.725, bw=.875, ws_curve=.36, rear_curve=.26, roof_drop=.04, tumble=.30, side_glass_end=.48, nose_top=.53, hood_f=.60, hood_u=.05, hood_ridge=.022, cowl=.655, belt_r=.68,
        deck=.725, tail_top=.695, nose_round=.10, tail_round=.09, nose_pinch=.07, tail_pinch=.05, flare=.034, flare_f=1.2, flare_r=1.3, waist=.012, sill=.12, frame_tag="trim", chin="paint", dark_rocker=True, wheel="spoke10", tire_w=.32,
        extras=[("exhaust", 2, .36, .09)],
        decals=[F("trim", [(.40, .66), (.90, .60), (.97, .80), (.80, .80), (.44, .76)], 1), F("headlight", [(.43, .675), (.87, .62), (.93, .78), (.79, .775), (.46, .74)], 2), F("lit:ffffff", ellipse(.58, .705, .10, .075, 12), 3), F("lit:ffffff", ellipse(.77, .70, .12, .10, 12), 3), F("lit:e0861c", rrect(.895, .74, .035, .07, .4), 3),
                F("grille", rrect(0, .66, .70, .07, .4), 1), F("chrome", rrect(0, .615, .70, .016, .3), 2),
                F("grille", rrect(0, .28, .92, .27, .25), 1), F("grille", [(.56, .16), (.94, .20), (.90, .42), (.56, .38)], 1), F("trim", rrect(0, .28, .92, .02, .3), 2), F("trim", rrect(0, .08, 1.5, .05, .4), 1),
                P("trim", .284, .312, (.27, .36), (.27, .36)), P("chrome", .286, .310, (.31, .325), (.31, .325)), P("taillight", .955, 1.0, (.30, .42), (.30, .42)),
                R("taillight", [(.46, .64), (.96, .58), (.95, .82), (.78, .82), (.48, .74)], 1), R("lit:ff4040", rrect(.72, .70, .40, .035, .3), 2), R("lit:ffffff", rrect(.60, .67, .16, .04, .3), 2), R("trim", rrect(0, .20, 1.4, .24, .3), 1)])),
 # 2009 Mercedes-Benz SL65 AMG Black Series: short fixed roof on a very wide body, swollen vented wings, deep splitter
 # and a fixed tail blade. Own face: a wide two-bar mouth and slanted lamps; no star, no badge.
 "Kronstadt Trackster": ("mercedes_sl65_black", "gt", 4.54, 1.95, 1.27, 2.56, 0.98, 0.70, dict(rho=.72, tumble=.40, ws=.410, rf=.555, rr=.640, bw=.840, ws_curve=.36, rear_curve=.24, roof_drop=.05, side_glass_end=.30,
        nose_top=.50, hood_f=.60, hood_u=.07, hood_ridge=.035, cowl=.67, belt_r=.70, deck=.73, tail_top=.68, nose_round=.16, tail_round=.10, nose_pinch=.13, tail_pinch=.05, sill=.095, flare=.058, flare_f=1.3, flare_r=1.5, waist=.028, frame_tag="trim", chin="trim", rear_chin="trim", dark_rocker=True, wheel="spoke10", tire_w=.36, plate_y=.40,
        wing=(.955, .010, .050, .78), extras=[("exhaust", 2, .34, .085, .034)],
        decals=[F("trim", [(.44, .60), (.90, .56), (.95, .78), (.80, .84), (.52, .76)], 1), F("headlight", [(.47, .615), (.885, .58), (.925, .77), (.79, .82), (.54, .745)], 2), F("lit:ffffff", ellipse(.63, .685, .14, .12, 14), 3), F("lit:ffffff", ellipse(.79, .70, .15, .14, 14), 3),
                F("chrome", rrect(0, .64, .80, .24, .25), 1), F("grille", rrect(0, .64, .76, .20, .22), 2), F("chrome", rrect(0, .675, .75, .020, .3), 3), F("chrome", rrect(0, .605, .75, .020, .3), 3), F("grille", rrect(0, .26, .94, .26, .2), 1), F("grille", [(.56, .13), (.95, .17), (.93, .40), (.60, .38)], 1),
                P("trim", .165, .230, (.66, .80), (.67, .80)), P("trim", .245, .285, (.66, .80), (.67, .80)), ("fvent", "trim", .006, .050, .18, .46), ("rvent", "trim", .010, .028, .26, .42), P("taillight", .950, 1.0, (.28, .37), (.26, .37)),
                R("taillight", [(.48, .68), (.95, .56), (.95, .80), (.54, .82)], 1), R("lit:ff5a4a", [(.62, .72), (.91, .66), (.91, .71), (.62, .77)], 2), R("lit:ffffff", rrect(.84, .62, .12, .04, .3), 2), R("grille", rrect(0, .18, 1.6, .24, .15), 1)] + [R("trim", rrect(x, .17, .03, .20, .2), 2) for x in (-.36, -.12, .12, .36)])),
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
 "Schroder Smokescreen": {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .78), ("stripes", C("c9ccd0"), .05, .03)]},
 "Strandberg Artifact": {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("wing", .93, .07, .05, .88), ("stripes", C("0b4ea2"), .05, .03)]},
 "Brutus Eurocar":      {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("1a3a8a"), .05, .03)]},
 "Berkshire Siamese":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .06, .05, .84), ("stripes", C("1f4a33"), .05, .03)]},
 "Brutus Matador":      {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .86), ("stripes", C("a8182a"), .05, .03)]},
 "Brutus Pillager":     {1: [("splitter",), ("skirts",), ("scoop", "trim")],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .92, .09, .06, .90), ("stripes", C("1a3a8a"), .06, .03)]},
 "Brutus Haymaker Mini": {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("roof_wing",), ("stripes", C("a8182a"), .05, .03)]},
 "Brutus Monstertruck": {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("stripes", C("1a1a1a"), .07, .03)]},
 "Brutus BR9":          {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .06, .05, .84), ("stripes", C("8a8f96"), .05, .03)]},
 "Bartoli Serpent":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .86), ("stripes", C("1d7a3c"), .05, .03)]},
 "Kronstadt Atrocity":  {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .92, .07, .05, .84), ("stripes", C("8a8f96"), .05, .03)]},
 "Berkshire L6-S":      {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .84), ("stripes", C("1f4a33"), .05, .03)]},
 "Eisenach Batwing":    {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .92, .08, .06, .90), ("stripes", C("1c4fa8"), .05, .03)]},
 "Kronstadt President": {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .92, .06, .05, .84), ("stripes", C("8a8f96"), .05, .03)]},
 "Schroder Predator":   {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("stripes", C("c41e2a"), .05, .03)]},
 "Eisenach Formula":    {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .86), ("stripes", C("1c4fa8"), .05, .03)]},
 "Kronstadt Trackster": {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("stripes", C("c41e2a"), .05, .03)]},
 "Schroder Compaque":   {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .78), ("stripes", C("d8d8d4"), .05, .03)]},
 "Brutus Swinger":    {1: [("splitter",), ("skirts",), ("scoop", "trim")],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .92, .12, .06, .92), ("stripes", C("f0f0ea"), .06, .03)]},
 "Berkshire Blunt II":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .06, .05, .82), ("stripes", C("b9bcc0"), .05, .03)]},
 "Zenith Horizon":      {1: [("splitter",), ("skirts",), ("wing", .93, .05, .05, .85)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .92, .09, .06, .95), ("stripes", C("1a3fd1"), .05, .03)]},
 "Berkshire Blunt":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .9), ("stripes", C("c41e2a"), .05, .03)]},
 # plain club-racer parts: no bonnet scoop, twin stripes or ducktail
 "Brutus Viper":        {1: [("front_bumper",), ("skirts",), ("diffuser",), ("wing", .925, .045, .045, .80)],
                         2: [("front_bumper", "col:c9ccd0", 3), ("splitter",), ("skirts",), ("diffuser",), ("side_band", "col:c9ccd0", .08, .315), ("wing", .915, .17, .06, .88)]},
 "Mir Cars Hutch":      {1: [("splitter",), ("ducktail",), ("scoop",)],
                         2: [("ducktail",), ("scoop", "trim", True), ("stripes", C("151515"), .06, .03)]},
 "Kestrel Speedster":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("roll_hoop",), ("wing", .93, .08, .05, .8), ("stripes", C("0a5c2e"), .05, .03)]},
 "Schroder Atrix Q32":  {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("roll_hoop",), ("wing", .93, .08, .05, .85), ("stripes", C("c41e2a"), .05, .03)]},
 "Strandberg Colosso":  {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("roof_wing",), ("stripes", C("1a1a1a"), .05, .03)]},
 "Eisenach Margay":     {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("scoop", "trim"), ("stripes", C("1c4fa8"), .05, .03)]},
 "Strandberg Brick": {1: [("splitter",), ("roof_wing", "trim", "rr", .72)],
                         2: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .72), ("stripes", C("0b4ea2"), .05, .03), ("stripes", C("ffcc00"), .025, .13)]},
 "Zenith Trumpet":   {1: [("splitter", "trim", .012), ("skirts",), ("ducktail",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("8a1018"), .05, .03)]},
 "Schroder Comet":    {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .10, .07, .88)]},
 "Strandberg Fastback": {1: [("splitter",), ("skirts",)],
                          2: [("splitter",), ("skirts",), ("diffuser",), ("stripes", C("f2f2f2"), .05, .03)]},
 "Brutus Matador II":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("1a1a1a"), .05, .03)]},
 "Strandberg Turbo":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .06, .05, .84), ("stripes", C("1a1a1a"), .05, .03)]},
 "Schroder 4Terrain":   {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .06, .05, .84), ("side_band", C("8f959b"), .12, .34, .30, .70)]},
 "Sochaux Mistral":     {1: [("splitter",), ("skirts",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("stripes", C("1f4fa3"), .05, .03)]},
 "Brutus Haymaker":     {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("scoop", "trim", True), ("stripes", C("e8e8e4"), .05, .03)]},
 "Hoshi Orion":         {1: [("splitter", "trim", .012), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .08, .05, .88), ("stripes", C("0b4ea2"), .05, .03)]},
 "Kronstadt Kompressor": {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("c8ccd0"), .05, .03)]},
}

# What sets each car apart at a glance: profile, window frames, mouldings and lower-body treatment.
# Merged over the entries above ("+decals" and "+extras" are added to the car's own lists).
STEEL, GOLD = "col:6f757c", "col:8a8270"
RUB = lambda tag, a=.31, b=.69, lo=.17, hi=.21: P(tag, a, b, (lo, hi), (lo, hi))
LOOK = {
 # --- lamps that wrap round onto the wings (the nose face alone made these look flat-fronted)
 "Zenith Centerback":      {"+decals": [N("trim", .068, (.61, .84), (.86, .96)), N("headlight", .060, (.625, .82), (.86, .94)), N("lit:e0861c", .030, (.66, .78), (.77, .86))]},
 "Zenith Trumpet":    {"+extras": ["fin"], "+decals": [N("trim", .058, (.56, .86), (.84, .97)), N("headlight", .050, (.58, .84), (.84, .95)), N("lit:e0861c", .026, (.74, .82), (.84, .90))]},
 "Kronstadt Kompressor": {"+decals": [N("trim", .036, (.55, .79), (.58, .80)), N("lit:e0861c", .030, (.57, .77), (.60, .78))]},
 "Eisenach Margay":      {"doors": 2},
 # --- wagons
 "Strandberg Brick":  dict(rho=.10, tumble=.12, ws=.36, rf=.45, rr=.955, bw=.985, rear_end=.70, rear_curve=0.0, belt_r=.62, cowl=.61, deck=.62, tail_top=.62, hood_f=.58, nose_top=.54, nose_round=.05, tail_round=.03, side_glass_end=1.0,
                              pillars=[(.715, .012, "trim"), (.90, .012, "trim")], lower_tag="trim", belt_strip="trim", **{"+decals": [P("taillight", .965, 1.0, (.24, .46), (.24, .46)), F("trim", rrect(0, .36, 1.9, .07, .2), 3)]}),
 # --- compact and executive saloons
 "Strandberg Fastback": dict(ws=.32, rf=.47, rr=.66, bw=.955, rear_curve=.12, ws_curve=.42, deck=.72, tail_top=.71, side_glass_end=.42, dark_rocker=True, frame_tag="trim", chin="paint", belt_strip="trim", **{"+decals": [RUB("trim", lo=.10, hi=.17)]}),
 "Brutus Hustler":      dict(rho=.25, tumble=.20, ws=.365, rf=.475, rr=.735, bw=.835, rear_curve=.10, ws_curve=.12, deck=.73, tail_top=.70, belt_strip="chrome", frame_tag="trim", nose_round=.06, **{"+decals": [RUB("chrome", hi=.19)]}),
 "Kuro Vault":           dict(rho=.45, tumble=.24, ws=.345, rf=.47, rr=.735, bw=.84, rear_curve=.05, ws_curve=.18, lower_tag=GOLD, belt_strip="chrome", frame_tag="chrome", glass_top=.90, deck=.69, tail_top=.65),
 # --- everyman saloons
 "Hoshi Orion":          dict(rho=.50, ws=.35, rf=.475, rr=.755, bw=.865, rear_curve=.12, frame_tag="paint", side_glass_end=.70, chin="paint", dark_rocker=True, flare=.02, wing=(.93, .07, .05, .82), wheel="multi"),
 # --- big saloons
 "Brutus Miami":         dict(belt_strip="chrome", chin="paint", rho=.35, tumble=.22, bpillar=.555, **{"+decals": [RUB("chrome", hi=.195)]}),
 "Zenith Diplomat":      dict(rho=.22, tumble=.18, ws=.37, rf=.465, rr=.76, bw=.835, rear_curve=0.0, belt_strip="chrome", frame_tag="chrome", glass_top=.90, lower_tag=STEEL, nose_round=.06, tail_round=.05),
 "Brutus Matador II":    dict(rho=.35, tumble=.28, belt_r=.77, cowl=.71, deck=.78, tail_top=.73, ws=.355, rf=.49, rr=.70, bw=.89, rear_curve=.25, frame_tag="trim", dark_rocker=True, wheel="spoke10", tire_w=.30, flare=.022, **{"+extras": ["ducktail"]}),
 # --- sport coupes
 "Berkshire Blunt":      dict(ws=.355, rf=.50, rr=.65, bw=.86, rear_curve=.20, ws_curve=.45, roof_drop=.05, frame_tag="trim", chin="paint", sill=.10, dark_rocker=True, wheel="multi", tire_w=.30, **{"+extras": ["ducktail"]}),
 "Zenith Horizon":       dict(ws=.345, rf=.51, rr=.57, bw=.95, rear_curve=.10, roof_drop=.04, flare=.055, tail_round=.12, side_glass_end=.16, deck=.68, chin="paint", dark_rocker=True, wheel="y5", tire_w=.30),
 "Kuro Serenity":        dict(ws=.385, rf=.525, rr=.655, bw=.845, rear_curve=.35, ws_curve=.50, side_glass_end=.05, lower_tag=GOLD, belt_strip="chrome", chin="paint", tail_top=.50, deck=.60),
 # --- grand tourers
 "Bartoli Cruiser":      dict(rho=1.0, ws=.36, rf=.52, rr=.695, bw=.83, ws_curve=.45, rear_curve=-.10, roof_drop=.03, side_glass_end=.10, nose_round=.20, nose_pinch=.24, hood_f=.46, tail_round=.10, wheel="y5", chin="paint",
                              **{"-front": True, "+decals": [P("chrome", .012, .070, (.30, .47), (.36, .44), .6), P("lit:f2f5fa", .018, .060, (.33, .44), (.37, .43), .6)] + [F("chrome", rrect(x, .40, .025, h, .3), 2) for x, h in ((0, .30), (.08, .24), (.16, .20))]}),
 "Kestrel Battleaxe":    dict(rr=.66, bw=.80, rear_curve=-.20, chin="paint", tail_top=.70, deck=.72, tail_round=.04, wing=(.90, .11, .07, .92), wheel="race", dark_rocker=True,
                              **{"-front": True, "+decals": [P("lit:f2f5fa", a, a + .022, (.33 + i * .02, .43 + i * .02), (.34 + i * .02, .44 + i * .02)) for i, a in enumerate((.015, .045, .075))]}),
}


def _low_lamp(d):
    """tail lamp side patches stay below the shoulder, or the red spills over the boot lid"""
    if d[0] != "patch" or d[1] != "taillight": return d
    (a0, a1), (b0, b1) = d[4], d[5]
    return d[:4] + ((min(a0, .30), min(a1, .42)), (min(b0, .30), min(b1, .42))) + d[6:]


for _n, _o in LOOK.items():
    _c = CARS[_n]
    _new = {**_c[8], **{k: v for k, v in _o.items() if k[0] not in "+-"}}
    _new["extras"] = list(_new.get("extras", [])) + _o.get("+extras", [])
    _drop = ("headlight",) if _o.get("-front") else ()                # new lamps replace the front patches
    _dec = spec_decals(_c[1], _c[8]) if "decals" not in _c[8] else _c[8]["decals"]
    _new["decals"] = [_low_lamp(d) for d in _dec if not (d[0] == "patch" and d[1] in _drop)] + _o.get("+decals", [])
    CARS[_n] = _c[:8] + (_new,)

# ---------------------------------------------------------------- police cars (Cop Chase, one per country)
# Plain lettering and colour bands only: no maker's badges, no real force's crest.
def _band(tag, lo, hi, a=.325, b=.665): return P(tag, a, b, (lo, hi), (lo, hi))
def _checks(cols, lo, hi, n, a=.325, b=.665):
    """two rows of alternating blocks"""
    out, m, d = [], (lo + hi) / 2, (b - a) / n
    for i in range(n):
        for row, (s0, s1) in enumerate(((lo, m), (m, hi))):
            out.append(P(cols[(i + row) % 2], a + d * i, a + d * (i + 1), (s0, s1), (s0, s1)))
    return out

CARS.update({
 # 1989 Lada 2107: small upright box, big plain bright grille between square lamps, tall glass.
 "Volzhsky Patrol":  ("police_lada_2107", "box_sedan", 4.145, 1.62, 1.44, 2.424, 0.68, 0.59, dict(rho=.10, tumble=.20, ws=.33, rf=.435, rr=.72, bw=.80, ws_curve=.05, rear_curve=.0, roof_drop=.01,
        side_glass_end=.10, bpillar=.545, pillars=[(.69, .010, "trim")], nose_top=.60, hood_f=.625, hood_u=.03, cowl=.66, belt_r=.665, deck=.67, tail_top=.655, nose_round=.05, tail_round=.04, nose_pinch=.03, tail_pinch=.02,
        sill=.17, frame_tag="chrome", chin="paint", rear_chin="paint", wheel="dish", tire_w=.17, extras=[("lightbar", "2a6bff", "2a6bff"), ("exhaust", 1, .30, .06, .02)],
        decals=[F("chrome", rrect(0, .70, 1.88, .36, .10), 1), F("grille", rrect(0, .70, .84, .30, .08), 2), F("headlight", rrect(.685, .70, .44, .29, .12), 2), F("lit:ffffff", rrect(.64, .70, .27, .22, .2), 3), F("lit:e0861c", rrect(.875, .70, .07, .26, .2), 3),
                F("chrome", rrect(0, .30, 1.92, .13, .2), 1), F("trim", rrect(0, .30, 1.84, .05, .3), 2),
                _band("col:1b3f9c", .16, .42),
                R("taillight", rrect(.74, .68, .40, .24, .12), 1), R("lit:e0861c", rrect(.88, .68, .11, .20, .1), 2), R("lit:ffffff", rrect(.60, .63, .11, .11, .1), 2),
                R("chrome", rrect(0, .29, 1.92, .13, .2), 1), R("trim", rrect(0, .29, 1.84, .05, .3), 2)])),
 # 2005 Mitsubishi Lancer: neat small saloon with a short tail; plain two-slot face of our own.
 "Hoshi Patrulla":   ("police_lancer", "sedan", 4.535, 1.695, 1.445, 2.60, 0.90, 0.62, dict(rho=.60, tumble=.30, ws=.315, rf=.45, rr=.715, bw=.845, ws_curve=.30, rear_curve=.12, roof_drop=.025, side_glass_end=.25, bpillar=.545,
        pillars=[(.695, .011, "trim")], nose_top=.55, hood_f=.60, hood_u=.05, cowl=.655, belt_r=.68, deck=.705, tail_top=.68, nose_round=.11, tail_round=.07, nose_pinch=.09, tail_pinch=.04, frame_tag="trim", chin="paint", rear_chin="paint",
        wheel="spoke7", tire_w=.20, extras=[("lightbar", "ff1a1a", "1a4dff"), ("exhaust", 1, .32, .06, .022)],
        decals=[F("trim", [(.42, .60), (.93, .64), (.95, .86), (.50, .82)], 1), F("headlight", [(.45, .62), (.91, .66), (.925, .84), (.52, .80)], 2), F("lit:ffffff", ellipse(.66, .725, .18, .13, 14), 3), F("lit:e0861c", rrect(.86, .75, .06, .11, .3), 3),
                F("grille", rrect(0, .76, .70, .07, .4), 1), F("grille", rrect(0, .64, .62, .07, .4), 1), F("trim", rrect(0, .27, 1.1, .17, .3), 1), F("trim", ellipse(.74, .27, .20, .16, 12), 1), F("lit:f2f5fa", ellipse(.74, .27, .12, .10, 12), 2),
                _band("col:0f7a3c", .13, .40), _band("col:f4f4f0", .105, .125),
                R("taillight", [(.52, .60), (.94, .60), (.95, .86), (.60, .84)], 1), R("lit:ffffff", rrect(.64, .68, .10, .09, .2), 2), R("lit:e0861c", rrect(.86, .79, .12, .07, .2), 2), R("trim", rrect(0, .20, 1.3, .12, .3), 1)])),
 # Ford Crown Victoria (2005): long square-shouldered saloon, upright cabin, wide grille of fine bars.
 "Mir Cars Marshal": ("police_crown_victoria", "box_sedan", 5.385, 1.99, 1.48, 2.913, 1.06, 0.71, dict(rho=.45, tumble=.25, ws=.335, rf=.445, rr=.70, bw=.795, ws_curve=.18, rear_curve=.02, roof_drop=.02, side_glass_end=.10, bpillar=.545,
        pillars=[(.672, .011, "trim")], nose_top=.57, hood_f=.62, hood_u=.05, cowl=.66, belt_r=.68, deck=.72, tail_top=.69, nose_round=.10, tail_round=.06, nose_pinch=.08, tail_pinch=.04, sill=.14,
        frame_tag="chrome", chin="paint", rear_chin="paint", wheel="dish", tire_w=.24, extras=["push_bumper", ("lightbar", "ff1a1a", "1a4dff"), ("exhaust", 1, .34, .07, .025)],
        decals=[F("chrome", [(.40, .57), (.93, .59), (.96, .70), (.92, .83), (.42, .84)], 1), F("headlight", [(.42, .59), (.92, .61), (.94, .70), (.905, .81), (.44, .82)], 2), F("lit:ffffff", rrect(.60, .705, .28, .15, .4), 3), F("lit:e0861c", rrect(.88, .705, .055, .14, .3), 3),
                F("chrome", rrect(0, .70, .72, .27, .25), 1), F("grille", rrect(0, .70, .67, .22, .22), 2), F("trim", rrect(0, .40, 1.86, .05, .3), 1), F("grille", rrect(0, .21, .90, .11, .3), 2),
                _band("col:16306e", .12, .33, .345, .66), _band("col:c8252b", .345, .385, .345, .66),
                R("taillight", rrect(.70, .70, .50, .24, .15), 1), R("lit:ff5a4a", rrect(.80, .70, .24, .09, .2), 2), R("lit:ffffff", rrect(.52, .70, .10, .16, .2), 2),
                R("trim", rrect(0, .40, 1.86, .05, .3), 1), R("trim", rrect(0, .16, 1.4, .10, .3), 1)])),
 # 1995 Chevrolet Caprice 9C1: the Kudu's long rounded body on steel wheels, black with white doors and roof.
 "Brutus Sheriff":   ("police_caprice", "lux", 5.44, 1.97, 1.42, 2.944, 1.07, 0.69, dict(rho=.85, tumble=.34, ws=.325, rf=.46, rr=.675, bw=.815, ws_curve=.40, rear_curve=.18, roof_drop=.045, side_glass_end=.42, bpillar=.545,
        pillars=[(.682, .012, "trim")], nose_top=.54, hood_f=.60, hood_u=.06, cowl=.66, belt_r=.68, deck=.70, tail_top=.64, nose_round=.15, tail_round=.13, nose_pinch=.10, tail_pinch=.09, sill=.14,
        frame_tag="trim", chin="paint", rear_chin="paint", wheel="dish", tire_w=.24, roof_tag="col:f2f2ee", extras=["push_bumper", ("lightbar", "ff1a1a", "1a4dff"), ("exhaust", 1, .34, .07, .025)],
        decals=[F("chrome", rrect(.69, .69, .50, .19, .3), 1), F("headlight", rrect(.69, .69, .46, .15, .3), 2), F("lit:ffffff", rrect(.60, .69, .20, .10, .4), 3), F("lit:e0861c", rrect(.885, .69, .06, .13, .3), 3),
                F("chrome", rrect(0, .69, .80, .19, .25), 1), F("grille", rrect(0, .69, .75, .14, .25), 2), F("trim", rrect(0, .44, 1.86, .03, .3), 1), F("grille", rrect(0, .24, 1.0, .12, .4), 2),
                _band("col:f2f2ee", .03, .47), P("taillight", .945, 1.0, (.30, .44), (.30, .44)),
                R("taillight", rrect(.72, .68, .46, .20, .25), 1), R("lit:ff5a4a", rrect(.80, .68, .24, .07, .3), 2), R("lit:ffffff", rrect(.55, .68, .10, .12, .3), 2),
                R("trim", rrect(0, .44, 1.86, .03, .3), 1), R("trim", rrect(0, .17, 1.4, .10, .4), 1)])),
 # 2004 Chevrolet Impala SS 3.8: clean front-drive saloon; dark full-width tail panel with round lamps.
 "Brutus Trooper":   ("police_impala", "sedan", 5.08, 1.854, 1.456, 2.807, 1.03, 0.67, dict(rho=.62, tumble=.31, ws=.32, rf=.455, rr=.70, bw=.83, ws_curve=.32, rear_curve=.14, roof_drop=.03, side_glass_end=.25, bpillar=.545,
        pillars=[(.68, .012, "trim")], nose_top=.55, hood_f=.60, hood_u=.05, cowl=.65, belt_r=.68, deck=.725, tail_top=.70, nose_round=.13, tail_round=.07, nose_pinch=.11, tail_pinch=.04, frame_tag="trim", chin="paint", rear_chin="paint",
        wheel="y5", tire_w=.23, extras=["push_bumper", ("lightbar", "ff1a1a", "1a4dff"), ("exhaust", 2, .34, .07, .024)],
        decals=[F("trim", [(.34, .60), (.90, .58), (.95, .70), (.90, .82), (.36, .80)], 1), F("headlight", [(.37, .62), (.885, .60), (.93, .70), (.885, .80), (.39, .78)], 2), F("lit:ffffff", ellipse(.52, .70, .18, .13, 14), 3), F("lit:ffffff", ellipse(.73, .70, .18, .14, 14), 3), F("lit:e0861c", rrect(.88, .70, .05, .11, .3), 3),
                F("grille", rrect(0, .71, .56, .13, .4), 1), F("grille", rrect(0, .28, .86, .15, .4), 1), F("trim", ellipse(.68, .28, .20, .15, 12), 1), F("lit:f2f5fa", ellipse(.68, .28, .13, .10, 12), 2),
                _band("col:5b9bd5", .10, .17), _band("col:1c3f94", .19, .40),
                R("trim", rrect(0, .70, 1.88, .30, .25), 1), R("taillight", ellipse(.56, .70, .22, .22, 18), 2), R("taillight", ellipse(.81, .70, .22, .22, 18), 2), R("lit:ff5a4a", ellipse(.81, .70, .11, .11, 14), 3), R("lit:ffffff", ellipse(.56, .70, .09, .09, 14), 3), R("trim", rrect(0, .18, 1.4, .12, .3), 1)])),
 # Peugeot 406 (2001): low slim nose, long lamps swept back, very smooth flanks, crisp boot.
 "Sochaux Gendarme": ("police_peugeot_406", "sedan", 4.555, 1.765, 1.396, 2.70, 0.91, 0.62, dict(rho=.75, tumble=.33, ws=.325, rf=.465, rr=.70, bw=.845, ws_curve=.38, rear_curve=.22, roof_drop=.035, side_glass_end=.35, bpillar=.55,
        pillars=[(.70, .011, "trim")], nose_top=.50, hood_f=.57, hood_u=.05, cowl=.64, belt_r=.67, deck=.71, tail_top=.68, nose_round=.13, tail_round=.08, nose_pinch=.12, tail_pinch=.05, frame_tag="trim", chin="paint", rear_chin="paint",
        wheel="spoke7", tire_w=.21, extras=[("lightbar", "1a4dff", "1a4dff"), ("exhaust", 1, .32, .06, .022)],
        decals=[F("trim", [(.33, .64), (.95, .68), (.92, .90), (.36, .80)], 1), F("headlight", [(.36, .66), (.93, .70), (.905, .88), (.39, .785)], 2), F("lit:ffffff", ellipse(.52, .735, .13, .09, 14), 3), F("lit:ffffff", ellipse(.72, .77, .15, .11, 14), 3), F("lit:e0861c", rrect(.875, .79, .05, .11, .3), 3),
                F("grille", rrect(0, .72, .50, .07, .5), 1), F("grille", rrect(0, .30, 1.0, .18, .4), 1), F("trim", ellipse(.75, .29, .19, .15, 12), 1), F("lit:f2f5fa", ellipse(.75, .29, .12, .10, 12), 2),
                _band("col:1b45b0", .14, .36), _band("col:d42a2f", .375, .415),
                R("taillight", [(.50, .62), (.94, .60), (.95, .88), (.56, .84)], 1), R("lit:ffffff", rrect(.62, .69, .13, .08, .2), 2), R("lit:e0861c", rrect(.85, .80, .14, .07, .2), 2), R("trim", rrect(0, .20, 1.3, .12, .4), 1)])),
 # 2002 Skoda Octavia: solid upright liftback, tall short boot, square-cut lamps, plain dark grille.
 "Bohemia Patrola":  ("police_octavia", "sedan", 4.507, 1.731, 1.431, 2.512, 0.90, 0.63, dict(rho=.50, tumble=.27, ws=.325, rf=.45, rr=.72, bw=.905, ws_curve=.28, rear_curve=.10, roof_drop=.03, side_glass_end=.18, bpillar=.545,
        pillars=[(.70, .011, "trim")], nose_top=.57, hood_f=.615, hood_u=.045, cowl=.66, belt_r=.70, deck=.735, tail_top=.71, nose_round=.10, tail_round=.06, nose_pinch=.08, tail_pinch=.04, frame_tag="trim", chin="paint", rear_chin="paint",
        wheel="multi", tire_w=.21, extras=[("lightbar", "1a4dff", "1a4dff"), ("exhaust", 1, .32, .06, .022)],
        decals=[F("trim", [(.42, .60), (.94, .60), (.95, .84), (.44, .84)], 1), F("headlight", [(.445, .62), (.925, .62), (.93, .82), (.465, .82)], 2), F("lit:ffffff", ellipse(.61, .72, .20, .15, 14), 3), F("lit:e0861c", rrect(.85, .72, .09, .15, .2), 3),
                F("chrome", rrect(0, .72, .76, .20, .15), 1), F("grille", rrect(0, .72, .71, .155, .12), 2), F("trim", rrect(0, .42, 1.88, .05, .3), 1), F("grille", rrect(0, .24, 1.2, .13, .3), 1), F("lit:f2f5fa", rrect(.72, .24, .16, .08, .4), 2),
                _band("col:1f4fb5", .17, .40), P("trim", .325, .665, (.11, .135), (.11, .135)),
                R("taillight", [(.58, .56), (.95, .56), (.95, .88), (.64, .88)], 1), R("lit:ffffff", rrect(.76, .70, .22, .06, .2), 2), R("lit:e0861c", rrect(.80, .81, .22, .07, .2), 2), R("trim", rrect(0, .40, 1.88, .05, .3), 1), R("trim", rrect(0, .19, 1.3, .10, .3), 1)])),
 # 2003 Volvo S60 T5: broad shoulders, arched coupe-like roof, tall lamps down the rear corners.
 "Strandberg Constable": ("police_volvo_s60", "sedan", 4.576, 1.804, 1.428, 2.715, 0.89, 0.65, dict(rho=.62, tumble=.38, gh_inset=.86, ws=.315, rf=.46, rr=.70, bw=.885, ws_curve=.45, rear_curve=.30, roof_drop=.05, side_glass_end=.40, bpillar=.545,
        pillars=[(.705, .011, "trim")], nose_top=.56, hood_f=.61, hood_u=.06, hood_ridge=.02, cowl=.66, belt_r=.70, deck=.735, tail_top=.71, nose_round=.14, tail_round=.10, nose_pinch=.11, tail_pinch=.07, flare=.020, frame_tag="trim", chin="paint", rear_chin="paint",
        wheel="y5", tire_w=.25, extras=[("lightbar", "1a4dff", "1a4dff"), ("exhaust", 1, .34, .07, .028)],
        decals=[F("trim", [(.40, .58), (.90, .58), (.95, .70), (.91, .83), (.46, .81)], 1), F("headlight", [(.43, .60), (.885, .60), (.93, .70), (.895, .81), (.48, .79)], 2), F("lit:ffffff", ellipse(.58, .695, .17, .14, 14), 3), F("lit:ffffff", ellipse(.77, .70, .15, .13, 14), 3), F("lit:e0861c", rrect(.895, .70, .04, .11, .3), 3),
                F("chrome", [(-.24, .52), (.24, .52), (.29, .82), (-.29, .82)], 1), F("grille", [(-.21, .55), (.21, .55), (.255, .79), (-.255, .79)], 2), F("grille", rrect(0, .25, 1.0, .15, .4), 1), F("lit:f2f5fa", ellipse(.74, .26, .12, .10, 12), 2),
                *_checks(("col:1d4fc4", "col:f0dc14"), .05, .23, 6),
                R("taillight", [(.74, .42), (.95, .42), (.95, .95), (.78, .95)], 1), R("lit:ff5a4a", rrect(.865, .82, .10, .18, .3), 2), R("lit:ffffff", rrect(.85, .50, .12, .08, .3), 2), R("trim", rrect(0, .20, 1.4, .13, .4), 1)])),
})

# ---------------------------------------------------------------- lamps that reach the edge of the nose carry on round the corner
def _wrap_lamps(cars=CARS):
    boxy = ("box_suv", "suv", "pickup", "box_sedan")
    for n, c in list(cars.items()):
        ov = c[8]; dec = ov["decals"] if "decals" in ov else spec_decals(c[1], ov)
        if any(d[0] == "corner" and d[2] for d in dec): continue
        if any(d[0] == "patch" and d[2] < .03 and (d[1] == "headlight" or d[1].startswith("lit:")) for d in dec): continue
        best = None
        for d in dec:
            if d[0] != "cap" or not d[2] or d[1] != "headlight": continue
            xs, ys = [q[0] for q in d[3]], [q[1] for q in d[3]]
            edge = [q[1] for q in d[3] if q[0] > max(xs) - .06]
            if max(xs) < .86 or max(edge) - min(edge) < .55 * (max(ys) - min(ys)): continue      # inboard or round lamps stay on the nose
            side = [q[1] for q in d[3] if q[0] > max(xs) - .012]
            if len(d[3]) > 8 and max(side) - min(side) < .45 * (max(ys) - min(ys)): continue             # round lamp
            if best is None or max(xs) > best[0]: best = (max(xs), min(edge), max(edge))
        if not best: continue
        _, lo, hi = best; h = hi - lo; ln = .026 if c[1] in boxy else .046
        k = .06 if c[1] in boxy else .42                                                          # how far it tapers towards the back
        far = (min(lo + k * h + (0 if c[1] in boxy else .10), .90), min(hi + (.01 if c[1] in boxy else .08), .97))
        cars[n] = c[:8] + ({**ov, "decals": list(dec) + [N("trim", ln + .007, (lo - .015, hi + .015), (far[0] - .01, far[1] + .015)), N("headlight", ln, (lo, hi), far)]},)
_wrap_lamps()

# ---------------------------------------------------------------- four-door proportions
def _four_door_stance(cars=CARS):
    """Put the cabin where a real one sits: screen base about 0.55 m behind the front axle, boot starting about 0.45 m
    behind the rear axle, and the middle pillar half way along the doors. Moves are capped so each car keeps its own shape."""
    for n, c in list(cars.items()):
        _, arch, L, W, H, WB, FO, D, ov = c
        p = {**BASE, **ARCH[arch], **ov}
        if not p.get("bpillar") or p.get("doors", 4) != 4: continue
        new = dict(ov)
        ws = max(p["ws"] - .045, min(p["ws"], (FO + .55) / L)); new["ws"] = ws
        new["rf"] = p["rf"] - min(.055, 1.1 * (p["ws"] - ws))
        ra, ur = D / 2 * p.get("arch_gap", 1.12) / L, (FO + WB) / L
        bw = p["bw"]
        if p["kind"] == "closed":
            bw = max(bw - .035, min(bw, ur + .45 / L)); new["bw"] = bw
            new["rr"] = p["rr"] - .3 * (p["bw"] - bw)
        start = max(FO / L + 1.10 * ra, ws + .035)
        end = min(ur - .45 * ra, bw - .012)
        new["bpillar"] = start + .51 * (end - start)
        cars[n] = c[:8] + (new,)
_four_door_stance()

# ---------------------------------------------------------------- low, sleek wagons
def _sleek_wagons(cars=CARS):
    """Lower cabin on every estate: roof about 8% down and falling towards the back, faster windscreen and tailgate, slim rails."""
    for n, c in list(cars.items()):
        if c[1] != "wagon": continue
        ov = c[8]; p = {**BASE, **ARCH["wagon"], **ov}
        rr = max(min(p["rr"], .925) - .04, min(p["rr"], .875))          # still long enough to read as a wagon
        new = {**ov, "roof": .945 * p.get("roof", 1.0), "rf": p["rf"] + .025, "ws_curve": max(p["ws_curve"], .30), "rr": rr,
               "roof_drop": max(p["roof_drop"], .02) + .03, "tumble": max(p["tumble"], .20) + .04,
               "rail_h": .016, "rail_t": .016}
        if p.get("rear_end"): new["rear_end"] = .90 * p["rear_end"]
        cars[n] = c[:4] + (round(c[4] * .97, 3),) + c[5:8] + (new,)
_sleek_wagons()
