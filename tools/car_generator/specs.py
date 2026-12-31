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
 # 2005 VW Touareg V10 TDI: rounded-box SUV, tall chrome-barred grille, rounded headlamp units with
 # twin projectors, round fogs, tall rounded tail lamps, roof rails, big wheels.
 "Schroder Nomad":       ("vw_touareg", "suv", 4.75, 1.93, 1.73, 2.86, 0.90, 0.78, dict(wheel="spoke5", tire_w=.30, rho=.70, rr=.84, bw=.96, rear_end=.80, rear_curve=.22, roof_drop=.03, tumble=.20,
        ws=.34, rf=.45, nose_top=.58, hood_f=.64, hood_u=.06, cowl=.68, belt_r=.68, deck=.66, tail_top=.68, side_glass_end=.62, dark_rocker=True, nose_round=.10, tail_round=.08,
        extras=["roof_rails", ("exhaust", 2, .32, .08)],
        decals=[F("chrome", rrect(.68, .68, .46, .28, .55), 1), F("headlight", rrect(.68, .68, .42, .24, .55), 2),
                F("chrome", ellipse(.58, .68, .14, .13, 14), 3), F("lit:ffffff", ellipse(.58, .68, .10, .09, 12), 4),
                F("chrome", ellipse(.78, .68, .14, .13, 14), 3), F("lit:ffffff", ellipse(.78, .68, .10, .09, 12), 4),
                F("chrome", rrect(0, .64, .66, .36, .25), 1), F("grille", rrect(0, .64, .60, .30, .25), 2),
                F("chrome", rrect(0, .58, .60, .03, .3), 3), F("chrome", rrect(0, .66, .60, .03, .3), 3), F("chrome", rrect(0, .74, .56, .03, .3), 3),
                F("chrome", ellipse(0, .66, .10, .12, 14), 4), F("grille", ellipse(0, .66, .07, .09, 12), 5),
                F("grille", rrect(0, .26, .70, .14, .4), 2), F("headlight", ellipse(.76, .27, .10, .10, 12), 3), F("trim", rrect(0, .12, 1.6, .16, .3)),
                P("taillight", .945, 1.0, (.48, .74), (.48, .76)),
                R("taillight", rrect(.80, .66, .30, .30, .5), 1), R("lit:ff4040", ellipse(.80, .70, .12, .10, 12), 2), R("lit:ffffff", ellipse(.80, .60, .08, .07, 10), 2),
                R("chrome", rrect(0, .58, .70, .03, .3), 1), R("trim", rrect(0, .14, 1.6, .18, .2))])),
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
 "Brutus Widowmaker":         ("shelby_gt500_1967", "muscle_fb", 4.75, 1.83, 1.30, 2.74, 0.98, 0.66, dict(scoopless=True, text_out=.022)),
 "Mir Cars Hutch":       ("chevrolet_chevelle_ss", "muscle_co", 5.15, 1.92, 1.35, 2.84, 1.00, 0.68, dict(rr=.64, bw=.80, rear_curve=.3, side_glass_end=.1)),
 "Straeda Volant":       ("mini_cooper_s_cabrio", "roadster", 3.72, 1.68, 1.41, 2.47, 0.62, 0.61, dict(nose_top=.48, hood_f=.60, hood_u=.06, cowl=.66, belt_r=.68, deck=.68, tail_top=.62, ws=.36, bw=.80, cockpit=(.40, .86), rear_seats=True, drive="R", hoops_tag="trim", sill=.16, screen_h=.36, screen_len=.12, rho=.6, wheel="spoke5", nose_round=.15)),
 # 2000 Saab 9-3 Viggen: five-door hatch with a wraparound windscreen and long sloping tailgate,
 # wide lamps, the three-port centre grille, big lower intakes and a hatch spoiler.
 "Strandberg Jetstream": ("saab_93_viggen", "sedan", 4.63, 1.71, 1.43, 2.60, 0.90, 0.64, dict(ws=.33, rf=.47, rr=.70, bw=.86, rear_curve=.70, roof_drop=.04, tumble=.32, nose_top=.50, hood_f=.56, cowl=.60,
        belt_r=.64, deck=.70, tail_top=.69, ws_curve=.35, nose_round=.10, tail_round=.10, wheel="spoke5", tire_w=.24, wing=(.95, .02, .05, .85), extras=[("exhaust", 1, .30, .08)],
        decals=[F("chrome", rrect(.64, .66, .58, .25, .35), 1), F("headlight", rrect(.64, .66, .54, .21, .35), 2), F("lit:e0861c", rrect(.88, .66, .07, .17, .3), 3),
                F("chrome", [(-.20, .52), (.20, .52), (.25, .74), (-.25, .74)], 1), F("grille", [(-.17, .55), (.17, .55), (.21, .71), (-.21, .71)], 2),
                F("chrome", rrect(-.07, .63, .02, .16, .2), 3), F("chrome", rrect(.07, .63, .02, .16, .2), 3),
                F("grille", rrect(0, .26, .62, .16, .4), 2), F("grille", rrect(.68, .26, .26, .14, .4), 2), F("trim", rrect(0, .10, 1.4, .08, .4)),
                P("taillight", .955, 1.0, (.46, .62), (.46, .64)),
                R("taillight", rrect(.72, .62, .44, .14, .25), 1), R("lit:ffffff", rrect(.62, .62, .10, .08, .2), 2), R("trim", rrect(0, .62, .92, .12, .2), 1),
                R("trim", rrect(0, .22, 1.5, .14, .3))])),
 "Eisenach Bengal":      ("bmw_130i", "hatch", 4.24, 1.75, 1.42, 2.66, 0.70, 0.64, dict(ws=.39, rf=.55, nose_top=.42, hood_f=.52, cowl=.62, belt_r=.66, wheel="spoke10",
        decals=[F("headlight", rrect(.72, .68, .40, .24, .5), 2), F("chrome", rrect(0, .58, .64, .30, .45), 1), F("grille", rrect(0, .58, .58, .24, .45), 2),
                F("grille", rrect(0, .22, 1.0, .16, .5)), F("trim", rrect(.62, .22, .16, .14, .6), 2),
                P("taillight", .955, 1.0, (.24, .48), (.26, .48)), R("taillight", rrect(.78, .70, .30, .26, .4))])),
 "Schroder Atrix Q32":   ("audi_tt_roadster", "roadster", 4.04, 1.76, 1.35, 2.42, 0.82, 0.64, dict(rho=1.0, nose_top=.40, hood_f=.55, cowl=.66, belt_r=.70, deck=.70, tail_top=.62, ws=.39, cockpit=(.44, .72), drive="L", flare=.02, wheel="y5", nose_round=.18, tail_round=.12)),
 # 2003 Jaguar X-Type Estate 3.0: slim low nose with four separate oval lamps, chrome window surround, arched roof with rails
 # and a rounded tailgate. Own face: a wide flat slot with bars; no upright mesh grille, no badge.
 "Berkshire Siamese":    ("jaguar_x_type", "wagon", 4.716, 1.789, 1.46, 2.71, 0.87, 0.65, dict(rho=.86, ws=.345, rf=.48, rr=.895, bw=.975, rear_end=.70, rear_curve=-.10, ws_curve=.42, roof_drop=.05, roof_crown=.035, tumble=.30, side_glass_end=.50, nose_top=.47, hood_f=.555, hood_u=.06, hood_ridge=.028, cowl=.645, belt_r=.675,
        deck=.68, tail_top=.67, nose_round=.15, tail_round=.12, nose_pinch=.12, tail_pinch=.08, fender=.02, flare=.014, frame_tag="chrome", glass_top=.90, chin="paint", pillars=[(.715, .014, "trim"), (.865, .020, "paint")], wheel="spoke5", tire_w=.26,
        extras=["roof_rails", ("grille_bars", 2, .56, .68, .28), ("exhaust", 2, .32, .07)],
        decals=[F("chrome", ellipse(.50, .66, .19, .23, 16), 1), F("headlight", ellipse(.50, .66, .155, .19, 16), 2), F("lit:ffffff", ellipse(.50, .66, .09, .11, 12), 3), F("chrome", ellipse(.77, .68, .25, .29, 16), 1), F("headlight", ellipse(.77, .68, .21, .25, 16), 2), F("lit:ffffff", ellipse(.77, .68, .13, .15, 12), 3),
                F("chrome", rrect(0, .62, .62, .17, .5), 1), F("grille", rrect(0, .62, .57, .13, .5), 2), F("grille", rrect(0, .22, .90, .13, .5), 2), F("lit:ffffff", ellipse(.70, .23, .13, .10, 12), 2), F("trim", rrect(0, .09, 1.4, .06, .4)),
                P("chrome", .28, .70, (.13, .145), (.13, .145)), P("taillight", .955, 1.0, (.34, .50), (.34, .50)),
                R("taillight", [(.70, .52), (.95, .52), (.95, .90), (.82, .90)], 1), R("lit:ffffff", rrect(.85, .60, .14, .07, .3), 2), R("lit:e0861c", rrect(.89, .81, .09, .07, .3), 2), R("chrome", rrect(0, .68, .66, .035, .3), 1), R("trim", rrect(0, .20, 1.5, .10, .4), 1)])),
 "Mir Cars Goblin":      ("lincoln_ls", "sedan", 4.93, 1.86, 1.45, 2.91, 0.92, 0.66, dict(rho=.5, ws=.35, rf=.49, rr=.70, bw=.86, deck=.69, tail_top=.64, ws_curve=.2, roof_drop=.01, wheel="spoke7",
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
 "Zenith Centerback":    ("infiniti_g35_2006", "sedan", 4.74, 1.753, 1.465, 2.85, 0.80, 0.69, dict(rho=.58, tumble=.28, ws=.335, rf=.475, rr=.735, bw=.895, ws_curve=.38, rear_curve=.20, roof_drop=.045, roof_crown=.025, side_glass_end=.50, nose_top=.53, hood_f=.59, hood_u=.055, hood_ridge=.03, cowl=.655, belt_r=.695,
        deck=.745, tail_top=.71, nose_round=.10, tail_round=.07, nose_pinch=.08, tail_pinch=.05, flare=.026, flare_r=1.2, waist=.012, frame_tag="trim", chin="paint", dark_rocker=True, wheel="spoke5", tire_w=.29, extras=[("grille_bars", 2, .58, .69, .30, "chrome"), ("exhaust", 2, .32, .08)],
        decals=[F("trim", [(.48, .58), (.97, .56), (.985, .86), (.80, .81), (.50, .70)], 1), F("headlight", [(.51, .60), (.955, .58), (.97, .84), (.81, .785), (.53, .68)], 2), F("lit:ffffff", ellipse(.62, .645, .12, .08, 12), 3), F("lit:ffffff", ellipse(.82, .67, .13, .12, 14), 3), F("lit:e0861c", rrect(.885, .78, .06, .05, .4), 3),
                F("chrome", rrect(0, .635, .74, .15, .25), 1), F("grille", rrect(0, .635, .69, .11, .25), 2), F("grille", rrect(0, .27, .98, .20, .25), 2), F("trim", rrect(.76, .27, .26, .14, .3), 1), F("lit:fff2c8", ellipse(.76, .27, .13, .10, 12), 2),
                P("taillight", .955, 1.0, (.30, .44), (.30, .44)),
                R("taillight", [(.70, .52), (.95, .50), (.95, .90), (.76, .90)], 1), R("lit:ff4040", rrect(.84, .79, .13, .12, .3), 2), R("lit:ffffff", rrect(.83, .62, .14, .07, .3), 2), R("chrome", rrect(0, .72, .60, .03, .3), 1), R("trim", rrect(0, .20, 1.45, .17, .3), 1)])),
 # 2006 Toyota Tacoma Double Cab with the factory supercharger: mid-size pickup, four-door cab on a short bed, blistered
 # arches and a bonnet scoop. Own face: plain dark slot with level bars; no badge, no trapezoid grille.
 "Kuro Workhorse":       ("toyota_tacoma_2006", "pickup", 5.286, 1.895, 1.78, 3.246, 0.90, 0.80, dict(rho=.45, tumble=.20, sill=.20, nose_bot=.20, tail_bot=.25, ws=.285, rf=.375, rr=.635, bw=.67, rear_end=.93, roof_drop=.02, ws_curve=.26, side_glass_end=0.0, bpillar=.505,
        pillars=[(.64, .012, "paint")], nose_top=.57, hood_f=.61, hood_u=.05, hood_ridge=.03, cowl=.65, belt_r=.65, deck=.63, tail_top=.63, nose_round=.10, tail_round=.03, nose_pinch=.08, tail_pinch=.015,
        bed=(.695, .965), bed_depth=.17, lift=False, flare=.055, flare_f=1.1, flare_r=1.1, chin="paint", rear_chin="trim", dark_rocker=True, frame_tag="trim", wheel="spoke5", tire_w=.32, plate_y=.24,
        extras=[("scoop", True), ("grille_bars", 3, .58, .76, .40), ("exhaust", 1, .34, .08, .03)],
        decals=[F("trim", rrect(0, .67, .98, .26, .2), 1), F("grille", rrect(0, .67, .92, .21, .2), 2),
                F("trim", [(.55, .55), (.95, .57), (.96, .83), (.58, .79)], 1), F("headlight", [(.575, .575), (.93, .595), (.94, .805), (.60, .77)], 2), F("lit:ffffff", ellipse(.74, .685, .19, .14, 14), 3), F("lit:e0861c", [(.88, .61), (.92, .615), (.93, .79), (.88, .78)], 3),
                F("grille", rrect(0, .29, 1.0, .18, .25), 2), F("trim", rrect(.76, .29, .26, .17, .4), 1), F("lit:fff2c8", ellipse(.76, .29, .15, .11, 14), 2),
                P("taillight", .978, 1.0, (.30, .56), (.30, .56)),
                R("taillight", rrect(.88, .68, .18, .42, .25), 1), R("lit:ffffff", rrect(.88, .62, .12, .08, .3), 2), R("lit:e0861c", rrect(.88, .79, .12, .09, .3), 2), R("trim", rrect(0, .80, .26, .06, .4), 1)])),
 # 2003 Buick Regal GS: soft-edged full-size saloon with a long nose, sloping rear glass and one lamp bar across the boot.
 # Own face: slim level slot between wide wrap-round lamps; no vertical-bar oval grille, no badge.
 "Brutus Bodybuilder":   ("buick_regal_gs_2003", "sedan", 4.98, 1.847, 1.438, 2.769, 1.05, 0.66, dict(rho=.88, tumble=.34, ws=.345, rf=.475, rr=.685, bw=.865, ws_curve=.48, rear_curve=.14, roof_drop=.05, roof_crown=.03, side_glass_end=.42, nose_top=.50, hood_f=.565, hood_u=.06, hood_ridge=.022, cowl=.65, belt_r=.68,
        deck=.705, tail_top=.665, nose_round=.16, tail_round=.14, nose_pinch=.13, tail_pinch=.10, flare=.012, waist=.012, frame_tag="chrome", glass_top=.90, chin="paint", wheel="multi", tire_w=.26, extras=[("grille_bars", 1, .60, .68, .26, "chrome"), ("exhaust", 2, .32, .07)],
        decals=[F("trim", [(.40, .58), (.94, .60), (.97, .78), (.44, .74)], 1), F("headlight", [(.43, .60), (.91, .62), (.94, .755), (.46, .72)], 2), F("lit:ffffff", ellipse(.56, .665, .15, .10, 14), 3), F("lit:ffffff", ellipse(.74, .68, .15, .10, 14), 3), F("lit:e0861c", rrect(.885, .69, .06, .08, .4), 3),
                F("chrome", rrect(0, .645, .58, .13, .6), 1), F("grille", rrect(0, .645, .53, .09, .6), 2), F("grille", rrect(0, .24, 1.0, .13, .5), 2), F("lit:fff2c8", ellipse(.74, .24, .14, .09, 12), 2),
                P("trim", .31, .69, (.18, .21), (.18, .21)), P("taillight", .95, 1.0, (.32, .43), (.32, .43)),
                R("taillight", rrect(0, .69, 1.86, .22, .5), 1), R("trim", rrect(0, .69, .62, .15, .4), 2), R("lit:ff4040", rrect(.56, .69, .30, .08, .4), 2), R("lit:ffffff", rrect(.36, .69, .10, .09, .3), 2), R("lit:e0861c", rrect(.82, .69, .12, .09, .3), 2), R("trim", rrect(0, .24, 1.6, .05, .3), 1)])),
 # 1997 Ford Taurus SHO: rounded "oval" body, sloping nose with a small oval grille, oval swept
 # headlamps, a big oval lower intake, rounded boot with oval tail lamps, dual exhaust.
 # 2004 MG ZT 260: an ordinary-looking Rover 75 saloon. Upright glasshouse, short boot, twin round
 # lamps in plain housings, modest mesh grille, small lower intake, no spoiler.
 "Berkshire Greyhound":  ("mg_zt", "sedan", 4.75, 1.78, 1.42, 2.75, 0.95, 0.66, dict(rho=.62, ws=.33, rf=.46, rr=.74, bw=.86, rear_curve=.22, roof_drop=.02, tumble=.22,
        nose_top=.54, hood_f=.58, cowl=.62, belt_r=.62, deck=.70, tail_top=.66, nose_round=.10, tail_round=.10, wheel="spoke5", tire_w=.23,
        extras=[("exhaust", 2, .30, .06)],
        decals=[F("headlight", rrect(.66, .68, .44, .22, .45), 2),
                F("chrome", ellipse(.55, .68, .15, .14, 14), 3), F("lit:ffffff", ellipse(.55, .68, .11, .10, 12), 4),
                F("chrome", ellipse(.77, .68, .15, .14, 14), 3), F("lit:ffffff", ellipse(.77, .68, .11, .10, 12), 4),
                F("chrome", rrect(0, .62, .40, .24, .35), 1), F("grille", rrect(0, .62, .36, .20, .35), 2), F("chrome", ellipse(0, .64, .06, .07, 10), 3),
                F("grille", rrect(0, .28, .60, .10, .4), 2), F("trim", rrect(0, .12, 1.4, .06, .4)),
                P("taillight", .960, 1.0, (.44, .58), (.44, .60)),
                R("taillight", rrect(.74, .64, .36, .18, .4), 1), R("lit:ffffff", rrect(.84, .64, .08, .08, .3), 2),
                R("chrome", rrect(0, .66, .52, .03, .3), 1), R("trim", rrect(0, .24, 1.4, .10, .5))])),
 # 1993 Taurus SHO (2nd gen): softened three-box aero sedan, upright glasshouse, wide flush
 # wraparound headlamps with a thin slot between them and no grille, big lower intake with round
 # fog lamps, wide tail lamps joined by a red reflector band, 16" five-spoke alloys.
 "Brutus Matador":       ("ford_taurus_sho_1993", "sedan", 4.88, 1.81, 1.38, 2.69, 0.98, 0.65, dict(rho=.78, nose_round=.08, tail_round=.08, nose_top=.56, hood_f=.58, ws=.34, rf=.47, rr=.72, bw=.86,
        rear_curve=.30, ws_curve=.35, roof_drop=.03, deck=.67, tail_top=.62, tail_pinch=.06, wheel="spoke5", extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", rrect(.66, .76, .54, .30, .3), 1), F("headlight", rrect(.63, .76, .46, .24, .3), 2), F("lit:e0861c", rrect(.92, .76, .10, .24, .3), 2),
                F("grille", rrect(0, .78, .40, .05, .5), 2),
                F("grille", rrect(0, .52, .80, .16, .4), 2), F("chrome", ellipse(.74, .52, .12, .12, 12), 2), F("lit:ffffff", ellipse(.74, .52, .09, .09, 12), 3),
                F("trim", rrect(0, .36, 1.3, .06, .5)),
                P("taillight", .962, 1.0, (.44, .58), (.44, .60)),
                R("taillight", rrect(.70, .68, .48, .26, .25)), R("lit:5c0606", rrect(0, .68, .50, .12, .25), 1), R("lit:ffffff", rrect(.80, .64, .10, .07, .2), 2),
                R("trim", rrect(0, .40, .48, .17, .3)), R("trim", rrect(0, .22, 1.3, .10, .5))])),
 # 2006 607 2.7 HDi: long, tall-tailed French saloon, narrow swept headlamps, a slim
 # upper slot and a wide trapezoid lower intake (no lion badge or brand grille), long
 # horizontal tail lamps with a chrome strip across the boot, 17" seven-spoke alloys.
 "Sochaux Mistral":      ("peugeot_607", "sedan", 4.90, 1.84, 1.46, 2.80, 1.00, 0.66, dict(rho=.72, nose_round=.10, tail_round=.08, nose_top=.54, hood_f=.57, hood_u=.03, cowl=.63, ws=.34, rf=.46, rr=.72, bw=.86,
        rear_curve=.30, ws_curve=.35, roof_drop=.03, deck=.70, tail_top=.66, tail_pinch=.04, wheel="spoke7", extras=[("exhaust", 1, .30, .06)],
        decals=[F("chrome", [(.38, .58), (.95, .64), (.93, .90), (.42, .80)], 1), F("headlight", [(.41, .61), (.92, .67), (.90, .87), (.45, .78)], 2),
                F("chrome", ellipse(.58, .71, .11, .10, 12), 3), F("lit:ffffff", ellipse(.58, .71, .08, .07, 12), 4), F("lit:e0861c", rrect(.88, .76, .05, .10, .3), 3),
                F("grille", rrect(0, .76, .40, .06, .5), 2),
                F("chrome", [(-.46, .30), (.46, .30), (.40, .54), (-.40, .54)], 1), F("grille", [(-.42, .32), (.42, .32), (.37, .51), (-.37, .51)], 2),
                F("chrome", ellipse(.76, .36, .08, .07, 10), 2), F("lit:ffffff", ellipse(.76, .36, .055, .05, 10), 3),
                F("trim", rrect(0, .18, 1.3, .08, .5)),
                R("taillight", rrect(.70, .70, .56, .24, .3), 1), R("lit:ffffff", rrect(.84, .70, .09, .09, .2), 2),
                R("chrome", rrect(0, .70, .46, .035, .3), 1), R("trim", rrect(0, .26, 1.3, .10, .5))])),
 # 2009 Jaguar XF 2.7d (X250): the modern one. High waist, blunt nose, coupe roof over four doors, slim lamps swept back onto
 # the wings, a vent behind each front wheel and slim tail lamps joined by a bright blade. Own face: wide low trapezoid
 # intake with one blade across it; no upright mesh grille, no badge.
 "Berkshire Carbon":     ("jaguar_xf_27d", "sedan", 4.96, 1.88, 1.46, 2.91, 0.91, 0.74, dict(rho=.52, tumble=.33, ws=.335, rf=.485, rr=.70, bw=.905, ws_curve=.38, rear_curve=.16, roof_drop=.055, roof_crown=.02, side_glass_end=.50, nose_top=.555, hood_f=.61, hood_u=.05, hood_ridge=.03, cowl=.67, belt_r=.715,
        deck=.765, tail_top=.73, nose_round=.12, tail_round=.09, nose_pinch=.11, tail_pinch=.07, flare=.028, flare_r=1.3, waist=.014, frame_tag="chrome", glass_top=.90, chin="paint", dark_rocker=True, wheel="spoke10", tire_w=.30,
        extras=[("exhaust", 2, .33, .08), "fin"],
        decals=[F("trim", [(.47, .655), (.97, .69), (.985, .86), (.80, .845), (.50, .735)], 1), F("headlight", [(.50, .67), (.95, .705), (.965, .845), (.81, .83), (.525, .725)], 2), F("col:20242a", ellipse(.66, .745, .11, .075, 14), 3), F("lit:ffffff", ellipse(.66, .745, .075, .05, 12), 4), F("col:20242a", ellipse(.83, .775, .12, .085, 14), 3), F("lit:ffffff", ellipse(.83, .775, .08, .057, 12), 4),
                N("trim", .085, (.69, .86), (.93, .99)), N("headlight", .076, (.705, .845), (.93, .975)), N("lit:e0861c", .030, (.705, .74), (.78, .81)),
                F("chrome", [(-.33, .40), (.33, .40), (.42, .635), (-.42, .635)], 1), F("grille", [(-.31, .415), (.31, .415), (.395, .62), (-.395, .62)], 2), F("chrome", rrect(0, .52, .69, .022, .3), 3),
                F("grille", [(.52, .20), (.92, .24), (.90, .44), (.58, .36)], 1), F("chrome", [(.56, .285), (.90, .315), (.90, .335), (.565, .305)], 2), F("grille", rrect(0, .245, .74, .13, .3), 1), F("trim", rrect(0, .09, 1.6, .06, .4), 1),
                P("trim", .288, .304, (.27, .37), (.27, .37)), P("chrome", .290, .302, (.28, .295), (.28, .295)),
                T("taillight", .075, (.70, .86), (.82, .87)), T("lit:ff4a3a", .060, (.74, .765), (.82, .84)),
                R("taillight", [(.52, .74), (.97, .70), (.96, .86), (.56, .82)], 1), R("lit:ff4a3a", [(.55, .765), (.94, .74), (.94, .765), (.55, .785)], 2), R("lit:ffffff", rrect(.66, .80, .16, .025, .3), 2), R("chrome", rrect(0, .765, 1.06, .035, .3), 1),
                R("trim", rrect(0, .20, 1.5, .18, .3), 1), R("lit:8a1010", rrect(.80, .36, .18, .03, .3), 1)])),
 # 2008 MKZ 3.5 V6: mid-size near-luxury saloon on the Fusion platform, tall flat flanks,
 # high boot, big swept projector lamps in chrome, a broad chrome-framed grille with fine
 # bars (not the brand's split-wing grille), round fogs, wide tail lamps joined by a chrome
 # bar across the boot lid, 17" ten-spoke alloys.
 "Mir Cars Meridian":    ("lincoln_mkz", "sedan", 4.84, 1.83, 1.45, 2.73, 0.98, 0.65, dict(rho=.68, nose_round=.08, tail_round=.07, nose_top=.55, hood_f=.57, hood_u=.04, cowl=.63, ws=.34, rf=.47, rr=.73, bw=.86,
        rear_curve=.28, ws_curve=.30, roof_drop=.03, deck=.71, tail_top=.68, tail_pinch=.04, wheel="spoke10", extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", [(.40, .60), (.96, .63), (.94, .90), (.44, .84)], 1), F("headlight", [(.43, .63), (.93, .66), (.91, .87), (.47, .81)], 2),
                F("chrome", ellipse(.60, .73, .10, .10, 12), 3), F("lit:ffffff", ellipse(.60, .73, .07, .07, 12), 4), F("lit:e0861c", rrect(.88, .76, .05, .09, .3), 3),
                F("chrome", rrect(0, .66, .74, .30, .25), 1), F("grille", rrect(0, .66, .66, .23, .25), 2),
                F("chrome", rrect(0, .62, .64, .015, .5), 3), F("chrome", rrect(0, .70, .64, .015, .5), 3),
                F("grille", rrect(0, .36, .62, .12, .4), 2),
                F("chrome", ellipse(.76, .36, .08, .08, 10), 2), F("lit:ffffff", ellipse(.76, .36, .055, .055, 10), 3),
                F("trim", rrect(0, .18, 1.3, .08, .5)),
                R("taillight", rrect(.74, .72, .44, .26, .3), 1), R("lit:ffffff", rrect(.86, .70, .08, .08, .2), 2),
                R("chrome", rrect(0, .74, .62, .05, .3), 1), R("trim", rrect(0, .28, 1.3, .10, .5))])),
 # 1999 Lincoln Continental: long, soft-edged aero sedan, wide wraparound lamps, narrow
 # chrome waterfall grille, full-width red light bar across the boot lid.
 "Brutus Ambassador":    ("lincoln_continental", "lux", 5.29, 1.87, 1.42, 2.77, 1.12, 0.68, dict(rho=.72, nose_round=.14, tail_round=.14, nose_top=.50, hood_f=.58, cowl=.64,
        belt_r=.66, deck=.68, tail_top=.64, ws=.34, rf=.47, rr=.73, bw=.85, roof_drop=.02, ws_curve=.25, wheel="multi", tire_w=.24,
        extras=[("grille_bars", -5, .48, .76, .14, "chrome")],
        decals=[F("chrome", rrect(.66, .67, .58, .27, .5), 1), F("headlight", rrect(.66, .67, .54, .23, .5), 2), F("lit:e0861c", rrect(.90, .66, .07, .20, .4), 3),
                F("chrome", rrect(0, .62, .36, .34, .25), 1), F("grille", rrect(0, .62, .31, .29, .25), 2),
                F("chrome", rrect(0, .30, 1.6, .03, .3), 1), F("trim", rrect(0, .12, 1.5, .10, .4)),
                P("taillight", .962, 1.0, (.42, .58), (.42, .60)),
                R("taillight", rrect(0, .70, 1.90, .17, .35), 1), R("lit:ff4040", rrect(0, .70, 1.80, .04, .3), 2), R("chrome", rrect(0, .58, 1.4, .03, .3), 1),
                R("trim", rrect(0, .22, 1.5, .12, .4))])),
 # 2003 Mercedes S320 CDI (W220): smooth arched roof, swept twin-oval lamps in one lens, upright
 # chrome grille with the star on top, wedge tail lamps with a chrome strip between them.
 "Kronstadt Baron":      ("mercedes_s320_cdi_w220", "lux", 5.04, 1.86, 1.44, 2.97, 0.95, 0.68, dict(rho=.85, nose_round=.10, tail_round=.10, nose_top=.52, hood_f=.56, cowl=.64,
        belt_r=.66, deck=.68, tail_top=.63, ws=.33, rf=.46, rr=.74, bw=.86, roof_drop=.05, ws_curve=.30, tumble=.30, nose_pinch=.05, wheel="spoke7", tire_w=.25, extras=[("exhaust", 2, .32, .07)],
        decals=[F("chrome", peanut((.53, .66, .28, .26), (.77, .65, .32, .28)), 1), F("headlight", peanut((.53, .66, .24, .22), (.77, .65, .28, .24)), 2),
                F("chrome", ellipse(.53, .66, .15, .13, 14), 3), F("lit:ffffff", ellipse(.53, .66, .115, .10, 12), 4),
                F("chrome", ellipse(.77, .65, .17, .14, 14), 3), F("lit:ffffff", ellipse(.77, .65, .13, .11, 12), 4),
                F("chrome", [(-.27, .46), (.27, .46), (.24, .78), (-.24, .78)], 1), F("grille", [(-.23, .49), (.23, .49), (.21, .75), (-.21, .75)], 2),
                F("chrome", rrect(0, .57, .42, .025, .3), 3), F("chrome", rrect(0, .66, .40, .025, .3), 3),
                F("chrome", ellipse(0, .84, .10, .12, 14), 2), F("grille", ellipse(0, .84, .075, .09, 14), 3),
                F("grille", rrect(0, .24, .80, .14, .5), 2), F("trim", rrect(0, .10, 1.4, .08, .4)),
                P("taillight", .960, 1.0, (.44, .60), (.44, .62)),
                R("taillight", [(.42, .58), (.96, .56), (.95, .78), (.50, .74)], 1), R("lit:ffffff", rrect(.74, .64, .12, .05, .3), 2),
                R("chrome", rrect(0, .67, .54, .035, .3), 1), R("trim", rrect(0, .22, 1.4, .12, .5))])),
 "Brutus Matador II":    ("ford_taurus_sho_2011", "lux", 5.15, 1.94, 1.54, 2.87, 1.05, 0.71, dict(rho=.62, nose_round=.08, tail_round=.08, nose_top=.60, hood_f=.58, hood_u=.035, cowl=.64, plate_y=.28,
        belt_r=.71, deck=.71, tail_top=.67, tail_bot=.24, ws=.34, rf=.47, rr=.72, bw=.87, rear_curve=.30, ws_curve=.30, roof_drop=.05, tumble=.24,
        glass_top=.86, sill=.17, nose_pinch=.07, tail_pinch=.05, wheel="spoke5", tire_w=.26, extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", rrect(.68, .72, .46, .20, .45), 1), F("headlight", rrect(.68, .72, .41, .15, .45), 2),
                F("chrome", rrect(0, .56, .70, .44, .22), 1), F("grille", rrect(0, .56, .63, .37, .22), 2),
                F("grille", rrect(0, .22, .95, .14, .4), 2), F("trim", rrect(.76, .26, .13, .08, .4), 3), F("trim", rrect(0, .10, 1.4, .08, .4)),
                P("taillight", .958, 1.0, (.30, .48), (.30, .50)),
                R("taillight", rrect(.70, .68, .44, .18, .35)), R("chrome", rrect(0, .69, .40, .05, .3), 1), R("trim", rrect(0, .16, 1.5, .12, .3))])),
 "Kaze Typhoon":         ("mazdaspeed_6", "sedan", 4.75, 1.78, 1.44, 2.68, 0.95, 0.65, dict(rho=.70, nose_round=.10, tail_round=.10, nose_top=.55, hood_f=.57, hood_u=.04, cowl=.64, plate_y=.40,
        belt_r=.66, deck=.68, tail_top=.63, ws=.35, rf=.50, rr=.73, bw=.86, rear_curve=.30, ws_curve=.35, roof_drop=.03, tumble=.30, nose_pinch=.08, tail_pinch=.06,
        wheel="spoke5", tire_w=.25, extras=[("scoop", True), ("exhaust", 2, .30, .07)],
        decals=[F("chrome", ellipse(.64, .70, .52, .23, 16, -12), 1), F("headlight", ellipse(.64, .70, .47, .19, 16, -12), 2), F("lit:e0861c", ellipse(.88, .66, .06, .08, 10), 3),
                F("chrome", [(-.27, .44), (.27, .44), (.33, .64), (0, .72), (-.33, .64)], 1), F("grille", [(-.23, .47), (.23, .47), (.29, .63), (0, .69), (-.29, .63)], 2),
                F("grille", rrect(0, .23, .86, .20, .45), 2), F("headlight", ellipse(.74, .25, .10, .10, 10), 3), F("trim", rrect(.74, .25, .17, .15, .6), 2), F("trim", rrect(0, .10, 1.4, .08, .4)),
                P("taillight", .960, 1.0, (.28, .48), (.28, .50)),
                R("taillight", ellipse(.70, .66, .42, .26, 16)), R("chrome", ellipse(.74, .66, .17, .15, 12), 2), R("lit:5c0606", ellipse(.74, .66, .12, .10, 10), 3),
                R("chrome", rrect(0, .70, .46, .04, .3), 2), R("trim", rrect(0, .16, 1.5, .12, .3))])),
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
 # 2004 VW Golf 1.9 TDI (Mk5), chipped: tall two-box hatch, stubby bonnet, thick rear pillar, teardrop lamps
 # with twin round lenses, slim slatted grille, round-in-round tail lamps, one huge exhaust.
 "Schroder Smokescreen": ("vw_golf_mk5", "hatch", 4.20, 1.76, 1.48, 2.578, 0.87, 0.65, dict(rho=.62, ws=.325, rf=.485, rr=.865, bw=.965, rear_end=.70, rear_curve=.12, ws_curve=.34, roof_drop=.035, tumble=.25, side_glass_end=.04,
        nose_top=.55, hood_f=.58, hood_u=.05, cowl=.64, belt_r=.68, deck=.70, tail_top=.69, nose_round=.13, tail_round=.09, nose_pinch=.09, tail_pinch=.06, bpillar=.565, pillars=[(.735, .014, "trim")],
        wheel="spoke5", tire_w=.27, flare=.015, chin="paint", dark_rocker=True, belt_strip="trim", extras=[("exhaust", 1, .28, .07, .055), ("roof_wing", "paint", "rr", .72)],
        decals=[F("chrome", [(.40, .56), (.84, .52), (.96, .66), (.90, .84), (.70, .82), (.42, .70)], 1), F("trim", [(.43, .58), (.83, .545), (.93, .67), (.88, .81), (.70, .79), (.45, .685)], 2),
                F("lit:ffffff", ellipse(.58, .65, .17, .17, 14), 3), F("lit:ffffff", ellipse(.78, .67, .20, .20, 14), 3), F("lit:e0861c", ellipse(.885, .75, .07, .09, 10), 4),
                F("grille", rrect(0, .64, .66, .15, .3), 2), F("chrome", rrect(0, .64, .62, .018, .3), 3), F("chrome", ellipse(0, .64, .15, .17, 16), 4), F("grille", ellipse(0, .64, .11, .125, 16), 5),
                F("grille", rrect(0, .27, .92, .18, .3), 2), F("grille", rrect(.74, .25, .26, .13, .4), 2), F("lit:ffffff", ellipse(.74, .25, .11, .09, 10), 3),
                P("trim", .33, .66, (.17, .21), (.17, .21)),
                P("taillight", .960, 1.0, (.29, .42), (.29, .42)),
                R("taillight", rrect(.76, .74, .40, .34, .7), 1), R("lit:ff5a4a", ellipse(.82, .76, .20, .24, 14), 2), R("taillight", ellipse(.82, .76, .11, .13, 12), 3), R("lit:ffffff", ellipse(.64, .72, .11, .13, 12), 2),
                R("chrome", ellipse(0, .76, .14, .15, 16), 2), R("trim", rrect(0, .22, 1.6, .15, .3), 1), R("grille", ellipse(.52, .28, .46, .32, 14), 2)])),
 "Strandberg Courier":   ("volvo_s40_d5", "sedan", 4.48, 1.77, 1.45, 2.64, 0.86, 0.63, dict(rho=.62, nose_round=.10, tail_round=.08, nose_top=.56, hood_f=.57, hood_u=.04, cowl=.63, plate_y=.42,
        belt_r=.67, deck=.70, tail_top=.66, ws=.36, rf=.51, rr=.76, bw=.86, rear_curve=.40, ws_curve=.35, roof_drop=.03, tumble=.28, nose_pinch=.08, tail_pinch=.05,
        wheel="spoke7", tire_w=.24, extras=[("exhaust", 1, .30, .07)],
        decals=[F("chrome", [(.42, .62), (.95, .58), (.93, .80), (.50, .80)], 1), F("headlight", [(.46, .64), (.91, .61), (.89, .77), (.53, .77)], 2), F("lit:e0861c", rrect(.88, .64, .05, .06, .4), 3),
                F("chrome", [(-.30, .50), (.30, .50), (.33, .72), (-.33, .72)], 1), F("grille", [(-.27, .53), (.27, .53), (.30, .69), (-.30, .69)], 2),
                F("chrome", [(-.30, .55), (-.24, .51), (.30, .67), (.24, .71)], 3), F("chrome", ellipse(0, .61, .09, .09, 12), 4),
                F("grille", rrect(0, .22, .68, .14, .4), 2), F("headlight", rrect(.74, .23, .12, .06, .4), 3), F("trim", rrect(0, .09, 1.4, .07, .4)),
                P("taillight", .930, 1.0, (.40, .70), (.40, .74)),
                R("taillight", [(.66, .44), (.96, .42), (.96, .86), (.80, .86), (.80, .58), (.66, .58)]), R("chrome", rrect(0, .66, .30, .05, .3), 2),
                R("trim", rrect(0, .16, 1.5, .12, .3))])),
 "Brutus Sunstrike":     ("pontiac_solstice_gxp", "roadster", 3.99, 1.81, 1.27, 2.42, 0.80, 0.68, dict(rho=1.0, nose_round=.22, tail_round=.16, nose_top=.42, hood_f=.55, cowl=.66, belt_r=.70,
        deck=.72, tail_top=.66, ws=.42, bw=.78, cockpit=(.50, .70), drive="L", flare=.035, waist=.02, wheel="spoke5", tire_w=.27, extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", ellipse(.64, .68, .40, .26, 14, -12), 1), F("headlight", ellipse(.64, .68, .35, .21, 14, -12), 2), F("lit:e0861c", ellipse(.90, .62, .05, .08, 10), 3),
                F("chrome", rrect(.16, .44, .26, .20, .5), 1), F("grille", rrect(.16, .44, .22, .16, .5), 2), F("chrome", [(0, .36), (.05, .52), (-.05, .52)], 3),
                F("grille", rrect(0, .18, .80, .12, .4), 2), F("trim", rrect(0, .08, 1.3, .07, .4)),
                R("chrome", rrect(.66, .66, .44, .20, .4), 1), R("taillight", rrect(.66, .66, .40, .16, .4), 2),
                R("trim", rrect(0, .24, 1.1, .12, .5))])),
 "Eisenach Lynx":        ("bmw_635d", "coupe", 4.82, 1.86, 1.37, 2.78, 0.95, 0.68, dict(tumble=.36, rf=.525, rr=.655, ws_curve=.42, rear_curve=.22, roof_drop=.045, side_glass_end=.40, frame_tag="trim", chin="paint", dark_rocker=True, rho=1.0, nose_round=.08, tail_round=.10, nose_top=.52, nose_pinch=.06, hood_f=.58, hood_ridge=.03, cowl=.66, belt_r=.68,
        deck=.72, tail_top=.64, ws=.375, bw=.865, flare=.02, waist=.015, wheel="spoke7", tire_w=.28, extras=[("exhaust", 2, .30, .07)],
        decals=[F("chrome", [(.40, .60), (.95, .56), (.94, .76), (.46, .72)], 1), F("headlight", [(.43, .62), (.92, .58), (.91, .73), (.48, .70)], 2),
                F("trim", [(.42, .70), (.93, .74), (.93, .78), (.44, .75)], 3),
                F("chrome", ellipse(.57, .65, .16, .14, 14), 3), F("lit:ffffff", ellipse(.57, .65, .11, .09, 12), 4),
                F("chrome", ellipse(.78, .64, .16, .14, 14), 3), F("lit:ffffff", ellipse(.78, .64, .11, .09, 12), 4), F("lit:e0861c", rrect(.91, .62, .04, .06, .4), 3),
                F("chrome", rrect(0, .26, 1.00, .22, .4), 1), F("grille", rrect(0, .26, .94, .18, .4), 2), F("headlight", ellipse(.72, .25, .08, .08, 10), 3),
                F("trim", rrect(0, .09, 1.4, .07, .4)),
                R("taillight", [(.36, .58), (.96, .56), (.96, .80), (.62, .80), (.62, .70), (.36, .70)], 1), R("lit:ff4040", rrect(.70, .63, .44, .03, .3), 2), R("lit:ff4040", rrect(.79, .75, .24, .03, .3), 2),
                R("chrome", rrect(0, .64, .44, .04, .3), 2), R("trim", rrect(0, .24, 1.2, .12, .5))])),
 # 2003 XK8 Convertible: long low bonnet with a soft central bulge, cabin set far back,
 # oval lamp units with twin round lenses, a plain body-colour lower intake (no chrome
 # oval mouth), slim wraparound tail lamps on a rounded tail, 18" five-spoke alloys.
 "Berkshire Falcon":     ("jaguar_xk8_convertible", "roadster", 4.76, 1.83, 1.31, 2.59, 0.98, 0.68, dict(rho=1.0, nose_round=.18, tail_round=.18, nose_top=.52, nose_pinch=.08, hood_f=.62, hood_ridge=.025, cowl=.68, belt_r=.66,
        deck=.70, tail_top=.60, tail_pinch=.08, ws=.42, bw=.80, cockpit=(.53, .76), rear_seats=True, drive="L", flare=.03, waist=.02, wheel="spoke5", tire_w=.25, extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", ellipse(.67, .68, .48, .32, 16, -6), 1), F("headlight", ellipse(.67, .68, .43, .27, 16, -6), 2),
                F("chrome", ellipse(.56, .68, .15, .15, 12), 3), F("lit:ffffff", ellipse(.56, .68, .11, .11, 12), 4),
                F("chrome", ellipse(.77, .66, .15, .15, 12), 3), F("lit:ffffff", ellipse(.77, .66, .11, .11, 12), 4), F("lit:e0861c", ellipse(.90, .64, .05, .08, 10), 3),
                F("grille", rrect(0, .40, .66, .24, .7), 2), F("grille", rrect(.80, .36, .16, .10, .5), 2),
                F("trim", rrect(0, .22, 1.3, .06, .5)),
                R("taillight", rrect(.74, .66, .42, .16, .5), 1), R("lit:ffffff", rrect(.86, .66, .08, .07, .4), 2),
                R("chrome", rrect(0, .60, .44, .03, .3), 1), R("trim", rrect(0, .24, 1.2, .12, .5))])),
 # 1994 Toyota MR2 (SW20): short low wedge nose with closed pop-up lamps, cabin well forward, flat
 # engine deck behind an upright rear window, intakes behind the doors, wide twin tail lamps.
 "Kuro Kitsune":         ("toyota_mr2_sw20", "mid", 4.17, 1.70, 1.24, 2.40, 0.86, 0.62, dict(rho=.85, nose_top=.42, hood_f=.50, hood_u=.10, cowl=.58, belt_r=.64, deck=.68, tail_top=.66, tail_bot=.24, sill=.13,
        ws=.29, rf=.47, rr=.59, bw=.74, rear_curve=.30, ws_curve=.25, roof_drop=.03, tumble=.38, side_glass_end=.10, fender=.03, fender_base=.0, nose_round=.14, tail_round=.09, nose_pinch=.12, tail_pinch=.07,
        flare=.012, waist=.008, wheel="spoke5", tire_w=.25, extras=["ducktail", ("exhaust", 2, .30, .07)],
        decals=[F("trim", rrect(0, .30, 1.30, .24, .5), 1), F("grille", rrect(0, .30, .96, .17, .5), 2), F("headlight", ellipse(.58, .30, .13, .13, 12), 2),
                F("chrome", rrect(.72, .62, .40, .16, .5), 1), F("lit:e0861c", rrect(.76, .62, .28, .11, .5), 2), F("lit:ffffff", rrect(.58, .62, .08, .11, .5), 2),
                P("trim", .060, .064, (.62, .82), (.62, .82)), P("trim", .130, .134, (.62, .82), (.62, .82)), P("trim", .060, .134, (.62, .628), (.62, .628)), P("trim", .060, .134, (.812, .82), (.812, .82)),
                P("trim", .632, .690, (.25, .44), (.27, .42)), P("grille", .640, .682, (.28, .41), (.30, .39)),
                P("trim", .80, .90, (.80, 1.0), (.80, 1.0)),
                P("taillight", .965, 1.0, (.42, .62), (.42, .62)),
                R("trim", rrect(0, .68, 1.86, .28, .3), 1), R("taillight", rrect(.64, .68, .50, .22, .3), 2), R("lit:5c0606", ellipse(.52, .68, .17, .15, 14), 3), R("lit:5c0606", ellipse(.76, .68, .17, .15, 14), 3),
                R("trim", rrect(0, .20, 1.4, .14, .4), 1)])),
 "Kaze Sprite":          ("mazda_mx5_nb", "roadster", 3.95, 1.68, 1.23, 2.27, 0.76, 0.58, dict(rho=1.0, nose_round=.22, tail_round=.18, nose_top=.42, hood_f=.55, cowl=.66, belt_r=.70,
        deck=.72, tail_top=.64, ws=.44, bw=.74, cockpit=(.52, .72), drive="L", flare=.03, waist=.015, wheel="spoke5", tire_w=.24, extras=[("exhaust", 1, .30, .06)],
        decals=[F("chrome", ellipse(.66, .66, .36, .24, 14, -8), 1), F("headlight", ellipse(.66, .66, .31, .19, 14, -8), 2), F("lit:e0861c", ellipse(.88, .62, .05, .07, 10), 3),
                F("chrome", ellipse(0, .36, .52, .22, 16), 1), F("grille", ellipse(0, .36, .46, .17, 16), 2), F("trim", rrect(0, .09, 1.3, .07, .4)),
                R("chrome", ellipse(.68, .64, .38, .24, 14), 1), R("taillight", ellipse(.68, .64, .34, .20, 14), 2), R("lit:e0861c", ellipse(.78, .64, .10, .08, 10), 3),
                R("trim", rrect(0, .24, 1.1, .12, .5))])),
 "Tsubasa Raiden":       ("honda_civic_type_r", "hatch", 4.14, 1.70, 1.43, 2.57, 0.82, 0.62, dict(ws=.22, rf=.47, nose_top=.54, hood_f=.60, hood_u=.06, cowl=.62, belt_r=.64, deck=.70, tail_top=.68, ws_curve=.15, tumble=.42,
        nose_round=.10, wheel="spoke5", tire_w=.24, extras=[("exhaust", 1, .30, .08)],
        decals=[F("chrome", [(.36, .60), (.95, .54), (.93, .78), (.42, .74)], 1), F("headlight", [(.39, .62), (.92, .56), (.90, .75), (.45, .72)], 2), F("lit:e0861c", rrect(.88, .60, .05, .06, .4), 3),
                F("chrome", rrect(0, .62, .62, .12, .4), 1), F("grille", rrect(0, .62, .56, .08, .4), 2),
                F("grille", rrect(0, .26, .86, .20, .4), 2), F("trim", rrect(0, .26, .92, .26, .4), 1), F("headlight", ellipse(.74, .27, .08, .08, 10), 3),
                F("trim", rrect(0, .09, 1.4, .07, .4)),
                P("taillight", .955, 1.0, (.42, .66), (.42, .70)),
                R("taillight", [(.60, .44), (.96, .44), (.96, .82), (.84, .82), (.84, .58), (.60, .58)], 1), R("lit:e0861c", rrect(.72, .51, .16, .05, .3), 2),
                R("trim", rrect(0, .20, 1.5, .14, .3))])),
 "Brutus Roadstar":     ("ford_thunderbird", "roadster", 4.73, 1.83, 1.30, 2.72, 0.98, 0.66, dict(rho=1.0, nose_round=.25, tail_round=.18, nose_top=.44, hood_f=.55, cowl=.64, belt_r=.64,
        deck=.66, tail_top=.62, ws=.40, bw=.84, cockpit=(.50, .72), drive="L", flare=.02, waist=.015, wheel="spoke5", extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", ellipse(0, .42, .62, .24, 18), 1), F("grille", ellipse(0, .42, .56, .19, 18), 2),
                F("chrome", ellipse(.66, .66, .36, .26, 14, -18), 1), F("headlight", ellipse(.66, .66, .31, .21, 14, -18), 2),
                F("lit:e0861c", ellipse(.92, .60, .06, .09, 10), 2),
                R("chrome", ellipse(.70, .66, .28, .30, 16), 1), R("taillight", ellipse(.70, .66, .24, .26, 16), 2),
                R("trim", rrect(0, .30, 1.1, .10, .5))])),
 # 2010 Jaguar XJ 5.0 (X351): long, low limousine with a coupe-like roof falling into a high short tail. Own face: slim swept
 # lamps over one plain wide barred slot; upright slim tail lamps. No mesh grille, no badge.
 "Berkshire Burmese":    ("jaguar_xj_2010", "sedan", 5.12, 1.89, 1.45, 3.03, 0.93, 0.70, dict(rho=.92, nose_round=.13, tail_round=.12, nose_top=.53, hood_f=.57, hood_u=.045, hood_ridge=.02, cowl=.63, belt_r=.67,
        ws=.335, rf=.475, rr=.745, bw=.925, ws_curve=.45, rear_curve=.42, roof_drop=.045, roof_crown=.03, deck=.71, tail_top=.66, nose_pinch=.10, tail_pinch=.10, tumble=.33, flare=.018, waist=.012, side_glass_end=.50,
        frame_tag="chrome", glass_top=.90, chin="paint", dark_rocker=True,
        wheel="multi", tire_w=.28, extras=[("grille_bars", 3, .60, .56, .20), ("exhaust", 2, .34, .07)],
        decals=[F("trim", [(.44, .73), (.97, .66), (.98, .80), (.50, .81)], 1), F("headlight", [(.48, .735), (.94, .68), (.95, .785), (.53, .795)], 2),
                F("lit:ffffff", rrect(.63, .765, .12, .05, .4), 3), F("lit:ffffff", rrect(.81, .745, .12, .05, .4), 3), F("lit:e0861c", rrect(.92, .73, .035, .07, .4), 3),
                F("chrome", rrect(0, .56, .74, .26, .35), 1), F("grille", rrect(0, .56, .68, .21, .35), 2),
                F("grille", rrect(0, .24, .90, .11, .4), 1), F("trim", rrect(.78, .27, .22, .12, .5), 1), F("chrome", rrect(.78, .23, .20, .02, .3), 2), F("trim", rrect(0, .10, 1.4, .07, .4), 1),
                P("chrome", .335, .350, (.44, .62), (.44, .62)),
                P("taillight", .962, 1.0, (.40, .58), (.42, .60)),
                R("taillight", [(.66, .86), (.97, .82), (.95, .36), (.80, .36)], 1), R("lit:ff4040", [(.78, .78), (.85, .77), (.88, .44), (.85, .44)], 2),
                R("chrome", rrect(0, .66, .90, .03, .3), 1), R("trim", rrect(0, .18, 1.3, .18, .4), 1)])),
 "Berkshire Mocha":      ("jaguar_xj8_2006", "lux", 5.09, 1.87, 1.45, 3.03, 0.96, 0.69, dict(rho=1.0, nose_round=.14, nose_top=.40, hood_f=.53, hood_u=.06, hood_ridge=.035,
        fender=.04, fender_base=.0, rr=.68, bw=.84, rear_curve=.40, ws=.35, rf=.47, roof_drop=.04, deck=.60, tail_top=.50, tail_round=.12, tail_pinch=.12, wheel="spoke7",
        extras=[("exhaust", 2, .30, .06)],
        decals=[F("chrome", ellipse(.50, .62, .15, .29, 14), 1), F("headlight", ellipse(.50, .62, .12, .24, 14), 2),
                F("chrome", ellipse(.77, .62, .18, .33, 14), 1), F("headlight", ellipse(.77, .62, .15, .28, 14), 2),
                F("chrome", rrect(0, .50, .36, .30, .2), 1), F("grille", rrect(0, .50, .31, .25, .2), 2),
                F("grille", rrect(0, .18, .70, .10, .5)), F("trim", ellipse(.72, .20, .07, .10, 10), 2),
                P("taillight", .960, 1.0, (.28, .42), (.28, .44)), R("taillight", rrect(.78, .60, .26, .22, .6)), R("chrome", rrect(0, .62, .8, .04, .2), 2)])),
 "Brutus Mammoth":       ("chevrolet_trailblazer_ss", "suv", 4.87, 1.90, 1.70, 2.87, 0.92, 0.76, dict(wheel="spoke5", tire_w=.29, rho=.32, rr=.88, bw=.97, rear_end=.84, rear_curve=.08, tumble=.14,
        roof_drop=.015, ws=.34, rf=.45, side_glass_end=.72, nose_top=.62, hood_f=.60, hood_u=.04, nose_pinch=.04, sill=.22, dark_rocker=True,
        extras=["roof_rails", ("grille_bars", 1, .60, .68, .50), ("exhaust", 1, .34, .06, .035)],
        decals=[F("chrome", rrect(.76, .66, .40, .32, .25), 1), F("headlight", rrect(.76, .66, .35, .27, .25), 2), F("chrome", rrect(0, .62, 1.0, .46, .2), 1), F("grille", rrect(0, .62, .92, .40, .2), 2),
                F("grille", rrect(0, .30, 1.05, .20, .3), 2), F("trim", rrect(0, .18, 1.6, .18, .3)),
                P("taillight", .955, 1.0, (.30, .70), (.30, .70)), R("taillight", rrect(.86, .62, .16, .44, .3)),
                R("chrome", rrect(0, .60, .40, .08, .3), 1), R("trim", rrect(0, .12, 1.6, .16, .2))])),
 # 2006 Saab 9-5 Aero SportCombi: chrome-ringed "spectacle" lamps, three-part grille, rising window
 # line, fast tailgate, very tall lamps either side of the glass.
 "Strandberg Slipstream": ("saab_95_sportcombi", "wagon", 4.84, 1.79, 1.46, 2.703, 0.95, 0.65, dict(rho=.60, ws=.335, rf=.46, rr=.915, bw=.98, rear_end=.70, rear_curve=.10, ws_curve=.32, roof_drop=.03, tumble=.27, side_glass_end=.72,
        nose_top=.52, hood_f=.57, hood_u=.05, cowl=.63, belt_r=.68, deck=.68, tail_top=.68, nose_round=.11, tail_round=.09, nose_pinch=.08, tail_pinch=.05, wheel="spoke5", tire_w=.25,
        extras=["roof_rails", ("exhaust", 1, .30, .07, .034)],
        decals=[F("chrome", rrect(.66, .66, .58, .34, .45), 1), F("headlight", rrect(.66, .66, .50, .25, .45), 2), F("lit:ffffff", ellipse(.56, .66, .13, .14, 12), 3), F("lit:ffffff", ellipse(.76, .66, .13, .14, 12), 3),
                F("chrome", [(-.22, .50), (.22, .50), (.28, .78), (-.28, .78)], 1), F("grille", [(-.19, .53), (.19, .53), (.24, .75), (-.24, .75)], 2),
                F("chrome", rrect(-.08, .64, .025, .22, .2), 3), F("chrome", rrect(.08, .64, .025, .22, .2), 3),
                F("grille", rrect(0, .25, .74, .16, .4), 2), F("grille", rrect(.70, .25, .28, .15, .4), 2), F("lit:ffffff", ellipse(.72, .25, .10, .09, 10), 3), F("trim", rrect(0, .09, 1.4, .07, .4)),
                P("taillight", .955, 1.0, (.26, .42), (.26, .42)),
                R("taillight", rrect(.84, .70, .24, .52, .3), 1), R("lit:ffffff", rrect(.84, .62, .16, .09, .3), 2), R("chrome", rrect(0, .74, .70, .05, .3), 2),
                R("trim", rrect(0, .20, 1.5, .14, .4))])),
 # 2004 Ford Mondeo ST220 Estate: big wedge lamps, wide mesh grille over a full-width mesh intake with
 # round fogs, square-shouldered boxy estate tail with tall corner lamps, twin pipes.
 "Brutus Picador":       ("ford_mondeo_st220_estate", "wagon", 4.80, 1.81, 1.45, 2.754, 0.90, 0.67, dict(rho=.42, ws=.33, rf=.46, rr=.94, bw=.985, rear_end=.68, rear_curve=.05, ws_curve=.25, roof_drop=.02, tumble=.24, side_glass_end=.82,
        nose_top=.53, hood_f=.58, hood_u=.05, cowl=.64, belt_r=.66, deck=.66, tail_top=.66, nose_round=.09, tail_round=.06, nose_pinch=.07, tail_pinch=.03, wheel="multi", tire_w=.27,
        extras=["roof_rails", ("exhaust", 2, .32, .07)],
        decals=[F("chrome", [(.40, .56), (.95, .60), (.92, .84), (.52, .80)], 1), F("headlight", [(.43, .58), (.92, .62), (.89, .81), (.54, .77)], 2), F("lit:ffffff", ellipse(.64, .69, .16, .14, 12), 3), F("lit:e0861c", rrect(.86, .71, .07, .12, .3), 3),
                F("chrome", [(-.28, .54), (.28, .54), (.34, .76), (-.34, .76)], 1), F("grille", [(-.25, .57), (.25, .57), (.31, .73), (-.31, .73)], 2), F("chrome", ellipse(0, .84, .13, .08, 12), 2),
                F("grille", [(-.52, .14), (.52, .14), (.46, .38), (-.46, .38)], 2), F("trim", ellipse(.74, .26, .22, .19, 14), 2), F("chrome", ellipse(.74, .26, .15, .13, 12), 3), F("lit:ffffff", ellipse(.74, .26, .11, .09, 12), 4),
                P("taillight", .962, 1.0, (.24, .42), (.24, .42)),
                R("taillight", [(.70, .46), (.97, .46), (.97, .94), (.78, .94)], 1), R("lit:ffffff", rrect(.86, .62, .16, .09, .2), 2), R("chrome", rrect(0, .72, .60, .045, .3), 2),
                R("trim", rrect(0, .20, 1.6, .15, .3))])),
 # 1999 Audi S4 Avant (B5): compact, slab-sided, upright clear lamps, wide barred grille, two big lower
 # intakes, silver mirrors, small upright corner lamps, raked tailgate, twin pipes.
 "Schroder Blitz":       ("audi_s4_avant_b5", "wagon", 4.48, 1.73, 1.40, 2.607, 0.89, 0.66, dict(rho=.62, ws=.34, rf=.475, rr=.915, bw=.98, rear_end=.70, rear_curve=.10, ws_curve=.30, roof_drop=.03, tumble=.28, side_glass_end=.72,
        nose_top=.53, hood_f=.57, hood_u=.04, cowl=.64, belt_r=.68, deck=.68, tail_top=.68, nose_round=.09, tail_round=.08, nose_pinch=.06, tail_pinch=.04, flare=.014, wheel="spoke10", tire_w=.28,
        extras=["roof_rails", ("grille_bars", 4, .56, .74, .28), ("exhaust", 2, .32, .07)],
        decals=[F("chrome", [(.38, .54), (.95, .57), (.92, .79), (.38, .79)], 1), F("headlight", [(.41, .565), (.92, .59), (.89, .765), (.41, .765)], 2), F("lit:ffffff", ellipse(.52, .67, .14, .14, 12), 3), F("lit:ffffff", ellipse(.69, .67, .14, .14, 12), 3), F("lit:e0861c", [(.82, .59), (.92, .595), (.89, .76), (.82, .76)], 3),
                F("chrome", [(-.29, .52), (.29, .52), (.33, .79), (-.33, .79)], 1), F("grille", [(-.26, .55), (.26, .55), (.30, .76), (-.30, .76)], 2),
                F("grille", rrect(0, .24, .62, .18, .3), 2), F("grille", rrect(.66, .24, .50, .22, .3), 2), F("lit:ffffff", ellipse(.60, .24, .12, .11, 12), 3), F("trim", rrect(0, .08, 1.5, .05, .3)),
                P("trim", .32, .68, (.17, .21), (.17, .21)),
                P("taillight", .960, 1.0, (.28, .41), (.28, .41)),
                R("taillight", rrect(.80, .72, .32, .30, .2), 1), R("lit:e0861c", rrect(.80, .80, .26, .07, .3), 2), R("lit:ffffff", rrect(.80, .65, .26, .06, .3), 2),
                R("trim", rrect(0, .22, 1.6, .15, .3))])),
 # 2004 BMW 530d Touring (E61): swept "eyebrow" lamps, one wide slim grille (no kidneys), long bonnet and short front overhang,
 # tapering roof, L-shaped lamps running into the tailgate.
 "Eisenach Caracal":     ("bmw_530d_e61", "wagon", 4.84, 1.85, 1.49, 2.886, 0.83, 0.68, dict(rho=.62, ws=.355, rf=.485, rr=.925, bw=.985, rear_end=.70, rear_curve=.10, ws_curve=.32, roof_drop=.035, tumble=.26, side_glass_end=.76,
        nose_top=.55, hood_f=.60, hood_u=.05, hood_ridge=.018, cowl=.65, belt_r=.68, deck=.68, tail_top=.68, nose_round=.10, tail_round=.08, nose_pinch=.07, tail_pinch=.04, waist=.008, wheel="spoke7", tire_w=.27,
        extras=["roof_rails", ("exhaust", 1, .30, .07, .034)],
        decals=[F("chrome", [(.36, .60), (.88, .56), (.96, .86), (.80, .80), (.40, .74)], 1), F("headlight", [(.39, .62), (.86, .585), (.92, .81), (.79, .77), (.42, .72)], 2), F("lit:e0861c", [(.44, .725), (.80, .775), (.91, .81), (.90, .77), (.80, .74), (.44, .695)], 3),
                F("chrome", ellipse(.55, .65, .16, .13, 14), 3), F("lit:ffffff", ellipse(.55, .65, .11, .09, 12), 4), F("chrome", ellipse(.75, .66, .16, .14, 14), 3), F("lit:ffffff", ellipse(.75, .66, .11, .10, 12), 4),
                F("chrome", rrect(0, .60, .56, .17, .4), 1), F("grille", rrect(0, .60, .51, .12, .4), 2), F("chrome", rrect(0, .60, .50, .022, .3), 3),
                F("grille", rrect(0, .23, .84, .16, .4), 2), F("grille", rrect(.72, .25, .26, .14, .4), 2), F("lit:ffffff", ellipse(.72, .25, .10, .09, 10), 3), F("trim", rrect(0, .09, 1.4, .07, .4)),
                P("taillight", .945, 1.0, (.32, .42), (.30, .42)),
                R("taillight", [(.52, .66), (.96, .60), (.96, .92), (.82, .92), (.78, .80), (.52, .78)], 1), R("lit:ff4040", rrect(.74, .71, .36, .035, .3), 2), R("lit:ffffff", rrect(.64, .75, .18, .04, .3), 2),
                R("chrome", rrect(0, .70, .46, .04, .3), 2), R("trim", rrect(0, .20, 1.5, .13, .4))])),
 # 2004 Mercedes-Benz E 500 Estate (S211): four separate oval lamps, upright chrome grille with
 # horizontal blades, long arched roof, tall wedge lamps beside a big tailgate, chrome waist trim.
 "Kronstadt Viscount":   ("mercedes_e500_s211", "wagon", 4.85, 1.82, 1.49, 2.854, 0.86, 0.67, dict(rho=.66, ws=.335, rf=.465, rr=.93, bw=.985, rear_end=.69, rear_curve=.08, ws_curve=.34, roof_drop=.035, tumble=.26, side_glass_end=.80,
        nose_top=.55, hood_f=.60, hood_u=.05, cowl=.65, belt_r=.67, deck=.67, tail_top=.67, nose_round=.11, tail_round=.09, nose_pinch=.07, tail_pinch=.05, wheel="spoke5", tire_w=.27,
        extras=["roof_rails", ("grille_bars", 4, .50, .76, .22), ("exhaust", 2, .32, .07)],
        decals=[F("chrome", ellipse(.47, .63, .25, .24, 16, 14), 1), F("headlight", ellipse(.47, .63, .21, .20, 16, 14), 2), F("lit:ffffff", ellipse(.47, .63, .13, .12, 12), 3),
                F("chrome", ellipse(.77, .66, .34, .31, 18, 14), 1), F("headlight", ellipse(.77, .66, .30, .27, 18, 14), 2), F("lit:ffffff", ellipse(.75, .66, .17, .16, 12), 3), F("lit:e0861c", ellipse(.885, .70, .05, .12, 10), 3),
                F("chrome", [(-.24, .46), (.24, .46), (.29, .80), (-.29, .80)], 1), F("grille", [(-.20, .49), (.20, .49), (.25, .77), (-.25, .77)], 2),
                F("grille", rrect(0, .22, .80, .15, .5), 2), F("grille", rrect(.72, .23, .24, .12, .5), 2), F("trim", rrect(0, .09, 1.4, .07, .4)),
                P("chrome", .30, .68, (.155, .170), (.155, .170)),
                P("taillight", .950, 1.0, (.27, .42), (.27, .42)),
                R("taillight", [(.62, .54), (.96, .50), (.96, .94), (.86, .94)], 1), R("lit:ff4040", rrect(.84, .62, .20, .04, .3), 2), R("lit:ffffff", rrect(.86, .72, .13, .07, .3), 2),
                R("chrome", rrect(0, .68, .70, .045, .3), 2), R("trim", rrect(0, .20, 1.5, .13, .4))])),
 # 1996 Mercedes-Benz SL 500 (R129): long flat wedge, square-cornered rectangular lamps with amber
 # indicators, wide low chrome-framed grille, slatted vents behind the front wheels, ribbed wide tail lamps.
 "Kronstadt Regent":     ("mercedes_sl500_r129", "roadster", 4.50, 1.81, 1.30, 2.515, 0.88, 0.66, dict(rho=.72, nose_round=.08, tail_round=.07, nose_top=.52, nose_pinch=.06, hood_f=.60, hood_u=.05, cowl=.68, belt_r=.69,
        deck=.72, tail_top=.68, tail_pinch=.05, ws=.40, bw=.76, cockpit=(.49, .70), drive="L", flare=.015, waist=.008, wheel="spoke5", tire_w=.27, extras=[("grille_bars", 3, .52, .72, .34), ("exhaust", 1, .30, .07, .034)],
        decals=[F("chrome", rrect(.70, .62, .50, .30, .15), 1), F("headlight", rrect(.66, .62, .38, .25, .15), 2), F("lit:ffffff", rrect(.58, .62, .16, .17, .3), 3), F("lit:e0861c", rrect(.90, .62, .09, .25, .15), 2),
                F("chrome", rrect(0, .62, .78, .30, .12), 1), F("grille", rrect(0, .62, .71, .24, .12), 2), F("chrome", ellipse(0, .62, .17, .24, 16), 3), F("grille", ellipse(0, .62, .12, .17, 16), 4), F("chrome", rrect(0, .64, .02, .15, .1), 5),
                F("grille", rrect(0, .23, .90, .14, .3), 2), F("headlight", rrect(.72, .23, .24, .11, .3), 3), F("trim", rrect(0, .09, 1.5, .06, .3)),
                P("trim", .318, .350, (.30, .33), (.30, .33)), P("trim", .318, .350, (.36, .39), (.36, .39)), P("trim", .318, .350, (.42, .45), (.42, .45)),
                R("taillight", rrect(.68, .68, .56, .26, .15), 1), R("lit:e0861c", rrect(.80, .755, .30, .07, .2), 2), R("lit:ffffff", rrect(.52, .755, .20, .07, .2), 2),
                R("trim", rrect(.68, .705, .56, .018, .1), 3), R("trim", rrect(.68, .64, .56, .018, .1), 3), R("trim", rrect(0, .24, 1.3, .12, .3))])),
 "Strandberg Predator":  ("volvo_850r", "wagon", 4.71, 1.76, 1.43, 2.66, 0.92, 0.64, dict(wheel="spoke5", grille="wide")),
 # 2002 Nissan Maxima SE: rounded front-drive saloon with a long bow of a roof, big swept one-piece lamps and tall corner
 # tail lamps. Own face: a wide low slot with plain level bars; no badge.
 "Zenith Stingray":      ("nissan_maxima_2002", "sedan", 4.87, 1.785, 1.435, 2.75, 0.96, 0.67, dict(rho=.72, tumble=.30, ws=.335, rf=.475, rr=.695, bw=.885, ws_curve=.42, rear_curve=.22, roof_drop=.05, roof_crown=.025, side_glass_end=.48, nose_top=.52, hood_f=.575, hood_u=.055, hood_ridge=.02, cowl=.65, belt_r=.685,
        deck=.725, tail_top=.69, nose_round=.13, tail_round=.10, nose_pinch=.10, tail_pinch=.07, flare=.016, frame_tag="trim", chin="paint", dark_rocker=True, wheel="spoke7", tire_w=.26, extras=[("grille_bars", 2, .56, .70, .28), ("exhaust", 2, .32, .07)],
        decals=[F("trim", [(.42, .56), (.92, .60), (.97, .84), (.76, .82), (.48, .72)], 1), F("headlight", [(.45, .585), (.89, .62), (.94, .81), (.77, .79), (.50, .70)], 2), F("lit:ffffff", ellipse(.60, .665, .12, .10, 14), 3), F("lit:ffffff", ellipse(.77, .705, .14, .13, 14), 3), F("lit:e0861c", rrect(.90, .72, .045, .10, .4), 3),
                F("chrome", rrect(0, .63, .66, .18, .4), 1), F("grille", rrect(0, .63, .61, .14, .4), 2), F("grille", rrect(0, .25, 1.05, .16, .4), 2), F("lit:fff2c8", ellipse(.74, .25, .15, .11, 14), 2),
                P("taillight", .945, 1.0, (.30, .44), (.30, .44)),
                R("taillight", [(.62, .54), (.96, .52), (.96, .90), (.78, .88), (.66, .74)], 1), R("lit:ffffff", ellipse(.74, .64, .11, .10, 12), 2), R("lit:e0861c", ellipse(.86, .78, .12, .11, 12), 2), R("trim", rrect(0, .21, 1.4, .10, .3), 1)])),
 "Kronstadt Atrocity":   ("mercedes_ml55", "suv", 4.64, 1.84, 1.78, 2.82, 0.93, 0.72, dict(wheel="spoke5", tire_w=.28, rho=.22, crown=.004, roof_crown=.004, rr=.94, bw=.98, rear_end=.90, rear_curve=0.0, tumble=.10,
        roof_drop=.008, ws=.34, rf=.45, side_glass_end=.82, nose_top=.55, hood_f=.60, hood_u=.035, nose_pinch=.035, tail_pinch=.02, nose_round=.05, tail_round=.03, ws_curve=.05, sill=.25, glass_top=.87,
        extras=["roof_rails", ("grille_bars", 3, .58, .78, .40), ("exhaust", 2, .30, .06)],
        decals=[F("chrome", rrect(.68, .69, .40, .24, .06), 1), F("headlight", rrect(.68, .69, .36, .20, .05), 2),
                F("chrome", rrect(0, .68, .44, .30, .08), 1), F("grille", rrect(0, .68, .38, .24, .06), 2),
                F("grille", rrect(0, .32, .60, .16, .1), 2), F("grille", rrect(.68, .32, .26, .14, .1), 2),
                F("headlight", rrect(.70, .17, .14, .07, .1), 3), F("trim", rrect(0, .14, 1.6, .14, .05)),
                P("taillight", .955, 1.0, (.30, .70), (.30, .70)), R("taillight", rrect(.85, .62, .18, .46, .05)),
                R("chrome", rrect(0, .58, .40, .07, .05), 1), R("trim", rrect(0, .12, 1.7, .16, .05))])),
 "Schroder Prince":      ("vw_passat_w8", "sedan", 4.70, 1.74, 1.46, 2.70, 0.92, 0.64, dict(rho=.9, ws=.34, rf=.45, rr=.60, bw=.86, roof_drop=.08, ws_curve=.55, rear_curve=.5, deck=.67, tail_top=.62, wheel="spoke5",
        extras=[("grille_bars", 3, .46, .78, .34, "chrome")],
        decals=[F("headlight", rrect(.74, .67, .36, .26, .6), 2), F("grille", rrect(0, .62, .42, .30, .4)), F("trim", rrect(0, .22, 1.1, .12, .5)),
                P("taillight", .96, 1.0, (.24, .48), (.24, .50)), R("taillight", rrect(.74, .67, .38, .26, .4)),
                R("headlight", ellipse(.66, .67, .08, .14, 10), 2), R("headlight", ellipse(.82, .67, .08, .14, 10), 2)])),
 "Zenith Horizon":       ("nissan_350z", "coupe", 4.31, 1.82, 1.32, 2.65, 0.85, 0.66, dict(ws=.36, rf=.52, rr=.60, bw=.87, rear_curve=.55, rho=.9, roof_drop=.07, wheel="spoke7", flare=.035, flare_r=2.0, tail_top=.62,
        decals=[P("headlight", .0, .13, (.30, .56), (.46, .56), .7), F("grille", rrect(0, .34, .80, .36, .6)),
                P("taillight", .955, 1.0, (.24, .74), (.30, .72)), R("taillight", rrect(.86, .70, .10, .40, .5))])),
 # 2006 Porsche Cayenne S: broad, low-nosed performance SUV in an urban body; rounded wings above the bonnet, fast
 # screen, roof falling into a sloped tailgate. Own face: three plain dark intakes and simple lamps, no crest.
 "Schroder Habanero":    ("porsche_cayenne_s", "suv", 4.786, 1.928, 1.70, 2.855, 0.93, 0.77, dict(rho=.85, tumble=.30, ws=.325, rf=.465, rr=.845, bw=.955, rear_end=.775, rear_curve=.10, ws_curve=.45, roof_drop=.03, side_glass_end=.60, bpillar=.535,
        pillars=[(.715, .012, "trim")], sill=.17, nose_bot=.14, tail_bot=.20, nose_top=.52, hood_f=.585, hood_u=.09, cowl=.65, belt_r=.685, deck=.67, tail_top=.64, nose_round=.17, tail_round=.13, nose_pinch=.13, tail_pinch=.08, flare=.035, flare_f=1.0, flare_r=1.2,
        fender=.035, frame_tag="trim", chin="paint", rear_chin="paint", dark_rocker=True, wheel="y5", tire_w=.31, plate_y=.34, extras=[("exhaust", 2, .36, .075, .03)],
        decals=[F("trim", [(.46, .66), (.60, .60), (.90, .62), (.96, .74), (.90, .90), (.62, .86), (.48, .76)], 1), F("headlight", [(.49, .665), (.61, .62), (.885, .64), (.935, .74), (.885, .875), (.63, .84), (.51, .75)], 2),
                F("lit:f4f8ff", ellipse(.66, .73, .17, .16, 16), 3), F("lit:ffffff", ellipse(.82, .755, .12, .13, 14), 3), F("lit:e0861c", rrect(.70, .50, .34, .05, .4), 2),
                F("grille", rrect(0, .33, .72, .25, .3), 1), F("grille", rrect(.68, .33, .44, .23, .3), 1), F("trim", rrect(.68, .33, .44, .03, .3), 2), F("trim", rrect(0, .33, .72, .03, .3), 2), F("trim", rrect(0, .10, 1.7, .08, .3), 1),
                P("taillight", .95, 1.0, (.36, .50), (.36, .52)),
                R("taillight", [(.58, .70), (.95, .66), (.95, .92), (.64, .90)], 1), R("lit:ff5a4a", ellipse(.83, .80, .15, .14, 14), 2), R("lit:ffffff", rrect(.68, .78, .09, .10, .4), 2),
                R("trim", rrect(0, .15, 1.6, .20, .3), 1)])),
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
 # 1997 Audi A8 4.2 quattro (D2): long clean slab sides, tall six-window arched cabin, wide flat lamps with
 # amber ends, broad low grille with chrome bars, full-width bumper strips, wide block tail lamps.
 "Schroder Chancellor":  ("audi_a8_d2", "lux", 5.034, 1.88, 1.44, 2.882, 0.97, 0.67, dict(rho=.50, tumble=.27, ws=.335, rf=.465, rr=.72, bw=.875, ws_curve=.28, rear_curve=.22, roof_drop=.035, side_glass_end=.30, bpillar=.545,
        pillars=[(.728, .013, "trim")], nose_top=.55, hood_f=.58, hood_u=.04, cowl=.64, belt_r=.67, deck=.70, tail_top=.66, nose_round=.09, tail_round=.07, nose_pinch=.05, tail_pinch=.04,
        frame_tag="chrome", belt_strip="chrome", glass_top=.90, chin="paint", wheel="spoke7", tire_w=.27, flare=.010, extras=[("exhaust", 2, .30, .065)],
        decals=[F("chrome", [(.36, .56), (.95, .57), (.94, .76), (.36, .78)], 1), F("headlight", [(.385, .58), (.92, .59), (.915, .74), (.385, .76)], 2),
                F("lit:ffffff", rrect(.51, .67, .19, .12, .3), 3), F("lit:ffffff", rrect(.72, .665, .17, .12, .3), 3), F("lit:e0861c", rrect(.875, .665, .075, .14, .2), 3),
                F("chrome", [(-.31, .54), (.31, .54), (.34, .79), (-.34, .79)], 1), F("grille", [(-.285, .565), (.285, .565), (.312, .765), (-.312, .765)], 2),
                F("chrome", rrect(0, .615, .57, .018, .3), 3), F("chrome", rrect(0, .665, .59, .018, .3), 3), F("chrome", rrect(0, .715, .60, .018, .3), 3),
                F("chrome", rrect(0, .42, 1.84, .030, .3), 1), F("grille", rrect(0, .23, .86, .14, .3), 2), F("headlight", rrect(.68, .23, .26, .10, .3), 2),
                P("chrome", .31, .69, (.155, .172), (.155, .172)), P("taillight", .966, 1.0, (.29, .42), (.29, .42)),
                R("taillight", rrect(.67, .72, .58, .22, .12), 1), R("lit:e0861c", rrect(.80, .775, .28, .07, .2), 2), R("lit:ffffff", rrect(.52, .70, .18, .08, .2), 2),
                R("chrome", rrect(0, .81, .70, .03, .3), 2), R("chrome", rrect(0, .46, 1.84, .030, .3), 1), R("trim", rrect(0, .20, 1.5, .13, .3), 1)])),
 # 2004 Volvo S80 2.5T (first shape): rounded shoulders running nose to tail, bowed roof, slanted one-piece lamps and stepped
 # corner tail lamps that wrap over the wings. Own face: shallow plain level-bar grille; no slash, no badge.
 "Strandberg Admiral":   ("volvo_s80_t6", "sedan", 4.822, 1.832, 1.434, 2.79, 0.95, 0.66, dict(rho=.80, tumble=.36, ws=.335, rf=.47, rr=.715, bw=.90, ws_curve=.46, rear_curve=.10, roof_drop=.06, roof_crown=.03, side_glass_end=.45, nose_top=.54, hood_f=.585, hood_u=.06, hood_ridge=.03, cowl=.655, belt_r=.69,
        deck=.735, tail_top=.69, nose_round=.13, tail_round=.12, nose_pinch=.12, tail_pinch=.08, flare=.016, waist=.014, frame_tag="trim", chin="paint", wheel="spoke5", tire_w=.26, extras=[("grille_bars", 2, .57, .72, .20, "chrome"), ("exhaust", 1, .34, .07, .03)],
        decals=[F("trim", [(.38, .56), (.86, .60), (.96, .76), (.44, .76)], 1), F("headlight", [(.41, .58), (.79, .61), (.86, .74), (.46, .74)], 2), F("lit:ffffff", ellipse(.56, .665, .15, .12, 14), 3), F("lit:ffffff", ellipse(.72, .675, .12, .10, 14), 3), F("lit:e0861c", [(.81, .615), (.85, .62), (.93, .74), (.88, .74)], 3),
                F("chrome", rrect(0, .645, .50, .20, .3), 1), F("grille", rrect(0, .645, .45, .155, .3), 2), F("grille", rrect(0, .23, 1.0, .14, .4), 2), F("lit:ffffff", ellipse(.72, .23, .14, .09, 12), 3), F("trim", rrect(0, .40, 1.7, .035, .3), 1),
                P("trim", .30, .69, (.18, .21), (.18, .21)), P("taillight", .945, 1.0, (.30, .44), (.30, .44)),
                R("taillight", [(.66, .56), (.96, .54), (.96, .90), (.84, .90), (.80, .72), (.66, .70)], 1), R("lit:e0861c", rrect(.89, .82, .09, .09, .3), 2), R("lit:ffffff", rrect(.75, .63, .14, .06, .3), 2), R("trim", rrect(0, .30, 1.7, .05, .3), 1)])),
 # 1997 Mercedes C 230 Kompressor (W202): upright compact saloon, one-piece rectangular lamps with amber corners,
 # ribbed three-corner tail lamps, body-coloured rubbing strip. Own face: plain wide level bars, no upright shell, no star.
 "Kronstadt Kompressor": ("mercedes_c230_w202", "box_sedan", 4.487, 1.72, 1.42, 2.69, 0.79, 0.63, dict(rho=.48, nose_top=.52, hood_f=.58, hood_u=.045, cowl=.64, belt_r=.67, deck=.69, tail_top=.655, ws=.345, rf=.475, rr=.715, bw=.86, ws_curve=.28, rear_curve=.18, roof_drop=.035, tumble=.28,
        nose_round=.08, tail_round=.08, nose_pinch=.05, tail_pinch=.05, side_glass_end=.40, frame_tag="trim", chin="paint", wheel="multi", tire_w=.25, extras=[("grille_bars", 3, .56, .76, .30), ("exhaust", 1, .34, .07, .03)],
        decals=[F("trim", rrect(.67, .67, .56, .27, .2), 1), F("headlight", rrect(.62, .67, .42, .22, .2), 2), F("lit:ffffff", rrect(.55, .67, .18, .16, .3), 3), F("lit:e0861c", rrect(.895, .67, .10, .22, .2), 2),
                F("chrome", rrect(0, .66, .68, .26, .15), 1), F("grille", rrect(0, .66, .63, .21, .15), 2), F("grille", rrect(0, .24, .90, .13, .3), 2), F("lit:ffffff", rrect(.68, .24, .20, .10, .3), 2),
                P("trim", .30, .69, (.20, .24), (.20, .24)), P("taillight", .965, 1.0, (.30, .42), (.30, .42)),
                R("taillight", [(.50, .56), (.96, .56), (.96, .88), (.78, .88)], 1), R("lit:e0861c", [(.80, .78), (.95, .78), (.95, .85), (.80, .85)], 2), R("lit:ffffff", rrect(.68, .61, .24, .06, .2), 2), R("trim", rrect(0, .26, 1.7, .05, .2), 1)])),
 # 2004 Lincoln Aviator: square-shouldered body-colour SUV with an upright nose, big glasshouse, bright roof rails and
 # wide low tail lamps. Own face: one wide level-bar grille; no split "waterfall" grille, no star.
 "Brutus Captain":       ("lincoln_aviator", "suv", 4.91, 1.90, 1.81, 2.888, 0.87, 0.77, dict(rho=.34, tumble=.18, ws=.305, rf=.42, rr=.935, bw=.985, rear_end=.80, rear_curve=.04, ws_curve=.18, roof_drop=.015, side_glass_end=.70, bpillar=.53,
        pillars=[(.71, .014, "trim"), (.86, .016, "paint")], sill=.18, nose_top=.585, hood_f=.605, hood_u=.045, cowl=.645, belt_r=.655, deck=.65, tail_top=.645, nose_round=.08, tail_round=.06, nose_pinch=.06, tail_pinch=.03, flare=.022,
        frame_tag="chrome", chin="paint", rear_chin="paint", dark_rocker=True, wheel="spoke7", tire_w=.29, extras=["roof_rails", ("grille_bars", 4, .56, .80, .36, "chrome"), ("exhaust", 1, .34, .07, .035)],
        decals=[F("chrome", rrect(.70, .69, .46, .30, .2), 1), F("headlight", rrect(.70, .69, .41, .25, .2), 2), F("lit:ffffff", rrect(.61, .69, .17, .18, .35), 3), F("lit:ffffff", rrect(.79, .69, .14, .18, .35), 3), F("lit:e0861c", rrect(.93, .69, .06, .25, .2), 2),
                F("chrome", rrect(0, .68, .82, .30, .12), 1), F("grille", rrect(0, .68, .76, .24, .12), 2), F("grille", rrect(0, .30, .86, .13, .25), 2), F("lit:fff2c8", ellipse(.70, .30, .17, .12, 14), 2), F("trim", rrect(0, .10, 1.8, .10, .3), 1),
                P("chrome", .33, .67, (.17, .19), (.17, .19)), P("taillight", .965, 1.0, (.30, .40), (.30, .40)),
                R("taillight", rrect(.76, .60, .42, .20, .15), 1), R("lit:ffffff", rrect(.66, .60, .10, .13, .2), 2), R("lit:e0861c", rrect(.88, .60, .12, .13, .2), 2), R("chrome", rrect(0, .60, .94, .035, .3), 1), R("trim", rrect(0, .20, 1.8, .14, .2), 1)])),
 # 2006 BMW M5 (E60): long wheelbase sports saloon, flared arches, deep three-part lower intake, gill in the front wing, four pipes.
 # Own face: slim swept lamps over a single thin full-width slot; no kidneys, no badge.
 "Eisenach Formula":     ("bmw_m5_e60", "sedan", 4.855, 1.86, 1.455, 2.889, 0.84, 0.71, dict(rho=.66, ws=.345, rf=.485, rr=.725, bw=.875, ws_curve=.36, rear_curve=.26, roof_drop=.04, tumble=.30, side_glass_end=.48, nose_top=.53, hood_f=.60, hood_u=.05, hood_ridge=.022, cowl=.655, belt_r=.68,
        deck=.725, tail_top=.695, nose_round=.10, tail_round=.09, nose_pinch=.07, tail_pinch=.05, flare=.034, flare_f=1.2, flare_r=1.3, waist=.012, sill=.12, frame_tag="trim", chin="paint", dark_rocker=True, wheel="spoke10", tire_w=.32,
        extras=[("exhaust", 2, .36, .09)],
        decals=[F("trim", [(.40, .66), (.90, .60), (.97, .80), (.80, .80), (.44, .76)], 1), F("headlight", [(.43, .675), (.87, .62), (.93, .78), (.79, .775), (.46, .74)], 2), F("lit:ffffff", ellipse(.58, .705, .10, .075, 12), 3), F("lit:ffffff", ellipse(.77, .70, .12, .10, 12), 3), F("lit:e0861c", rrect(.895, .74, .035, .07, .4), 3),
                F("grille", rrect(0, .66, .70, .07, .4), 1), F("chrome", rrect(0, .615, .70, .016, .3), 2),
                F("grille", rrect(0, .28, .92, .27, .25), 1), F("grille", [(.56, .16), (.94, .20), (.90, .42), (.56, .38)], 1), F("trim", rrect(0, .28, .92, .02, .3), 2), F("trim", rrect(0, .08, 1.5, .05, .4), 1),
                P("trim", .284, .312, (.27, .36), (.27, .36)), P("chrome", .286, .310, (.31, .325), (.31, .325)), P("taillight", .955, 1.0, (.30, .42), (.30, .42)),
                R("taillight", [(.46, .64), (.96, .58), (.95, .82), (.78, .82), (.48, .74)], 1), R("lit:ff4040", rrect(.72, .70, .40, .035, .3), 2), R("lit:ffffff", rrect(.60, .67, .16, .04, .3), 2), R("trim", rrect(0, .20, 1.4, .24, .3), 1)])),
 # 2007 Volvo XC90 V8: tall soft-shouldered SUV in an urban body; short sloping nose, tall narrow lamps climbing
 # the rear pillars, dark lower cladding. Own face: a plain dark grille with thin level bars, no badge or slash.
 "Strandberg Persian":   ("volvo_xc90", "suv", 4.807, 1.898, 1.74, 2.857, 0.92, 0.76, dict(rho=.62, tumble=.24, ws=.315, rf=.45, rr=.905, bw=.975, rear_end=.80, rear_curve=.02, ws_curve=.35, roof_drop=.03, side_glass_end=.55, bpillar=.525,
        pillars=[(.70, .012, "trim"), (.86, .012, "paint")], sill=.19, nose_bot=.17, tail_bot=.21, nose_top=.565, hood_f=.605, hood_u=.07, cowl=.655, belt_r=.675, deck=.67, tail_top=.655, nose_round=.14, tail_round=.09, nose_pinch=.12, tail_pinch=.05, flare=.018,
        frame_tag="trim", chin="paint", rear_chin="paint", dark_rocker=True, lower_tag="trim", wheel="spoke5", tire_w=.28, extras=["roof_rails", ("grille_bars", 3, .60, .80, .27, "chrome"), ("exhaust", 1, .34, .07, .03)],
        decals=[F("trim", [(.42, .58), (.90, .60), (.95, .72), (.91, .86), (.48, .82)], 1), F("headlight", [(.45, .60), (.885, .62), (.93, .72), (.895, .84), (.50, .80)], 2), F("lit:ffffff", ellipse(.60, .71, .18, .13, 14), 3), F("lit:ffffff", ellipse(.77, .73, .15, .13, 14), 3), F("lit:e0861c", rrect(.895, .74, .04, .11, .3), 3),
                F("chrome", rrect(0, .70, .64, .27, .3), 1), F("grille", rrect(0, .70, .58, .22, .28), 2), F("grille", rrect(0, .30, .90, .15, .3), 2), F("trim", rrect(0, .09, 1.9, .16, .3), 1), F("chrome", ellipse(.70, .31, .19, .14, 14), 2), F("lit:f2f5fa", ellipse(.70, .31, .13, .10, 14), 3),
                P("chrome", .33, .67, (.125, .145), (.125, .145)),
                R("taillight", [(.74, .50), (.95, .50), (.95, .97), (.80, .97)], 1), R("lit:ff5a4a", rrect(.875, .84, .10, .18, .3), 2), R("lit:ffffff", rrect(.86, .59, .12, .08, .3), 2), R("trim", rrect(0, .14, 1.9, .24, .2), 1), R("chrome", rrect(0, .72, .80, .03, .3), 1)])),
 # 1995 Chevrolet Impala SS: long, low, soft-edged full-size saloon in one colour; slim wide lamps either side of
 # a thin dark grille, kinked rear quarter glass, tail lamps wrapped round the corners, 17-inch five-spokes.
 "Brutus Kudu":          ("chevrolet_impala_ss", "lux", 5.44, 1.97, 1.41, 2.944, 1.07, 0.69, dict(rho=.85, tumble=.34, ws=.325, rf=.46, rr=.675, bw=.815, ws_curve=.40, rear_curve=.18, roof_drop=.045, side_glass_end=.42, bpillar=.545,
        pillars=[(.682, .012, "trim")], nose_top=.54, hood_f=.60, hood_u=.06, cowl=.66, belt_r=.68, deck=.70, tail_top=.64, nose_round=.15, tail_round=.13, nose_pinch=.10, tail_pinch=.09, sill=.13,
        frame_tag="trim", belt_strip="trim", chin="paint", wheel="spoke5", tire_w=.29, flare=.012, extras=[("exhaust", 1, .34, .07)],
        decals=[F("trim", rrect(.69, .69, .50, .19, .3), 1), F("headlight", rrect(.69, .69, .46, .15, .3), 2), F("lit:ffffff", rrect(.60, .69, .20, .10, .4), 3), F("lit:e0861c", rrect(.885, .69, .06, .13, .3), 3),
                F("trim", rrect(0, .69, .80, .19, .25), 1), F("grille", rrect(0, .69, .74, .14, .25), 2), F("chrome", ellipse(0, .69, .10, .07, 12), 3),
                F("trim", rrect(0, .44, 1.86, .025, .3), 1), F("grille", rrect(0, .24, 1.0, .12, .4), 2),
                P("trim", .31, .64, (.20, .225), (.20, .225)), P("taillight", .945, 1.0, (.30, .44), (.30, .44)),
                R("taillight", rrect(.72, .68, .46, .20, .25), 1), R("lit:ff5a4a", rrect(.80, .68, .24, .07, .3), 2), R("lit:ffffff", rrect(.55, .68, .10, .12, .3), 2),
                R("trim", rrect(0, .44, 1.86, .025, .3), 1), R("trim", rrect(0, .17, 1.4, .10, .4), 1)])),
 # 2003 Mercury Marauder: square-shouldered blacked-out saloon with a formal upright cabin; dark barred grille,
 # smoked lamps, big round fogs, full-width smoked tail lamps and fat twin pipes.
 "Mir Cars Pillager":    ("mercury_marauder", "box_sedan", 5.385, 1.99, 1.44, 2.913, 1.06, 0.71, dict(rho=.42, tumble=.24, ws=.335, rf=.445, rr=.70, bw=.795, ws_curve=.18, rear_curve=.02, roof_drop=.02, side_glass_end=.10, bpillar=.545,
        pillars=[(.672, .011, "trim")], nose_top=.58, hood_f=.63, hood_u=.05, cowl=.67, belt_r=.69, deck=.73, tail_top=.70, nose_round=.09, tail_round=.06, nose_pinch=.07, tail_pinch=.04, sill=.13,
        frame_tag="trim", belt_strip="trim", chin="paint", dark_rocker=True, wheel="multi", tire_w=.30, extras=[("grille_bars", -7, .52, .83, .27, "chrome"), ("exhaust", 2, .34, .085, .034)],
        decals=[F("trim", [(.36, .56), (.93, .58), (.97, .70), (.93, .84), (.38, .85)], 1), F("col:3a3f45", [(.385, .58), (.92, .60), (.95, .70), (.915, .82), (.40, .825)], 2),
                F("lit:ffffff", ellipse(.52, .705, .19, .16, 14), 3), F("lit:ffffff", ellipse(.73, .71, .17, .14, 14), 3), F("lit:e0861c", rrect(.895, .71, .055, .14, .3), 3),
                F("chrome", [(-.30, .48), (.30, .48), (.33, .86), (-.33, .86)], 1), F("grille", [(-.27, .51), (.27, .51), (.30, .83), (-.30, .83)], 2),
                F("trim", rrect(0, .40, 1.86, .035, .3), 1), F("grille", rrect(0, .22, .74, .13, .3), 2), F("trim", ellipse(.62, .23, .24, .20, 14), 2), F("lit:f2f5fa", ellipse(.62, .23, .18, .15, 14), 3),
                P("trim", .31, .64, (.19, .22), (.19, .22)), P("col:5a0d14", .955, 1.0, (.30, .44), (.30, .44)),
                R("trim", rrect(0, .70, 1.88, .27, .15), 1), R("col:5a0d14", rrect(0, .70, 1.82, .21, .15), 2), R("taillight", rrect(.72, .70, .34, .13, .2), 3), R("lit:ffffff", rrect(.44, .70, .12, .10, .2), 3),
                R("trim", rrect(0, .40, 1.86, .035, .3), 1), R("trim", rrect(0, .15, 1.4, .10, .3), 1)])),
 # 2003 Dodge Ram SRT-10 Quad Cab: lowered street pickup; high bonnet between lower wings, bonnet scoop, 22" wheels,
 # spoiler on the bed. Own face, not the maker's: tall dark grille with three thin level bars, wide wedge lamps.
 "Brutus Haymaker":      ("dodge_ram_srt10", "pickup", 5.79, 2.03, 1.87, 3.57, 0.97, 0.82, dict(rho=.55, tumble=.19, sill=.155, nose_bot=.14, tail_bot=.20, ws=.275, rf=.365, rr=.60, bw=.635, rear_end=.93, roof_drop=.02, ws_curve=.30, side_glass_end=0.0, bpillar=.485,
        pillars=[(.605, .012, "paint")], nose_top=.58, hood_f=.63, hood_u=.05, hood_ridge=.05, cowl=.655, belt_r=.65, deck=.65, tail_top=.65, nose_round=.11, tail_round=.03, nose_pinch=.09, tail_pinch=.015,
        bed=(.655, .965), bed_depth=.17, lift=False, flare=.04, flare_f=1.1, flare_r=1.1, chin="paint", rear_chin="paint", dark_rocker=True, frame_tag="trim", wheel="y5", tire_w=.34, plate_y=.22,
        wing=(.955, .05, .06, .86), extras=[("scoop", True), ("exhaust", 2, .30, .08, .03)],
        decals=[F("trim", rrect(0, .67, .96, .37, .2), 1), F("grille", rrect(0, .67, .90, .32, .18), 2), F("chrome", rrect(0, .75, .88, .022, .3), 3), F("chrome", rrect(0, .67, .88, .022, .3), 3), F("chrome", rrect(0, .59, .88, .022, .3), 3),
                F("trim", [(.53, .55), (.95, .61), (.96, .84), (.53, .78)], 1), F("headlight", [(.555, .575), (.93, .63), (.94, .815), (.555, .755)], 2), F("lit:ffffff", ellipse(.66, .675, .15, .12, 14), 3), F("lit:ffffff", ellipse(.82, .71, .13, .11, 14), 3), F("lit:e0861c", [(.89, .645), (.925, .65), (.935, .80), (.89, .79)], 3),
                F("grille", rrect(0, .24, 1.10, .22, .25), 2), F("trim", rrect(.76, .26, .26, .17, .4), 1), F("lit:f2f5fa", ellipse(.76, .26, .15, .11, 14), 2),
                P("taillight", .978, 1.0, (.32, .60), (.32, .60)),
                R("taillight", rrect(.88, .69, .19, .40, .4), 1), R("lit:ffffff", rrect(.88, .69, .13, .07, .3), 2), R("lit:ff5a4a", rrect(.88, .80, .13, .09, .3), 2),
                R("trim", rrect(0, .82, .28, .06, .4), 1), R("trim", rrect(0, .18, 1.6, .13, .3), 1)])),
 # 1993 Porsche 928 GTS: smooth egg-shaped fastback with a big glass hatch, thick painted door pillars, round lamps
 # lying flat on the wings, no grille, wide rear arches and a red band between the tail lamps.
 "Schroder Touring":     ("porsche_928_gts", "gt", 4.52, 1.89, 1.28, 2.50, 0.95, 0.66, dict(rho=1.0, tumble=.38, ws=.365, rf=.52, rr=.62, bw=.925, ws_curve=.42, rear_curve=.10, roof_drop=.03, side_glass_end=.24, bpillar=.60, bpillar_paint=True,
        nose_top=.46, hood_f=.55, hood_u=.10, cowl=.64, belt_r=.67, deck=.66, tail_top=.62, nose_round=.20, tail_round=.17, nose_pinch=.16, tail_pinch=.14, sill=.12, flare=.035, flare_f=.6, flare_r=1.6, waist=.015,
        frame_tag="trim", chin="paint", dark_rocker=True, wheel="y5", tire_w=.30, wing=(.945, .035, .05, .78), extras=[("exhaust", 2, .30, .07)],
        decals=[P("trim", .050, .112, (.50, .73), (.50, .73)), P("lit:f2f5fa", .058, .104, (.53, .70), (.53, .70)),
                F("grille", rrect(0, .24, .92, .15, .5), 2), F("trim", rrect(.68, .50, .42, .17, .4), 1), F("lit:ffffff", rrect(.60, .50, .20, .12, .4), 2), F("lit:e0861c", rrect(.79, .50, .14, .12, .4), 2),
                P("trim", .31, .64, (.18, .21), (.18, .21)), P("taillight", .955, 1.0, (.28, .42), (.28, .42)),
                R("col:7a1018", rrect(0, .66, 1.0, .15, .2), 1), R("taillight", rrect(.68, .66, .44, .22, .5), 2), R("lit:e0861c", rrect(.80, .66, .14, .13, .5), 3), R("lit:ffffff", rrect(.54, .66, .11, .13, .5), 3),
                R("trim", rrect(0, .17, 1.3, .12, .4), 1)])),
 # 2001 Mercedes-Benz CLK55 AMG: compact arched coupe without door pillars; paired oval lamps, chrome-framed
 # barred grille set into the bonnet, deep bumper with big intakes, wide wedge tail lamps.
 "Kronstadt Bogeyman":   ("mercedes_clk55", "coupe", 4.57, 1.73, 1.36, 2.69, 0.83, 0.65, dict(rho=.78, tumble=.32, ws=.345, rf=.485, rr=.665, bw=.835, ws_curve=.38, rear_curve=.20, roof_drop=.045, side_glass_end=.42,
        nose_top=.54, hood_f=.60, hood_u=.05, hood_ridge=.02, cowl=.66, belt_r=.69, deck=.72, tail_top=.66, nose_round=.13, tail_round=.10, nose_pinch=.11, tail_pinch=.07, sill=.11, flare=.014,
        frame_tag="trim", belt_strip="chrome", chin="paint", dark_rocker=True, wheel="spoke5", tire_w=.28, extras=[("grille_bars", 4, .52, .80, .24), ("exhaust", 2, .32, .07)],
        decals=[F("chrome", ellipse(.52, .69, .27, .31, 18), 1), F("headlight", ellipse(.52, .69, .23, .26, 18), 2), F("lit:ffffff", ellipse(.52, .69, .13, .14, 14), 3),
                F("chrome", ellipse(.79, .67, .23, .26, 18), 1), F("headlight", ellipse(.79, .67, .19, .21, 18), 2), F("lit:ffffff", ellipse(.79, .67, .10, .11, 14), 3),
                F("chrome", [(-.25, .47), (.25, .47), (.31, .85), (-.31, .85)], 1), F("grille", [(-.22, .50), (.22, .50), (.275, .82), (-.275, .82)], 2),
                F("grille", rrect(0, .22, .84, .18, .3), 2), F("grille", rrect(.70, .22, .30, .16, .4), 2), F("lit:f2f5fa", ellipse(.70, .23, .14, .09, 12), 3),
                P("trim", .30, .645, (.18, .205), (.18, .205)), P("taillight", .955, 1.0, (.28, .44), (.28, .44)),
                R("taillight", [(.42, .60), (.95, .56), (.95, .82), (.52, .82)], 1), R("lit:e0861c", rrect(.77, .765, .30, .07, .2), 2), R("lit:ffffff", rrect(.62, .665, .16, .07, .2), 2),
                R("chrome", rrect(0, .80, .56, .03, .3), 2), R("trim", rrect(0, .17, 1.4, .13, .3), 1)])),
 # 2004 Cadillac XLR: creased wedge of a roadster; tall stacked lamps on the corners, big chrome shield grille,
 # high square tail with thin upright tail lamps.
 "Brutus Fighter":       ("cadillac_xlr", "roadster", 4.51, 1.84, 1.28, 2.685, 0.93, 0.69, dict(rho=.10, nose_round=.05, tail_round=.03, nose_top=.56, nose_pinch=.09, tail_pinch=.03, hood_f=.59, hood_u=.05, cowl=.69, belt_r=.72,
        deck=.78, tail_top=.76, ws=.405, bw=.77, cockpit=(.485, .69), drive="L", flare=.018, waist=.01, wheel="spoke7", tire_w=.29, sill=.12, dark_rocker=True, chin="paint", extras=[("exhaust", 2, .14, .07, .032)],
        decals=[F("trim", [(.68, .40), (.93, .42), (.95, .88), (.74, .86)], 1), F("headlight", [(.70, .43), (.91, .45), (.93, .85), (.755, .83)], 2), F("lit:ffffff", rrect(.82, .73, .11, .15, .4), 3), F("lit:ffffff", rrect(.81, .55, .11, .13, .4), 3),
                F("chrome", [(-.36, .44), (0, .36), (.36, .44), (.42, .80), (-.42, .80)], 1), F("grille", [(-.325, .465), (0, .39), (.325, .465), (.38, .77), (-.38, .77)], 2),
                F("chrome", rrect(0, .70, .72, .022, .2), 3), F("chrome", rrect(0, .62, .68, .022, .2), 3), F("chrome", rrect(0, .54, .62, .022, .2), 3), F("chrome", ellipse(0, .62, .16, .17, 6), 4),
                F("grille", rrect(0, .19, 1.0, .12, .2), 2), F("lit:f2f5fa", rrect(.76, .21, .16, .08, .3), 3),
                P("trim", .31, .325, (.24, .44), (.24, .44)), P("taillight", .985, 1.0, (.24, .46), (.24, .46)),
                R("taillight", [(.82, .42), (.96, .42), (.96, .93), (.88, .93)], 1), R("lit:ffffff", rrect(.90, .55, .07, .10, .2), 2), R("lit:ff3030", rrect(0, .92, .44, .03, .2), 2),
                R("chrome", rrect(0, .74, .46, .03, .3), 2), R("trim", rrect(0, .16, 1.4, .13, .2), 1)])),
 # 2010 Hyundai Genesis Coupe 3.8: long-nosed fastback; huge lamps swept back over the wings, slim grille above a wide
 # intake, rising body crease, side window that dips at the back, tall wrap-round tail lamps, twin pipes.
 "Haechi Exodus":        ("hyundai_genesis_coupe", "coupe", 4.63, 1.865, 1.385, 2.82, 0.86, 0.69, dict(rho=.62, tumble=.33, ws=.365, rf=.515, rr=.615, bw=.905, ws_curve=.40, rear_curve=.14, roof_drop=.045, side_glass_end=.32,
        nose_top=.55, hood_f=.60, hood_u=.06, hood_ridge=.02, cowl=.67, belt_r=.72, deck=.75, tail_top=.71, nose_round=.14, tail_round=.08, nose_pinch=.13, tail_pinch=.07, sill=.11, flare=.03, flare_f=.8, flare_r=1.5, waist=.022,
        frame_tag="trim", chin="paint", dark_rocker=True, wheel="y5", tire_w=.31, wing=(.945, .03, .05, .80), extras=[("exhaust", 2, .32, .08)],
        decals=[F("trim", [(.44, .56), (.93, .60), (.97, .88), (.80, .84)], 1), F("headlight", [(.48, .585), (.91, .625), (.94, .85), (.80, .81)], 2), F("lit:ffffff", ellipse(.70, .685, .13, .12, 14), 3), F("lit:ffffff", ellipse(.85, .73, .11, .11, 14), 3),
                P("trim", .030, .125, (.34, .47), (.44, .485), .8), P("lit:f2f5fa", .036, .108, (.36, .455), (.44, .475), .8),
                F("grille", [(-.34, .58), (.34, .58), (.27, .47), (-.27, .47)], 2),
                F("grille", [(-.52, .13), (.52, .13), (.40, .37), (-.40, .37)], 2), F("trim", [(.62, .14), (.90, .20), (.88, .40), (.70, .34)], 1), F("lit:f2f5fa", ellipse(.79, .27, .12, .10, 12), 2),
                P("trim", .33, .62, (.27, .285), (.36, .375)), P("taillight", .925, 1.0, (.33, .37), (.27, .42)),
                R("taillight", [(.46, .66), (.97, .52), (.97, .90), (.60, .86)], 1), R("lit:ff4a4a", [(.60, .72), (.90, .64), (.90, .69), (.62, .765)], 2), R("lit:ffffff", rrect(.74, .79, .20, .055, .3), 2),
                R("trim", rrect(0, .17, 1.4, .17, .3), 1)])),
 # 2007 Lexus IS 350: compact wedge of a saloon; low nose and high tail, swept lamps, rising sill
 # line, wide-set twin tips. Own face, not the maker's: slim letterbox grille with one bar, plain level tail lamps.
 "Kuro Zephyr":          ("lexus_is350", "sedan", 4.575, 1.80, 1.425, 2.73, 0.83, 0.65, dict(rho=.55, tumble=.29, ws=.335, rf=.485, rr=.70, bw=.865, ws_curve=.36, rear_curve=.18, roof_drop=.045, side_glass_end=.30, bpillar=.56,
        nose_top=.52, hood_f=.59, hood_u=.06, hood_ridge=.022, cowl=.66, belt_r=.73, deck=.765, tail_top=.73, nose_round=.12, tail_round=.06, nose_pinch=.12, tail_pinch=.06, sill=.115, flare=.018, waist=.016,
        frame_tag="chrome", chin="paint", dark_rocker=True, wheel="spoke10", tire_w=.27, extras=[("exhaust", 2, .34, .085)],
        decals=[F("trim", [(.36, .60), (.90, .57), (.97, .86), (.84, .82), (.44, .72)], 1), F("headlight", [(.40, .615), (.88, .59), (.94, .83), (.83, .79), (.46, .705)], 2), F("chrome", ellipse(.58, .665, .13, .11, 14), 3), F("lit:ffffff", ellipse(.58, .665, .095, .08, 14), 4), F("lit:ffffff", ellipse(.76, .69, .13, .12, 14), 3), F("lit:e0861c", [(.89, .62), (.92, .62), (.94, .81), (.90, .80)], 3),
                F("chrome", rrect(0, .63, .60, .15, .5), 1), F("grille", rrect(0, .63, .55, .105, .5), 2), F("chrome", rrect(0, .63, .54, .02, .3), 3),
                F("grille", rrect(0, .20, .74, .15, .4), 2), F("trim", rrect(.72, .23, .30, .17, .5), 1), F("lit:f2f5fa", ellipse(.72, .23, .14, .11, 12), 2),
                P("chrome", .31, .66, (.155, .170), (.185, .200)), P("taillight", .945, 1.0, (.34, .42), (.28, .42)),
                R("taillight", rrect(.72, .74, .46, .20, .35), 1), R("lit:e0861c", rrect(.72, .795, .36, .045, .3), 2), R("lit:ffffff", rrect(.72, .69, .36, .045, .3), 2),
                R("chrome", rrect(0, .80, .62, .035, .3), 2), R("trim", rrect(0, .16, 1.4, .13, .3), 1)])),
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
 # 2008 Jaguar XKR (X150): long-bonnet fastback coupe with muscular rear hips and a short tail. Own face: slim swept
 # lamps and one wide flat slot with two side ducts; no oval mouth, no mesh, no badge.
 "Berkshire Mark E":     ("jaguar_xkr_2008", "gt", 4.79, 1.89, 1.32, 2.75, 0.94, 0.70, dict(rho=.95, tumble=.38, ws=.405, rf=.55, rr=.635, bw=.94, ws_curve=.42, rear_curve=.10, roof_drop=.03, hood_f=.595, hood_u=.06, hood_ridge=.03, cowl=.66, belt_r=.68,
        nose_top=.50, nose_round=.17, tail_round=.14, nose_pinch=.12, tail_pinch=.12, deck=.72, tail_top=.65, flare=.035, flare_f=1.0, flare_r=1.6, waist=.02, side_glass_end=.40, sill=.12, frame_tag="trim", chin="paint", dark_rocker=True,
        wheel="y5", tire_w=.31, plate_y=.30, extras=[("exhaust", 2, .34, .065, .03)],
        decals=[F("trim", [(.50, .74), (.94, .66), (.96, .80), (.58, .88)], 1), F("headlight", [(.54, .755), (.92, .69), (.935, .785), (.60, .855)], 2), F("lit:ffffff", ellipse(.70, .775, .09, .09, 12), 3), F("lit:e0861c", rrect(.86, .73, .08, .05, .4), 3),
                F("grille", rrect(0, .36, .98, .15, .4), 1), F("chrome", rrect(0, .36, .94, .018, .3), 2), F("grille", rrect(.80, .27, .24, .18, .4), 1), F("trim", rrect(0, .11, 1.5, .08, .3), 1),
                P("trim", .295, .325, (.36, .52), (.38, .52)),
                P("taillight", .955, 1.0, (.36, .48), (.36, .50)),
                R("taillight", [(.46, .74), (.94, .70), (.92, .84), (.54, .84)], 1), R("lit:ffffff", rrect(.60, .79, .10, .05, .4), 2), R("trim", rrect(0, .17, 1.3, .20, .4), 1)])),
 # 2006 Alfa Romeo GT 3.2: compact wedge coupe with a high tail, arched roof and a fast hatch. Own face: slim lamps and
 # two plain wide slots with an offset plate; no shield, no badge.
 "Bartoli Serpent":      ("alfa_romeo_gt", "coupe", 4.49, 1.763, 1.39, 2.596, 0.93, 0.66, dict(rho=.90, tumble=.36, ws=.355, rf=.50, rr=.655, bw=.90, ws_curve=.42, rear_curve=.16, roof_drop=.05, side_glass_end=.55, hood_f=.575, hood_u=.05, hood_ridge=.03, cowl=.66, belt_r=.72,
        nose_top=.50, nose_round=.13, tail_round=.10, nose_pinch=.12, tail_pinch=.10, deck=.80, tail_top=.74, flare=.022, flare_f=1.2, flare_r=1.2, waist=.02, sill=.13, frame_tag="trim", chin="paint", dark_rocker=True,
        wheel="spoke7", tire_w=.27, plate_y=.34, extras=[("exhaust", 1, .34, .075, .03)],
        decals=[F("trim", [(.46, .72), (.95, .66), (.96, .82), (.50, .82)], 1), F("headlight", [(.50, .735), (.92, .685), (.935, .80), (.53, .805)], 2), F("lit:ffffff", ellipse(.62, .765, .07, .06, 12), 3), F("lit:ffffff", ellipse(.78, .755, .08, .07, 12), 3), F("lit:e0861c", rrect(.90, .745, .04, .07, .4), 3),
                F("grille", rrect(0, .50, .62, .08, .4), 1), F("grille", rrect(0, .24, 1.05, .16, .35), 1), F("trim", rrect(.82, .26, .18, .13, .5), 1), F("lit:f4f8ff", ellipse(.82, .26, .08, .08, 12), 2), F("trim", rrect(0, .10, 1.4, .07, .3), 1),
                P("taillight", .955, 1.0, (.42, .54), (.42, .56)),
                R("taillight", [(.42, .74), (.95, .70), (.95, .82), (.46, .82)], 1), R("lit:ffffff", rrect(.56, .78, .12, .05, .4), 2), R("trim", rrect(0, .17, 1.3, .20, .4), 1)])),
 "Berkshire V12-S":      ("aston_martin_db9", "gt", 4.71, 1.875, 1.27, 2.74, 0.93, 0.68, dict(
        decals=[P("headlight", .006, .075, (.30, .56), (.45, .55), .8), F("grille", rrect(0, .44, .80, .42, .7)), F("chrome", rrect(0, .44, .86, .48, .7), .5),
                F("trim", rrect(.72, .18, .3, .1, .6)), ("fvent", "chrome", .005, .045, .30, .44),
                P("taillight", .955, 1.0, (.24, .42), (.22, .44)), R("taillight", rrect(.74, .74, .34, .18, .6))])),
 "Bartoli Cruiser":      ("maserati_4200_gt", "gt", 4.52, 1.82, 1.31, 2.44, 0.95, 0.66, dict(rr=.68, bw=.83, rear_curve=.1, deck=.68, tail_top=.66, roof_drop=.02, wheel="spoke7", flare=.015, extras=[("exhaust", 2, .26, .06)],
        decals=[P("headlight", .006, .085, (.28, .58), (.34, .56), .8), F("grille", rrect(0, .40, .58, .36, .8)), F("chrome", rrect(0, .40, .64, .42, .8), .5),
                R("taillight", rrect(.86, .66, .10, .44, .5)), R("taillight", rrect(.74, .84, .30, .10, .5)), R("taillight", rrect(.74, .48, .30, .10, .5))])),
 "Berkshire Tempest":    ("aston_martin_vanquish", "gt", 4.67, 1.92, 1.32, 2.69, 0.95, 0.68, dict(wheel="spoke7", flare=.045, flare_r=1.8, rho=.6, shoulder=.76, hood_ridge=.02, extras=[("exhaust", 1, .30, .06, .04)],
        decals=[P("headlight", .006, .09, (.34, .60), (.44, .58), .8), F("grille", rrect(0, .46, .72, .40, .5)), F("chrome", rrect(0, .46, .78, .46, .5), .5),
                F("grille", rrect(.66, .20, .30, .16, .5)), ("fvent", "trim", .004, .06, .24, .44),
                P("taillight", .96, 1.0, (.30, .40), (.30, .40)), R("taillight", rrect(.72, .76, .44, .12, .5))])),
 "Brutus Venom":         ("chevrolet_corvette_z06", "gt", 4.46, 1.94, 1.24, 2.69, 0.95, 0.68, dict(ws=.45, rf=.59, rr=.67, bw=.92, rear_curve=.2, nose_top=.30, hood_f=.44, wheel="spoke10", flare=.035, flare_r=1.9, grille="intake", extras=[("exhaust", 2, .08, .06)],
        decals=[P("headlight", .01, .10, (.40, .60), (.46, .58), .9), F("grille", rrect(0, .32, 1.2, .34, .5)), ("fvent", "trim", .004, .05, .22, .40),
                R("taillight", ellipse(.58, .66, .17, .30, 12)), R("taillight", ellipse(.80, .66, .17, .30, 12)), R("grille", rrect(0, .24, .5, .2, .4))])),
 "Kestrel Battleaxe":    ("tvr_sagaris", "gt", 4.05, 1.85, 1.20, 2.36, 0.85, 0.64, dict(ws=.43, rf=.58, rr=.63, bw=.86, rear_curve=.6, roof_drop=.07, wheel="race", flare=.04, wing=(.94, .02, .05, .7), extras=["side_exhaust"],
        decals=[P("headlight", .01, .08, (.36, .56), (.42, .54)), F("grille", rrect(0, .36, 1.1, .30, .5)),
                P("trim", .12, .16, (.62, .72), (.62, .72)), P("trim", .17, .21, (.62, .72), (.62, .72)), P("trim", .22, .26, (.62, .72), (.62, .72)), P("trim", .27, .31, (.62, .72), (.62, .72)),
                P("trim", .14, .28, (.84, .92), (.84, .92)), ("fvent", "trim", .002, .03, .20, .44), ("fvent", "trim", .035, .03, .20, .44),
                R("taillight", ellipse(.66, .70, .14, .24, 12)), R("taillight", ellipse(.84, .70, .14, .24, 12))])),
 "Linetti Shepherd":     ("lamborghini_gallardo", "mid", 4.30, 1.90, 1.165, 2.56, 0.95, 0.66, dict()),
 "Linetti Firestorm":    ("lamborghini_diablo_roadster", "mid", 4.47, 2.04, 1.12, 2.65, 1.00, 0.68, dict(kind="roadster", screen_h=.22, screen_len=.11, cockpit=(.33, .55), hoops=False, drive="L", wheel="spoke5")),
 "Linetti Terror":       ("lamborghini_murcielago", "mid", 4.58, 2.05, 1.135, 2.665, 1.00, 0.68, dict(wheel="spoke5")),
 "Mir Cars Raptor":      ("saleen_s7", "mid", 4.77, 1.99, 1.04, 2.70, 1.05, 0.68, dict(ws=.29, rf=.45, rr=.52, bw=.66, wing=(.88, .06, .08, .8), wheel="multi")),
 "Kestrel Guillotine":   ("tvr_tuscan", "gt", 4.24, 1.81, 1.20, 2.36, 0.90, 0.64, dict(ws=.42, rf=.57, rr=.67, bw=.87, rear_curve=.3, deck=.70, tail_top=.68, roof_tag="trim", wheel="spoke5", flare=.035, extras=[("exhaust", 2, .30, .06)],
        decals=[F("headlight", ellipse(.54, .66, .12, .22, 12), 2), F("headlight", ellipse(.70, .67, .12, .22, 12), 2), F("headlight", ellipse(.86, .66, .11, .20, 12), 2),
                F("trim", rrect(.70, .66, .46, .30, .9), 1), F("grille", rrect(0, .34, .80, .30, .6)),
                R("taillight", rrect(.78, .70, .26, .30, .9)), R("trim", rrect(0, .30, 1.0, .26, .3))])),
 "Brutus Thunderbolt":   ("shelby_cobra_concept", "roadster", 4.19, 1.92, 1.15, 2.50, 0.85, 0.70, dict(flare=.06, waist=.03, rho=.95, nose_top=.40, hood_f=.53, cowl=.66, belt_r=.66, ws=.48, bw=.74, cockpit=(.53, .74), drive="L", helmet=True, wheel="spoke5", grille="wide")),
 "Mir Cars Athletic C70":("pagani_zonda_c12s", "mid", 4.35, 2.06, 1.15, 2.73, 0.85, 0.68, dict(rf=.44, rr=.55, bw=.74, roof_drop=.06, rear_curve=.4, wing=(.93, .04, .05, .5), wheel="multi")),
 "Bartoli Track Cruiser":("maserati_mc12", "mid", 5.14, 2.10, 1.21, 2.80, 1.25, 0.70, dict(ws=.32, rf=.47, rr=.55, bw=.70, wing=(.93, .10, .07, .98), wheel="race")),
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
 "Berkshire Mark E":    {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .88), ("stripes", C("c9ced4"), .05, .03)]},
 "Bartoli Serpent":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("f0f0ea"), .05, .03)]},
 "Berkshire Blunt":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .9), ("stripes", C("c41e2a"), .05, .03)]},
 "Eisenach Bengal":     {1: [("splitter",), ("skirts",), ("roof_wing",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("roof_wing",), ("stripes", C("1c3f94"), .035, .02), ("stripes", C("d62828"), .02, .11)]},
 "Schroder Prince":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .935, .06, .05, .85), ("stripes", C("b3121d"), .05, .03)]},
 # plain club-racer parts: no bonnet scoop, twin stripes or ducktail
 "Brutus Widowmaker":        {1: [("front_bumper",), ("skirts",), ("diffuser",), ("wing", .925, .045, .045, .80)],
                         2: [("front_bumper", "col:c9ccd0", 3), ("splitter",), ("skirts",), ("diffuser",), ("side_band", "col:c9ccd0", .08, .315), ("wing", .915, .17, .06, .88)]},
 "Mir Cars Hutch":      {1: [("splitter",), ("ducktail",), ("scoop",)],
                         2: [("ducktail",), ("scoop", "trim", True), ("stripes", C("151515"), .06, .03)]},
 "Kestrel Speedster":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("roll_hoop",), ("wing", .93, .08, .05, .8), ("stripes", C("0a5c2e"), .05, .03)]},
 "Schroder Atrix Q32":  {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("roll_hoop",), ("wing", .93, .08, .05, .85), ("stripes", C("c41e2a"), .05, .03)]},
 "Strandberg Slipstream": {1: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .68)],
        2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .68), ("stripes", C("1c3f94"), .05, .03)]},
 "Brutus Picador": {1: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .68)],
        2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .68), ("stripes", C("c01a24"), .05, .03)]},
 "Schroder Blitz": {1: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .68)],
        2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .68), ("stripes", C("1a1a1a"), .05, .03)]},
 "Eisenach Caracal": {1: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .68)],
        2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .68), ("stripes", C("1a5fb4"), .05, .03)]},
 "Kronstadt Viscount": {1: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .68)],
        2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .68), ("stripes", C("8a8f96"), .05, .03)]},
 "Kronstadt Regent": {1: [("splitter",), ("skirts",), ("ducktail",)],
        2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("1a1a1a"), .05, .03)]},
 "Schroder Chancellor": {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("ducktail",), ("stripes", C("8a8f96"), .05, .03)]},
 "Strandberg Persian":  {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("roof_wing",), ("stripes", C("1a1a1a"), .05, .03)]},
 "Strandberg Admiral":  {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .06, .05, .82), ("stripes", C("1a1a1a"), .05, .03)]},
 "Brutus Kudu":         {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .06, .05, .82), ("stripes", C("8a1018"), .05, .03)]},
 "Mir Cars Pillager":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("ducktail",), ("scoop", "trim"), ("stripes", C("1a1a1a"), .05, .03)]},
 "Brutus Haymaker":     {1: [("splitter",), ("skirts",)],
                         2: [("pushbar",), ("skirts",), ("scoop", "trim", True), ("side_band", C("8a1018"), .12, .40, .30, .64)]},
 "Schroder Touring":    {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("stripes", C("c41e2a"), .05, .03, 0.0, 0.5)]},
 "Kronstadt Bogeyman":  {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("1a1a1a"), .05, .03)]},
 "Brutus Fighter":      {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("8a1018"), .05, .03)]},
 "Haechi Exodus":       {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .09, .05, .88), ("stripes", C("c41e2a"), .05, .03)]},
 "Kuro Zephyr":         {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("1c4fa8"), .05, .03)]},
 "Eisenach Margay":     {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("scoop", "trim"), ("stripes", C("1c4fa8"), .05, .03)]},
 "Strandberg Predator": {1: [("splitter",), ("roof_wing", "trim", "rr", .72)],
                         2: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .72), ("stripes", C("0b4ea2"), .05, .03), ("stripes", C("ffcc00"), .025, .13)]},
 "Schroder Habanero":   {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("stripes", C("8a1018"), .05, .03)]},
 "Brutus Mammoth":      {1: [("splitter",), ("skirts",)],
                         2: [("pushbar",), ("lightbar",), ("side_band", C("1a3fa0"))]},
 "Zenith Centerback":   {1: [("splitter", "trim", .012), ("skirts",), ("ducktail",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("8a1018"), .05, .03)]},
 "Brutus Sunstrike":    {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("151515"), .05, .03)]},
 "Eisenach Lynx":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("f2f2f2"), .05, .03)]},
 "Berkshire Falcon":    {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("c9a227"), .05, .03)]},
 "Kuro Kitsune":        {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .91, .12, .06, .9), ("stripes", C("1a1a1a"), .05, .03)]},
 "Kaze Sprite":         {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("f2f2f2"), .05, .03)]},
 "Tsubasa Raiden":      {1: [("splitter",), ("skirts",), ("roof_wing",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("roof_wing",), ("stripes", C("c8102e"), .05, .03)]},
 "Brutus Roadstar":    {1: [("splitter",), ("skirts",), ("scoop",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("scoop",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("f2f2f2"), .05, .03)]},
 "Brutus Ambassador":   {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("ducktail",)]},
 "Kronstadt Baron":     {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("ducktail",), ("stripes", C("1a1a1a"), .05, .03)]},
 "Strandberg Jetstream": {1: [("splitter",), ("skirts",)],
                          2: [("splitter",), ("skirts",), ("diffuser",), ("stripes", C("f2f2f2"), .05, .03)]},
 "Brutus Matador II":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("1a1a1a"), .05, .03)]},
 "Kaze Typhoon":        {1: [("splitter", "trim", .012), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .08, .05, .88), ("stripes", C("f2f2f2"), .05, .03)]},
 "Hoshi Orion":         {1: [("splitter", "trim", .012), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .08, .05, .88), ("stripes", C("0b4ea2"), .05, .03)]},
 "Schroder Smokescreen": {1: [("splitter",), ("skirts",), ("diffuser",)],
                          2: [("splitter",), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .74), ("scoop", "trim", True), ("stripes", C("1a1a1a"), .05, .03)]},
 "Strandberg Courier":  {1: [("splitter", "trim", .012), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .08, .05, .88), ("stripes", C("f2f2f2"), .05, .03)]},
 "Berkshire Greyhound": {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("stripes", C("f2f2f2"), .05, .03)]},
 "Mir Cars Meridian":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85)]},
 "Berkshire Burmese":   {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("c8ccd0"), .05, .03)]},
 "Kronstadt Kompressor": {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("c8ccd0"), .05, .03)]},
 "Brutus Captain":      {1: [("splitter",), ("skirts",)],
                         2: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .68), ("stripes", C("1a1a1a"), .05, .03)]},
 "Eisenach Formula":    {1: [("splitter",), ("skirts",), ("diffuser",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .08, .05, .88), ("stripes", C("f0f0ea"), .05, .03)]},
 "Berkshire Siamese":   {1: [("splitter",), ("skirts",), ("roof_wing", "trim", "rr", .68)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("roof_wing", "trim", "rr", .68), ("stripes", C("c8ccd0"), .05, .03)]},
 "Kuro Workhorse":      {1: [("splitter",), ("skirts",)],
                         2: [("pushbar",), ("skirts",), ("side_band", C("1a1a1a"), .12, .40, .30, .64)]},
 "Brutus Bodybuilder":  {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("c8ccd0"), .05, .03)]},
 "Berkshire Carbon":    {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("8a1018"), .05, .03)]},
 "Sochaux Mistral":     {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter", "trim", .012), ("skirts",), ("diffuser",)]},
 "Brutus Matador":      {1: [("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("diffuser",), ("wing", .93, .07, .05, .85), ("stripes", C("0d2a73"), .05, .03)]},
 "Straeda Volant":      {1:[("splitter",), ("skirts",), ("ducktail",)],
                         2: [("splitter",), ("skirts",), ("stripes", C("151515"), .045, .035, 0.0, 0.5)]},
}

# What sets each car apart at a glance: profile, window frames, mouldings and lower-body treatment.
# Merged over the entries above ("+decals" and "+extras" are added to the car's own lists).
STEEL, GOLD = "col:6f757c", "col:8a8270"
RUB = lambda tag, a=.31, b=.69, lo=.17, hi=.21: P(tag, a, b, (lo, hi), (lo, hi))
LOOK = {
 # --- lamps that wrap round onto the wings (the nose face alone made these look flat-fronted)
 "Zenith Stingray":      {"+decals": [N("trim", .068, (.61, .84), (.86, .96)), N("headlight", .060, (.625, .82), (.86, .94)), N("lit:e0861c", .030, (.66, .78), (.77, .86))]},
 "Zenith Centerback":    {"+extras": ["fin"], "+decals": [N("trim", .058, (.56, .86), (.84, .97)), N("headlight", .050, (.58, .84), (.84, .95)), N("lit:e0861c", .026, (.74, .82), (.84, .90))]},
 "Kuro Workhorse":       {"+decals": [N("trim", .034, (.57, .83), (.62, .84)), N("lit:e0861c", .028, (.595, .805), (.64, .82))]},
 "Brutus Bodybuilder":   {"+decals": [N("trim", .070, (.60, .78), (.74, .84)), N("headlight", .062, (.62, .76), (.74, .82)), N("lit:e0861c", .040, (.64, .74), (.70, .79))]},
 "Eisenach Formula":     {"+extras": ["fin"], "+decals": [N("trim", .072, (.60, .80), (.88, .98)), N("headlight", .064, (.62, .78), (.88, .96)), N("lit:e0861c", .034, (.70, .77), (.83, .88))]},
 "Strandberg Admiral":   {"+decals": [N("trim", .060, (.60, .77), (.78, .87)), N("lit:e0861c", .052, (.615, .75), (.78, .85))]},
 "Kronstadt Kompressor": {"+decals": [N("trim", .036, (.55, .79), (.58, .80)), N("lit:e0861c", .030, (.57, .77), (.60, .78))]},
 "Brutus Captain":       {"+decals": [N("chrome", .030, (.55, .83), (.57, .84)), N("lit:e0861c", .025, (.57, .81), (.59, .82))]},
 "Eisenach Margay":      {"doors": 2},
 "Schroder Touring":     {"doors": 2},
 "Tsubasa Raiden":       {"doors": 2},
 # --- wagons
 "Strandberg Predator":  dict(rho=.10, tumble=.12, ws=.36, rf=.45, rr=.955, bw=.985, rear_end=.70, rear_curve=0.0, belt_r=.62, cowl=.61, deck=.62, tail_top=.62, hood_f=.58, nose_top=.54, nose_round=.05, tail_round=.03, side_glass_end=1.0,
                              pillars=[(.715, .012, "trim"), (.90, .012, "trim")], lower_tag="trim", belt_strip="trim", **{"+decals": [P("taillight", .965, 1.0, (.24, .46), (.24, .46)), F("trim", rrect(0, .36, 1.9, .07, .2), 3)]}),
 "Strandberg Slipstream": dict(ws=.30, rf=.47, ws_curve=.42, rr=.86, bw=.975, rear_curve=.22, belt_r=.70, cowl=.60, deck=.76, tail_top=.75, hood_f=.55, nose_top=.48, nose_round=.15, roof_drop=.05, side_glass_end=1.0, chin="paint",
                              frame_tag="trim", pillars=[(.695, .014, "trim"), (.850, .010, "trim")], extras=[("roof_rails", False, "trim"), ("exhaust", 1, .30, .07, .034)]),
 "Brutus Picador":       dict(rho=.22, tumble=.15, ws=.345, rf=.455, rr=.955, bw=.99, belt_r=.63, cowl=.62, deck=.63, tail_top=.63, roof_drop=.0, nose_round=.07, side_glass_end=1.0, dark_rocker=True,
                              pillars=[(.70, .024, "paint"), (.895, .018, "paint")], belt_strip="trim", extras=[("exhaust", 2, .32, .07), ("roof_wing", "paint", "rr", .74)], **{"+decals": [RUB("trim")]}),
 "Schroder Blitz":       dict(ws=.36, rf=.50, rr=.85, bw=.965, rear_curve=.12, belt_r=.72, cowl=.66, deck=.73, tail_top=.72, side_glass_end=.12, flare=.045, flare_r=1.3, tire_w=.31, sill=.12, chin="paint", frame_tag="chrome", glass_top=.90,
                              pillars=[(.70, .016, "trim")], roof_drop=.05, **{"+extras": [("roof_wing", "paint", "rr", .66)]}),
 "Eisenach Caracal":     dict(ws=.395, rf=.52, rr=.89, bw=.98, hood_f=.60, hood_ridge=.035, cowl=.67, belt_r=.69, deck=.70, tail_top=.70, bpillar=.59, side_glass_end=.10, waist=.022, flare=.015, roof_tag="glass", chin="paint", frame_tag="trim",
                              pillars=[(.735, .014, "trim")], extras=[("roof_wing", "paint", "rr", .70), ("exhaust", 1, .30, .07, .034)]),
 "Kronstadt Viscount":   dict(rho=1.0, crown=.02, roof_crown=.045, ws=.325, rf=.48, ws_curve=.50, rr=.90, bw=.985, rear_curve=-.25, roof_drop=.06, nose_round=.15, tail_round=.12, belt_r=.65, deck=.66, tail_top=.65, side_glass_end=.55, glass_top=.90, chin="paint",
                              frame_tag="chrome", belt_strip="chrome", pillars=[(.71, .014, "trim"), (.875, .020, "paint")], wheel="spoke7", lower_tag=None, **{"+decals": [RUB("chrome", .31, .69, .10, .125)]}),
 # --- compact and executive saloons
 "Strandberg Jetstream": dict(ws=.32, rf=.47, rr=.66, bw=.955, rear_curve=.12, ws_curve=.42, deck=.72, tail_top=.71, side_glass_end=.42, dark_rocker=True, frame_tag="trim", chin="paint", belt_strip="trim", **{"+decals": [RUB("trim", lo=.10, hi=.17)]}),
 "Mir Cars Goblin":      dict(rho=.25, tumble=.20, ws=.365, rf=.475, rr=.735, bw=.835, rear_curve=.10, ws_curve=.12, deck=.73, tail_top=.70, belt_strip="chrome", frame_tag="trim", nose_round=.06, **{"+decals": [RUB("chrome", hi=.19)]}),
 "Kuro Vault":           dict(rho=.45, tumble=.24, ws=.345, rf=.47, rr=.735, bw=.84, rear_curve=.05, ws_curve=.18, lower_tag=GOLD, belt_strip="chrome", frame_tag="chrome", glass_top=.90, deck=.69, tail_top=.65),
 "Berkshire Greyhound":  dict(rho=.40, ws=.35, rf=.475, rr=.745, bw=.84, rear_curve=.10, tumble=.20, frame_tag="trim", dark_rocker=True, sill=.11, chin="paint", wheel="spoke10", tire_w=.27, flare=.02, wing=(.945, .03, .05, .80)),
 "Brutus Matador":       dict(ws=.30, rf=.455, rr=.73, bw=.90, ws_curve=.45, rear_curve=.40, nose_round=.13, roof_drop=.04, frame_tag="trim", bpillar=.52, side_glass_end=.62, lower_tag=STEEL, chin=STEEL, **{"+extras": ["ducktail"], "+decals": [RUB("trim", .30, .70, .20, .235)]}),
 "Sochaux Mistral":      dict(ws=.315, rf=.465, rr=.68, bw=.925, ws_curve=.45, rear_curve=.30, roof_drop=.05, deck=.73, tail_top=.68, tail_round=.12, frame_tag="chrome", glass_top=.90, chin="paint", **{"+decals": [RUB("chrome", hi=.195)]}),
 "Schroder Prince":      dict(ws=.325, rf=.46, rr=.63, bw=.89, roof_drop=.07, belt_strip="chrome", frame_tag="chrome", glass_top=.90, wheel="multi", chin="paint", **{"+decals": [RUB("chrome", hi=.195)]}),
 # --- everyman saloons
 "Hoshi Orion":          dict(rho=.50, ws=.35, rf=.475, rr=.755, bw=.865, rear_curve=.12, frame_tag="paint", side_glass_end=.70, chin="paint", dark_rocker=True, flare=.02, wing=(.93, .07, .05, .82), wheel="multi"),
 "Kaze Typhoon":         dict(rho=.85, ws=.345, rf=.51, rr=.69, bw=.89, ws_curve=.42, rear_curve=.40, deck=.72, tail_top=.68, frame_tag="trim", nose_round=.15, hood_f=.53, nose_top=.49, flare=.025, dark_rocker=True, wheel="spoke10", **{"+extras": ["ducktail"]}),
 "Mir Cars Meridian":    dict(rho=.20, tumble=.17, ws=.36, rf=.465, rr=.755, bw=.845, rear_curve=.02, ws_curve=.10, nose_round=.05, tail_round=.04, belt_strip="chrome", frame_tag="chrome", glass_top=.90, chin="paint", belt_r=.69, cowl=.66, **{"+decals": [RUB("chrome", .31, .69, .08, .11)]}),
 "Strandberg Courier":   dict(rho=.40, ws=.335, rf=.49, rr=.775, bw=.915, rear_curve=.25, ws_curve=.40, deck=.75, tail_top=.71, belt_r=.70, side_glass_end=.30, waist=.028, flare=.02, chin="paint", dark_rocker=True, frame_tag="trim", tail_round=.05),
 # --- big saloons
 "Brutus Miami":         dict(belt_strip="chrome", chin="paint", rho=.35, tumble=.22, bpillar=.555, **{"+decals": [RUB("chrome", hi=.195)]}),
 "Zenith Diplomat":      dict(rho=.22, tumble=.18, ws=.37, rf=.465, rr=.76, bw=.835, rear_curve=0.0, belt_strip="chrome", frame_tag="chrome", glass_top=.90, lower_tag=STEEL, nose_round=.06, tail_round=.05),
 "Brutus Ambassador":    dict(rho=.45, tumble=.22, ws=.365, rf=.475, rr=.735, bw=.815, rear_curve=0.0, side_glass_end=.0, pillars=[(.725, .030, "paint")], bpillar=.565, belt_strip="chrome", deck=.70, tail_top=.67, **{"+decals": [RUB("chrome", .30, .69, .09, .13)]}),
 "Kronstadt Baron":      dict(rho=.95, ws=.32, rf=.475, rr=.695, bw=.885, ws_curve=.45, rear_curve=.30, roof_drop=.06, belt_strip="chrome", chin="paint", tail_round=.14, tail_pinch=.10, tail_top=.58, frame_tag="trim", **{"+decals": [RUB("chrome", hi=.195)]}),
 "Brutus Matador II":    dict(rho=.35, tumble=.28, belt_r=.77, cowl=.71, deck=.78, tail_top=.73, ws=.355, rf=.49, rr=.70, bw=.89, rear_curve=.25, frame_tag="trim", dark_rocker=True, wheel="spoke10", tire_w=.30, flare=.022, **{"+extras": ["ducktail"]}),
 "Berkshire Mocha":      dict(ws=.38, rf=.50, rr=.70, bw=.82, rear_curve=.20, belt_strip="chrome", frame_tag="chrome", glass_top=.88, chin="paint", belt_r=.63, cowl=.60, tail_top=.46, **{"+decals": [RUB("chrome", hi=.19)]}),
 # --- sport coupes
 "Berkshire Blunt":      dict(ws=.355, rf=.50, rr=.65, bw=.86, rear_curve=.20, ws_curve=.45, roof_drop=.05, frame_tag="trim", chin="paint", sill=.10, dark_rocker=True, wheel="multi", tire_w=.30, **{"+extras": ["ducktail"]}),
 "Zenith Horizon":       dict(ws=.345, rf=.51, rr=.57, bw=.95, rear_curve=.10, roof_drop=.04, flare=.055, tail_round=.12, side_glass_end=.16, deck=.68, chin="paint", dark_rocker=True, wheel="y5", tire_w=.30),
 "Kuro Serenity":        dict(ws=.385, rf=.525, rr=.655, bw=.845, rear_curve=.35, ws_curve=.50, side_glass_end=.05, lower_tag=GOLD, belt_strip="chrome", chin="paint", tail_top=.50, deck=.60),
 # --- grand tourers
 "Berkshire V12-S":      dict(ws=.41, rf=.565, rr=.62, bw=.97, rear_curve=.10, roof_drop=.02, deck=.70, tail_top=.64, tail_round=.14, tail_pinch=.14, waist=.03, chin="paint", frame_tag="chrome", glass_top=.90, wheel="multi",
                              **{"-front": True, "+decals": [P("trim", .015, .135, (.36, .50), (.53, .56), .8), P("lit:f2f5fa", .025, .115, (.39, .48), (.52, .545), .8)] + [F("chrome", rrect(0, y, .74, .022, .3), 2) for y in (.34, .44, .54)]}),
 "Bartoli Cruiser":      dict(rho=1.0, ws=.36, rf=.52, rr=.695, bw=.83, ws_curve=.45, rear_curve=-.10, roof_drop=.03, side_glass_end=.10, nose_round=.20, nose_pinch=.24, hood_f=.46, tail_round=.10, wheel="y5", chin="paint",
                              **{"-front": True, "+decals": [P("chrome", .012, .070, (.30, .47), (.36, .44), .6), P("lit:f2f5fa", .018, .060, (.33, .44), (.37, .43), .6)] + [F("chrome", rrect(x, .40, .025, h, .3), 2) for x, h in ((0, .30), (.08, .24), (.16, .20))]}),
 "Berkshire Tempest":    dict(rho=.45, ws=.425, rf=.575, rr=.665, bw=.905, rear_curve=.30, flare=.075, flare_f=1.0, flare_r=1.9, waist=.045, hood_ridge=.04, sill=.10, dark_rocker=True, chin="trim", belt_r=.70, deck=.72, tail_top=.68, frame_tag="trim",
                              **{"-front": True, "+extras": ["ducktail"], "+decals": [P("chrome", .010, .075, (.38, .58), (.40, .56)), P("trim", .014, .070, (.40, .56), (.42, .545), 1.0), P("lit:f2f5fa", .020, .038, (.41, .55), (.42, .54)), P("lit:f2f5fa", .046, .064, (.42, .54), (.43, .53))] + [F("grille", rrect(0, .46, .72, .40, .5), 2)] + [F("chrome", rrect(0, y, .70, .018, .3), 3) for y in (.33, .41, .49, .57)]}),
 "Brutus Venom":         dict(rho=.55, ws=.46, rf=.60, rr=.64, bw=.965, rear_curve=.02, roof_drop=.0, roof_tag="trim", deck=.70, tail_top=.68, tail_round=.03, tail_pinch=.02, chin="paint", dark_rocker=True, flare=.05,
                              **{"-front": True, "+extras": [("scoop", True)], "+decals": [P("trim", .020, .115, (.36, .60), (.46, .60), .9), P("lit:f2f5fa", .030, .058, (.42, .56), (.45, .57)), P("lit:f2f5fa", .070, .098, (.47, .57), (.49, .58))]}),
 "Kestrel Battleaxe":    dict(rr=.66, bw=.80, rear_curve=-.20, chin="paint", tail_top=.70, deck=.72, tail_round=.04, wing=(.90, .11, .07, .92), wheel="race", dark_rocker=True,
                              **{"-front": True, "+decals": [P("lit:f2f5fa", a, a + .022, (.33 + i * .02, .43 + i * .02), (.34 + i * .02, .44 + i * .02)) for i, a in enumerate((.015, .045, .075))]}),
 "Kestrel Guillotine":   dict(rho=1.0, ws=.455, rf=.60, rr=.69, bw=.92, ws_curve=.50, rear_curve=.40, nose_round=.22, nose_pinch=.26, tail_round=.16, tail_pinch=.16, waist=.05, deck=.66, tail_top=.54, chin="paint", wheel="y5"),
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
def _wrap_lamps():
    boxy = ("box_suv", "suv", "pickup", "box_sedan")
    for n, c in list(CARS.items()):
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
        CARS[n] = c[:8] + ({**ov, "decals": list(dec) + [N("trim", ln + .007, (lo - .015, hi + .015), (far[0] - .01, far[1] + .015)), N("headlight", ln, (lo, hi), far)]},)
_wrap_lamps()

# ---------------------------------------------------------------- four-door proportions
def _four_door_stance():
    """Put the cabin where a real one sits: screen base about 0.55 m behind the front axle, boot starting about 0.45 m
    behind the rear axle, and the middle pillar half way along the doors. Moves are capped so each car keeps its own shape."""
    for n, c in list(CARS.items()):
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
        CARS[n] = c[:8] + (new,)
_four_door_stance()

# ---------------------------------------------------------------- low, sleek wagons
def _sleek_wagons():
    """Lower cabin on every estate: roof about 8% down and falling towards the back, faster windscreen and tailgate, slim rails."""
    for n, c in list(CARS.items()):
        if c[1] != "wagon": continue
        ov = c[8]; p = {**BASE, **ARCH["wagon"], **ov}
        rr = max(min(p["rr"], .925) - .04, min(p["rr"], .875))          # still long enough to read as a wagon
        new = {**ov, "roof": .945 * p.get("roof", 1.0), "rf": p["rf"] + .025, "ws_curve": max(p["ws_curve"], .30), "rr": rr,
               "roof_drop": max(p["roof_drop"], .02) + .03, "tumble": max(p["tumble"], .20) + .04,
               "rail_h": .016, "rail_t": .016}
        if p.get("rear_end"): new["rear_end"] = .90 * p["rear_end"]
        CARS[n] = c[:4] + (round(c[4] * .97, 3),) + c[5:8] + (new,)
_sleek_wagons()
