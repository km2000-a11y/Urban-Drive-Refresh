"""Everyday cars for the traffic, five or six per track. Same format as CARS in specs.py:
scene: (arch, L, W, H, WB, FO, tyreD, overrides), plus the paint colours each one can turn up in."""
from specs import F, R, T, P
from carbody import rrect, ellipse


# ---------------------------------------------------------------- face and tail pieces (x: 0 middle .. 1 edge, y: 0 bottom .. 1 top of the face)
def _grow(poly, d):
    cx, cy = sum(x for x, _ in poly) / len(poly), sum(y for _, y in poly) / len(poly)
    return [(min(x + (d if x > cx else -d), .985), y + (d * 1.3 if y > cy else -d * 1.3)) for x, y in poly]

def hl(x0, x1, y0, y1, up=0.0, cut=0.0, bulbs=2, amber="out", rim="trim"):
    """Headlamp unit; up lifts its outer end, cut slants the inner top corner."""
    q = [(x0, y0), (x1, y0 + up * .5), (x1, y1 + up), (x0 + cut, y1)]
    out = [F(rim, _grow(q, .018), 1), F("headlight", q, 2)]
    w, h = x1 - x0, y1 - y0; a = .16 * w if amber else 0
    lo, hi = x0 + .05 * w + cut * .5 + (a if amber == "in" else 0), x1 - .06 * w - (a if amber == "out" else 0)
    d = min(.78 * h, (hi - lo) / max(bulbs, 1) / .66)
    for i in range(bulbs):
        x = lo + (hi - lo) * (i + .5) / bulbs; y = .5 * (y0 + y1) + up * .75 * (x - x0) / w
        out += [F("col:aab0b6", ellipse(x, y, d * .66, d, 14), 3), F("lit:ffffff", ellipse(x, y, d * .46, d * .70, 12), 4)]
    if amber:
        x = x1 - a * .75 if amber == "out" else x0 + a * .75 + cut * .4
        out.append(F("lit:e0861c", rrect(x, .5 * (y0 + y1) + (up * .7 if amber == "out" else 0), a, h * .74, .3), 3))
    return out

def rounds(xs, y, d, rim="chrome"):
    """Separate round lamps."""
    return [q for x in xs for q in (F(rim, ellipse(x, y, d * .66 + .025, d + .04, 16), 2), F("headlight", ellipse(x, y, d * .66, d, 16), 3), F("lit:ffffff", ellipse(x, y, d * .40, d * .6, 12), 4))]

def gr(w, y0, y1, frame="chrome", bars=0, vert=0, taper=0.0, r=.2, bar="chrome", edge=.03):
    """Grille, w = full width; taper narrows the bottom."""
    y, h = .5 * (y0 + y1), y1 - y0
    if taper:
        k = 1 - taper; a, b = w / 2, w / 2 * k
        o = [(-b - edge, y0 - edge), (b + edge, y0 - edge), (a + edge, y1 + edge), (-a - edge, y1 + edge)]; i = [(-b, y0), (b, y0), (a, y1), (-a, y1)]
    else:
        o, i = rrect(0, y, w + 2 * edge, h + 2.4 * edge, r), rrect(0, y, w, h, r)
    out = ([F(frame, o, 2)] if frame else []) + [F("grille", i, 3)]
    for n in range(bars):
        t = (n + 1) / (bars + 1); out.append(F(bar, rrect(0, y0 + h * t, w * (1 - taper * (1 - t)) * .97, min(.022, h * .16), .2), 4))
    for n in range(vert):
        x = w / 2 * (n + .5) / vert; out.append(F(bar, rrect(x, y, .014, h * .96, .1), 4))
    return out

def kidneys(w, y0, y1, gap=.02):
    """Two upright openings side by side."""
    x = gap + w / 2; y, h = .5 * (y0 + y1), y1 - y0
    return [F("chrome", rrect(x, y, w, h, .6), 2), F("grille", rrect(x, y, w - .035, h - .05, .6), 3)] + [F("col:70757a", rrect(x + k * w * .22, y, .010, h * .72, .1), 4) for k in (-1, 0, 1)]

def low(w=1.0, y=.24, h=.13, fog=.74, line=None):
    """Lower intake, fog lamps, and a rubbing strip across the bumper."""
    out = [F("grille", rrect(0, y, w, h, .35), 1)]
    if fog: out += [F("trim", ellipse(fog, y, .17, .14, 12), 1), F("lit:f2f5fa", ellipse(fog, y, .10, .09, 12), 2)]
    if line: out.append(F("trim", rrect(0, line, 1.88, .045, .3), 1))
    return out

def tl(x0, x1, y0, y1, up=0.0, cut=0.0, amber="top", white="in", wrap=.035, strip=None):
    """Tail lamp unit, carried on round the corner."""
    q = [(x0, y0), (x1, y0 + up * .4), (x1, y1 + up), (x0 + cut, y1)]; w, h = x1 - x0, y1 - y0; y = .5 * (y0 + y1)
    out = [R("trim", _grow(q, .012), 1), R("taillight", q, 2)]
    if amber == "top": out.append(R("lit:e0861c", rrect(x0 + .58 * w + cut * .3, y1 - .17 * h + up * .3, w * .62, h * .20, .2), 3))
    if amber == "out": out.append(R("lit:e0861c", rrect(x1 - .13 * w, y + up * .3, w * .20, h * .80, .2), 3))
    if amber == "mid": out.append(R("lit:e0861c", rrect(x0 + .52 * w, y, w * .74, h * .24, .2), 3))
    if white == "in": out.append(R("lit:ffffff", rrect(x0 + .17 * w + cut * .4, y - .10 * h, w * .20, h * .40, .2), 3))
    if white == "low": out.append(R("lit:ffffff", rrect(x0 + .52 * w, y0 + .17 * h, w * .62, h * .18, .2), 3))
    out.append(R("lit:ff5a4a", rrect(x0 + .60 * w, y - (.02 if white != "low" else -.02), w * .36, h * .22, .3), 3))
    if wrap: out.append(T("taillight", wrap, (y0 + .02, y1 + up * .8), (y0 + .04, y1 + up * .8 - .03)))
    if strip: out.append(R(strip, rrect(0, y, 2 * x0 + .02, h * .8, .1), 1))
    return out

def back(line=None, dark=1.3, chrome=None):
    """Lower rear bumper, rubbing strip, bright line above the plate."""
    out = [R("trim", rrect(0, .17, dark, .11, .3), 1)] if dark else []
    if line: out.append(R("trim", rrect(0, line, 1.88, .045, .3), 1))
    if chrome: out.append(R("chrome", rrect(0, chrome, .80, .03, .3), 1))
    return out

def car(arch, dims, wheel, decals, **ov):
    pil = ov.pop("pil", .695)
    d = dict(chin="paint", rear_chin="paint", wheel=wheel, decals=decals, frame_tag="trim", extras=[("exhaust", 1, .32, .06, .022)])
    if pil and arch in ("sedan", "lux", "box_sedan"): d["pillars"] = [(pil, .011, "trim")]
    d.update(ov)
    return (arch,) + dims + (d,)


# ---------------------------------------------------------------- paint
SILVER, WHITE, BLACK, GREY, NAVY, RED, GREEN, BEIGE, GOLD, BLUE, WINE, SAND = (
    "b9bcc0", "eceae4", "151619", "5d6167", "1f2f52", "a3181d", "1f4a37", "c3b595", "a8926a", "2c5d97", "571a24", "d3c7ab")
YELLOW, LIME, ORANGE, SKY, CREAM, BROWN = "e6b81c", "7fae2e", "d2601a", "7fa6c4", "e7dcc0", "5b4030"

# scene: (car, colours)
TRAFFIC = {}

# ---------------------------------------------------------------- Bogota Airport
TRAFFIC["honda_odyssey_2008"] = (car("suv", (5.14, 1.96, 1.75, 3.00, 1.00, .69), "spoke7",
    hl(.40, .94, .58, .80, .05, .10) + gr(.62, .58, .78, bars=2, taper=.12) + low(1.2, .26, .15) + tl(.74, .95, .46, .96, white="low") + back(chrome=.66),
    sill=.15, nose_bot=.17, tail_bot=.20, nose_top=.50, hood_f=.55, hood_u=.05, cowl=.585, belt_r=.60, deck=.60, tail_top=.58, ws=.235, rf=.41, rr=.93, bw=.975, rear_end=.84, rear_curve=.1,
    side_glass_end=.80, bpillar=.47, pillars=[(.70, .012, "trim")], tumble=.20, rho=.60, tire_w=.22, ws_curve=.35, nose_round=.13, nose_pinch=.12, glass_top=.84, min_thick=.14, arch_gap=1.10), [SILVER, NAVY, WHITE, BEIGE, GREY])
TRAFFIC["ford_taurus_2001"] = (car("sedan", (5.02, 1.85, 1.43, 2.76, 1.05, .65), "spoke7",
    hl(.38, .92, .58, .80, .02, .12) + gr(.46, .60, .76, r=.9) + [F("chrome", ellipse(0, .68, .12, .08, 14), 5)] + low(1.0, .27, .13) + tl(.50, .94, .56, .84, .02, .08, amber=None) + back(dark=1.2),
    rho=.85, tumble=.36, ws=.315, rf=.46, rr=.69, bw=.85, ws_curve=.45, rear_curve=.25, roof_drop=.05, side_glass_end=.35, nose_top=.50, hood_f=.57, cowl=.65, belt_r=.68, deck=.71, tail_top=.67, nose_round=.17, tail_round=.12, nose_pinch=.14, tail_pinch=.09, tire_w=.21), [GOLD, WHITE, GREEN, SILVER, RED])
TRAFFIC["chevrolet_malibu_2004"] = (car("sedan", (4.78, 1.78, 1.46, 2.70, .97, .64), "spoke5",
    hl(.40, .94, .62, .86, .02, .04) + gr(.76, .60, .84, "trim", taper=.10) + [F("chrome", rrect(0, .72, 1.88, .05, .2), 5)] + low(1.1, .27, .15) + tl(.60, .95, .56, .90, amber=None) + back(chrome=.74),
    rho=.50, tumble=.28, ws=.315, rf=.45, rr=.72, bw=.86, ws_curve=.28, rear_curve=.08, roof_drop=.02, side_glass_end=.20, nose_top=.58, hood_f=.625, cowl=.67, belt_r=.70, deck=.74, tail_top=.71, nose_round=.11, tail_round=.06, nose_pinch=.10, tail_pinch=.04, tire_w=.20), [SILVER, WHITE, NAVY, GOLD, RED])
TRAFFIC["lincoln_town_car_2003"] = (car("box_sedan", (5.47, 1.99, 1.50, 2.99, 1.07, .70), "multi",
    hl(.44, .94, .60, .83, 0, .03, amber="out", rim="chrome") + gr(.56, .52, .86, vert=6, r=.15) + low(1.0, .23, .10, line=.42) + tl(.66, .94, .52, .86, white="in", amber=None) + back(.40, chrome=.80) + [P("chrome", .325, .69, (.10, .13), (.10, .13))],
    rho=.50, tumble=.27, ws=.325, rf=.44, rr=.70, bw=.80, ws_curve=.22, rear_curve=.02, roof_drop=.02, side_glass_end=.08, pil=.672, nose_top=.58, hood_f=.63, cowl=.665, belt_r=.68, deck=.71, tail_top=.68, nose_round=.10, tail_round=.07, nose_pinch=.07, tail_pinch=.05, frame_tag="chrome", tire_w=.22), [BLACK, SILVER, WHITE, NAVY])
TRAFFIC["gmc_safari_1996"] = (car("box_suv", (4.82, 1.97, 1.90, 2.82, .82, .70), "dish",
    [F("trim", rrect(0, .70, 1.86, .36, .1), 1)] + hl(.56, .92, .60, .82, 0, 0, bulbs=1, rim="chrome") + gr(.96, .56, .85, bars=2, bar="col:9a9da0") + low(.9, .24, .09, None, .40) + tl(.82, .97, .30, .62, amber=None, white="low", wrap=.02) + back(.22, 0) + [R("trim", rrect(0, .62, .015, 1.0, .1), 1)],
    sill=.17, nose_bot=.18, tail_bot=.19, nose_top=.50, hood_f=.545, hood_u=.04, cowl=.575, belt_r=.58, deck=.58, tail_top=.58, ws=.225, rf=.345, rr=.965, bw=.99, rear_end=.96, bpillar=.42, side_glass_end=.9, pillars=[(.63, .014, "paint"), (.80, .012, "paint")],
    tumble=.11, rho=.25, tire_w=.22, ws_curve=.15, nose_round=.06, nose_pinch=.05, roof_crown=.012, min_thick=.15, arch_gap=1.12, lift=True), [WHITE, WINE, GREEN, BEIGE, NAVY])

# ---------------------------------------------------------------- Chernobyl
TRAFFIC["lada_2107_1989"] = (car("box_sedan", (4.145, 1.62, 1.44, 2.424, .68, .59), "dish",
    [F("chrome", rrect(0, .70, 1.88, .36, .10), 1), F("grille", rrect(0, .70, .84, .30, .08), 2)] + [F("col:8f9397", rrect(x, .70, .012, .28, .1), 3) for x in (.06, .14, .22, .30, .38)] + [F("headlight", rrect(.685, .70, .44, .29, .12), 2), F("lit:ffffff", rrect(.64, .70, .27, .22, .2), 3), F("lit:e0861c", rrect(.875, .70, .07, .26, .2), 3),
     F("chrome", rrect(0, .30, 1.92, .13, .2), 1), F("trim", rrect(0, .30, 1.84, .05, .3), 2), R("taillight", rrect(.74, .68, .40, .24, .12), 1), R("lit:e0861c", rrect(.88, .68, .11, .20, .1), 2), R("lit:ffffff", rrect(.60, .63, .11, .11, .1), 2), R("chrome", rrect(0, .29, 1.92, .13, .2), 1), R("trim", rrect(0, .29, 1.84, .05, .3), 2)],
    rho=.10, tumble=.20, ws=.33, rf=.435, rr=.72, bw=.80, ws_curve=.05, rear_curve=.0, roof_drop=.01, side_glass_end=.10, bpillar=.545, pil=.69, nose_top=.60, hood_f=.625, hood_u=.03, cowl=.66, belt_r=.665, deck=.67, tail_top=.655, nose_round=.05, tail_round=.04, nose_pinch=.03, tail_pinch=.02, sill=.17, frame_tag="chrome", tire_w=.17), [CREAM, RED, WHITE, BLUE, BEIGE])
TRAFFIC["mercedes_230e_1982"] = (car("box_sedan", (4.725, 1.786, 1.438, 2.795, .86, .64), "dish",
    hl(.40, .90, .57, .84, 0, 0, bulbs=2, rim="chrome", amber="out") + gr(.40, .46, .92, vert=4, bars=2, r=.12) + [F("chrome", rrect(0, .32, 1.94, .13, .2), 1), F("trim", rrect(0, .32, 1.86, .06, .3), 2)] + tl(.56, .95, .54, .82, amber="out") + [R("chrome", rrect(0, .32, 1.94, .13, .2), 1), R("trim", rrect(0, .32, 1.86, .06, .3), 2)] + [P("chrome", .315, .66, (.33, .36), (.33, .36))],
    rho=.35, tumble=.27, ws=.335, rf=.445, rr=.70, bw=.80, ws_curve=.15, rear_curve=.0, roof_drop=.015, side_glass_end=.08, nose_top=.56, hood_f=.60, cowl=.65, belt_r=.655, deck=.66, tail_top=.63, nose_round=.06, tail_round=.05, nose_pinch=.05, tail_pinch=.05, sill=.16, frame_tag="chrome", tire_w=.19), [SAND, WHITE, GREEN, NAVY, BROWN])
TRAFFIC["audi_100_avant_1992"] = (car("wagon", (4.79, 1.777, 1.44, 2.69, .96, .64), "spoke5",
    hl(.42, .94, .60, .82, 0, .03) + gr(.70, .60, .81, bars=3, bar="col:3a3d40") + low(1.1, .27, .13, line=.42) + tl(.62, .95, .52, .82, amber="top", strip="col:5c0d10") + back(.40),
    pillars=[(.735, .012, "trim")], nose_top=.55, hood_f=.60, cowl=.64, belt_r=.665, deck=.665, tail_top=.64, ws=.325, rf=.455, rr=.88, bw=.97, rear_end=.84, rho=.55, tumble=.27, nose_round=.10, nose_pinch=.08, tire_w=.20, extras=["roof_rails", ("exhaust", 1, .32, .06, .022)]), [GREEN, SILVER, WINE, NAVY, WHITE])
TRAFFIC["gaz_24_volga_1978"] = (car("box_sedan", (4.735, 1.80, 1.49, 2.80, .80, .67), "dish",
    [F("chrome", rrect(0, .68, 1.86, .34, .15), 1), F("grille", rrect(0, .68, 1.16, .28, .1), 2)] + [F("chrome", rrect(x, .68, .022, .27, .1), 3) for x in (.05, .15, .25, .35, .45, .55)] + rounds((.76,), .69, .30) + [F("lit:e0861c", rrect(.76, .43, .18, .07, .3), 2), F("chrome", rrect(0, .28, 1.96, .13, .3), 1)] +
    tl(.84, .96, .48, .90, amber="top", white="low", wrap=.02) + [R("chrome", rrect(0, .28, 1.96, .13, .3), 1), R("chrome", rrect(0, .62, 1.5, .03, .2), 1), P("chrome", .305, .67, (.42, .45), (.42, .45))],
    rho=.25, tumble=.24, ws=.33, rf=.43, rr=.71, bw=.79, ws_curve=.12, rear_curve=.05, roof_drop=.015, side_glass_end=.12, nose_top=.61, hood_f=.63, hood_u=.03, cowl=.665, belt_r=.665, deck=.66, tail_top=.65, nose_round=.05, tail_round=.04, nose_pinch=.04, tail_pinch=.04, sill=.17, frame_tag="chrome", tire_w=.18), [BLACK, CREAM, SKY, WHITE, LIME])
TRAFFIC["volvo_240_1985"] = (car("box_sedan", (4.79, 1.71, 1.46, 2.65, .90, .64), "dish",
    hl(.40, .93, .60, .85, 0, 0, bulbs=1, amber="out", rim="chrome") + gr(.68, .58, .87, vert=5, bar="col:85898d", r=.08) + [F("chrome", rrect(.0, .72, .035, .30, .1), 5)] + [F("trim", rrect(0, .32, 1.96, .19, .2), 1), F("chrome", rrect(0, .36, 1.9, .025, .2), 2)] + tl(.60, .95, .52, .88, amber="mid", white="low") + [R("trim", rrect(0, .31, 1.96, .19, .2), 1), R("chrome", rrect(0, .35, 1.9, .025, .2), 2)],
    rho=.12, tumble=.20, ws=.34, rf=.445, rr=.73, bw=.81, ws_curve=.05, rear_curve=.0, roof_drop=.0, side_glass_end=.08, pil=.70, nose_top=.60, hood_f=.62, hood_u=.03, cowl=.655, belt_r=.66, deck=.665, tail_top=.655, nose_round=.04, tail_round=.03, nose_pinch=.03, tail_pinch=.02, sill=.17, tire_w=.19), [WINE, BEIGE, NAVY, WHITE, YELLOW])

# ---------------------------------------------------------------- Abu Dhabi
TRAFFIC["nissan_patrol_2004"] = (car("suv", (5.05, 1.94, 1.855, 2.97, .83, .80), "spoke5",
    hl(.56, .94, .60, .82, 0, .02, rim="chrome") + gr(.96, .58, .84, bars=2, r=.12, taper=.05) + low(1.1, .28, .14) + tl(.84, .97, .32, .66, amber="top", white="low", wrap=.02) + back(dark=1.7),
    rho=.35, tumble=.14, ws=.325, rf=.42, rr=.935, bw=.98, rear_end=.92, ws_curve=.1, nose_top=.585, hood_f=.61, cowl=.635, belt_r=.64, deck=.64, tail_top=.62, side_glass_end=.88, pillars=[(.72, .013, "paint")], nose_round=.07, nose_pinch=.05, tire_w=.27, flare=.025, dark_rocker=True, extras=["roof_rails", "running_boards", "spare"]), [WHITE, SAND, SILVER, BLACK])
TRAFFIC["toyota_camry_2002"] = (car("sedan", (4.805, 1.795, 1.49, 2.72, .97, .65), "spoke7",
    hl(.40, .94, .60, .84, .02, .08) + gr(.70, .62, .80, bars=2, taper=.18) + low(1.0, .27, .14) + tl(.62, .95, .56, .90, .0, .06) + back(chrome=.76),
    rho=.65, tumble=.31, ws=.31, rf=.45, rr=.715, bw=.85, ws_curve=.35, rear_curve=.12, roof_drop=.03, side_glass_end=.25, nose_top=.55, hood_f=.60, cowl=.655, belt_r=.69, deck=.73, tail_top=.70, nose_round=.13, tail_round=.08, nose_pinch=.11, tail_pinch=.06, tire_w=.20), [WHITE, SILVER, GOLD, GREY])
TRAFFIC["lexus_es_2012"] = (car("sedan", (4.855, 1.82, 1.45, 2.775, .98, .67), "spoke10",
    hl(.36, .95, .62, .82, .07, .12, amber=None) + gr(.60, .56, .82, bars=4, taper=.28) + low(1.1, .27, .14) + tl(.48, .95, .60, .84, .05, .10, amber=None) + back(chrome=.80),
    rho=.80, tumble=.35, ws=.305, rf=.46, rr=.70, bw=.86, ws_curve=.45, rear_curve=.25, roof_drop=.045, side_glass_end=.38, nose_top=.55, hood_f=.61, cowl=.665, belt_r=.70, deck=.755, tail_top=.73, nose_round=.15, tail_round=.10, nose_pinch=.13, tail_pinch=.07, frame_tag="chrome", tire_w=.22, extras=[("exhaust", 1, .34, .07, .028)]), [WHITE, BLACK, SILVER, BEIGE])
TRAFFIC["bmw_5_series_2008"] = (car("sedan", (4.854, 1.846, 1.468, 2.888, .84, .68), "spoke10",
    hl(.40, .95, .62, .82, .07, .06, amber="out") + kidneys(.24, .58, .80) + low(1.2, .26, .16) + tl(.46, .95, .62, .86, .03, .12, white="in", amber=None) + back(),
    rho=.60, tumble=.33, ws=.335, rf=.475, rr=.71, bw=.85, ws_curve=.35, rear_curve=.18, roof_drop=.035, side_glass_end=.28, nose_top=.54, hood_f=.605, cowl=.665, belt_r=.70, deck=.755, tail_top=.735, hood_ridge=.02, nose_round=.12, tail_round=.08, nose_pinch=.10, tail_pinch=.06, tire_w=.24, frame_tag="chrome", extras=[("exhaust", 1, .34, .06, .026)]), [BLACK, SILVER, WHITE, NAVY, GREY])
TRAFFIC["toyota_land_cruiser_2009"] = (car("suv", (4.95, 1.97, 1.905, 2.85, .90, .80), "spoke5",
    hl(.52, .95, .60, .84, .02, .02, rim="chrome", amber="out") + gr(.92, .60, .85, bars=3, r=.2, bar="col:c4c8cc") + low(1.2, .27, .16) + tl(.70, .96, .58, .84, amber=None, white="in") + back(chrome=.72, dark=1.6),
    rho=.50, tumble=.19, ws=.32, rf=.43, rr=.92, bw=.975, rear_end=.87, ws_curve=.2, nose_top=.585, hood_f=.625, cowl=.645, belt_r=.655, deck=.655, tail_top=.64, side_glass_end=.85, pillars=[(.72, .013, "trim")], nose_round=.10, nose_pinch=.07, tire_w=.27, flare=.022, extras=["roof_rails", "running_boards", ("exhaust", 1, .36, .06, .022)]), [WHITE, BLACK, SILVER, SAND])

# ---------------------------------------------------------------- Split
TRAFFIC["vw_passat_2002"] = (car("sedan", (4.70, 1.746, 1.46, 2.70, .93, .63), "multi",
    hl(.40, .94, .59, .82, .01, .03, rim="chrome") + gr(.68, .60, .81, bars=2) + [F("chrome", ellipse(0, .705, .13, .17, 14), 5)] + low(1.2, .26, .14, line=.42) + tl(.60, .95, .52, .84, white="in", amber="top") + back(.40),
    rho=.75, tumble=.32, ws=.315, rf=.47, rr=.70, bw=.865, ws_curve=.45, rear_curve=.28, roof_drop=.055, side_glass_end=.42, pil=.705, nose_top=.55, hood_f=.60, cowl=.655, belt_r=.69, deck=.725, tail_top=.69, nose_round=.12, tail_round=.09, nose_pinch=.10, tail_pinch=.06, tire_w=.20), [SILVER, NAVY, GREEN, BLACK, WINE])
TRAFFIC["vw_golf_1997"] = (car("hatch", (4.02, 1.71, 1.425, 2.475, .84, .60), "multi",
    [F("trim", rrect(0, .70, 1.80, .26, .3), 1)] + rounds((.70,), .70, .24) + rounds((.48,), .70, .19) + gr(.66, .61, .79, None, bars=2, bar="col:4a4d50") + [F("chrome", ellipse(0, .70, .12, .16, 12), 5), F("lit:e0861c", rrect(.76, .43, .26, .07, .3), 2)] + low(1.0, .26, .12, None, .33) + tl(.68, .95, .46, .76, amber="top", white="low") + back(.34),
    rho=.55, tumble=.26, ws=.33, rf=.46, rr=.84, bw=.955, rear_end=.76, roof_drop=.03, side_glass_end=.62, bpillar=.585, pillars=[(.80, .035, "paint")], nose_top=.57, hood_f=.62, cowl=.66, belt_r=.67, deck=.67, tail_top=.63, nose_round=.10, tail_round=.06, nose_pinch=.08, tail_pinch=.05, tire_w=.19), [RED, WHITE, GREEN, NAVY, SILVER])
TRAFFIC["audi_a4_1998"] = (car("sedan", (4.48, 1.73, 1.415, 2.617, .92, .63), "spoke5",
    hl(.42, .94, .60, .81, .01, .03) + gr(.60, .60, .80, bars=3, taper=.14, bar="col:3a3d40") + low(1.2, .26, .14, line=.41) + tl(.58, .95, .55, .82, amber="top", white="in") + back(.39),
    rho=.60, tumble=.31, ws=.325, rf=.465, rr=.705, bw=.855, ws_curve=.38, rear_curve=.20, roof_drop=.04, side_glass_end=.32, nose_top=.55, hood_f=.60, cowl=.655, belt_r=.68, deck=.71, tail_top=.68, nose_round=.11, tail_round=.07, nose_pinch=.10, tail_pinch=.05, tire_w=.21), [SILVER, BLUE, BLACK, GREEN, RED])
TRAFFIC["bmw_5_touring_2001"] = (car("wagon", (4.805, 1.80, 1.44, 2.83, .84, .65), "spoke7",
    hl(.40, .94, .60, .80, .0, .03, amber="out") + kidneys(.24, .58, .81) + low(1.2, .26, .14, line=.41) + tl(.64, .95, .48, .78, amber="top", white="in") + back(.39),
    pillars=[(.72, .012, "trim")], nose_top=.53, hood_f=.59, cowl=.645, belt_r=.67, deck=.67, tail_top=.64, ws=.335, rf=.465, rr=.90, bw=.97, rear_end=.84, rho=.60, tumble=.28, nose_round=.11, nose_pinch=.09, tire_w=.22, extras=["roof_rails", ("exhaust", 1, .34, .06, .024)]), [SILVER, NAVY, GREEN, BLACK, GOLD])
TRAFFIC["mercedes_e_class_1997"] = (car("sedan", (4.795, 1.80, 1.44, 2.833, .87, .65), "spoke7",
    rounds((.52,), .66, .20, "col:b9bcc0") + rounds((.76,), .68, .27, "col:b9bcc0") + gr(.42, .54, .84, bars=3, r=.35, taper=.10, bar="col:a9adb1") + low(1.2, .25, .12, line=.40) + tl(.56, .95, .54, .84, .02, .06, amber="top", white="in") + back(.38),
    rho=.80, tumble=.33, ws=.325, rf=.465, rr=.70, bw=.85, ws_curve=.40, rear_curve=.20, roof_drop=.04, side_glass_end=.30, nose_top=.54, hood_f=.60, cowl=.655, belt_r=.685, deck=.715, tail_top=.67, hood_ridge=.015, nose_round=.15, tail_round=.10, nose_pinch=.12, tail_pinch=.08, tire_w=.21, frame_tag="chrome"), [SILVER, BLACK, WHITE, NAVY, GREEN])

# ---------------------------------------------------------------- New York
TRAFFIC["ford_fusion_2008"] = (car("sedan", (4.83, 1.83, 1.42, 2.73, .97, .66), "spoke7",
    hl(.46, .95, .60, .84, .02, .02, rim="chrome", amber="out") + gr(.82, .58, .83, "trim", bars=3, bar="chrome", taper=.12) + low(1.2, .26, .14) + tl(.64, .95, .56, .90, .0, .10, amber=None, white="in") + back(chrome=.76),
    rho=.45, tumble=.31, ws=.32, rf=.46, rr=.705, bw=.85, ws_curve=.32, rear_curve=.12, roof_drop=.03, side_glass_end=.24, nose_top=.58, hood_f=.625, cowl=.67, belt_r=.70, deck=.745, tail_top=.72, nose_round=.11, tail_round=.06, nose_pinch=.10, tail_pinch=.04, tire_w=.21), [GREY, SILVER, RED, WHITE, BLACK])
TRAFFIC["ford_crown_victoria_2002"] = (car("box_sedan", (5.385, 1.99, 1.48, 2.913, 1.06, .71), "dish",
    [F("chrome", [(.40, .57), (.93, .59), (.96, .70), (.92, .83), (.42, .84)], 1), F("headlight", [(.42, .59), (.92, .61), (.94, .70), (.905, .81), (.44, .82)], 2), F("lit:ffffff", rrect(.60, .705, .28, .15, .4), 3), F("lit:e0861c", rrect(.88, .705, .055, .14, .3), 3)] + gr(.67, .59, .81, bars=3, r=.22, bar="col:9a9da0") + low(.90, .21, .11, None, .40) +
    [R("taillight", rrect(.70, .70, .50, .24, .15), 1), R("lit:ff5a4a", rrect(.80, .70, .24, .09, .2), 2), R("lit:ffffff", rrect(.52, .70, .10, .16, .2), 2)] + back(.40, 1.4),
    rho=.45, tumble=.25, ws=.335, rf=.445, rr=.70, bw=.795, ws_curve=.18, rear_curve=.02, roof_drop=.02, side_glass_end=.10, pil=.672, nose_top=.57, hood_f=.62, hood_u=.05, cowl=.66, belt_r=.68, deck=.72, tail_top=.69, nose_round=.10, tail_round=.06, nose_pinch=.08, tail_pinch=.04, sill=.14, frame_tag="chrome", tire_w=.23), [YELLOW, YELLOW, YELLOW, WHITE, NAVY])
TRAFFIC["chevrolet_silverado_2001"] = (car("pickup", (5.65, 1.99, 1.80, 3.30, .97, .76), "spoke5",
    [F("trim", rrect(0, .69, 1.84, .36, .12), 1)] + hl(.56, .93, .70, .85, 0, 0, bulbs=1, rim="chrome", amber=None) + [F("headlight", rrect(.745, .59, .34, .10, .2), 2), F("lit:e0861c", rrect(.86, .59, .10, .08, .2), 3)] + gr(.98, .54, .85, bars=0) + [F("chrome", rrect(0, .695, 1.02, .07, .15), 5)] + [F("chrome", rrect(0, .32, 1.92, .16, .2), 1), F("trim", rrect(0, .15, 1.5, .10, .3), 1)] + tl(.84, .97, .46, .92, amber=None, white="low", wrap=.02) + [R("chrome", rrect(0, .26, 1.90, .15, .2), 1)],
    ws=.285, rf=.355, rr=.535, bw=.565, bed=(.60, .985), bed_depth=.20, nose_top=.56, hood_f=.61, cowl=.64, belt_r=.64, deck=.64, tail_top=.64, sill=.19, nose_bot=.20, tail_bot=.26, rho=.35, tumble=.17, bpillar=.47, doors=2, tire_w=.25, nose_round=.06, nose_pinch=.05), [RED, WHITE, SILVER, BLACK, NAVY])
TRAFFIC["lexus_ls_2004"] = (car("lux", (5.01, 1.83, 1.49, 2.925, .94, .67), "spoke10",
    hl(.40, .94, .62, .83, .02, .06, rim="chrome", amber="out") + gr(.56, .56, .83, bars=5, r=.25) + low(1.1, .25, .13) + tl(.54, .95, .58, .86, .0, .06, amber="top", white="in") + back(chrome=.82) + [P("chrome", .33, .69, (.10, .13), (.10, .13))],
    rho=.70, tumble=.30, ws=.32, rf=.455, rr=.715, bw=.86, ws_curve=.35, rear_curve=.14, roof_drop=.03, side_glass_end=.22, nose_top=.565, hood_f=.61, cowl=.665, belt_r=.69, deck=.73, tail_top=.70, nose_round=.12, tail_round=.08, nose_pinch=.10, tail_pinch=.06, frame_tag="chrome", tire_w=.22, extras=[("exhaust", 1, .34, .07, .028)]), [BLACK, SILVER, WHITE, NAVY])
TRAFFIC["acura_tl_2009"] = (car("sedan", (4.96, 1.88, 1.45, 2.775, 1.02, .68), "y5",
    hl(.44, .95, .64, .82, .06, .02, amber=None) + [F("chrome", [(-.36, .56), (0, .50), (.36, .56), (.42, .84), (-.42, .84)], 2), F("grille", [(-.24, .56), (0, .52), (.24, .56), (.27, .68), (-.27, .68)], 3)] + low(1.3, .25, .15) + tl(.56, .95, .62, .86, .04, .16, amber=None, white="in") + back(),
    rho=.40, tumble=.34, ws=.32, rf=.465, rr=.70, bw=.86, ws_curve=.38, rear_curve=.20, roof_drop=.04, side_glass_end=.32, nose_top=.565, hood_f=.62, cowl=.67, belt_r=.71, deck=.765, tail_top=.745, flare=.015, nose_round=.14, tail_round=.08, nose_pinch=.13, tail_pinch=.06, frame_tag="chrome", tire_w=.23, extras=[("exhaust", 2, .34, .07, .026)]), [GREY, BLACK, WHITE, WINE, SILVER])

# ---------------------------------------------------------------- Las Vegas
TRAFFIC["mercedes_sl_1996"] = (car("roadster", (4.50, 1.81, 1.30, 2.515, .87, .64), "spoke7",
    hl(.50, .94, .62, .84, 0, .02, amber="out") + gr(.76, .60, .83, bars=2, r=.2, bar="col:a9adb1") + [F("chrome", ellipse(0, .715, .17, .21, 16), 5), F("grille", ellipse(0, .715, .12, .15, 14), 6), F("chrome", rrect(0, .715, .02, .15, .1), 7)] + low(1.2, .25, .14, line=.41) + tl(.52, .95, .56, .84, amber="out", white="in") + back(.39),
    nose_top=.52, hood_f=.605, cowl=.68, belt_r=.71, deck=.71, tail_top=.67, ws=.40, cockpit=(.47, .69), drive="L", rho=.55, nose_round=.11, tail_round=.07, nose_pinch=.10, tail_pinch=.05, tire_w=.23), [BLACK, SILVER, RED, WHITE, NAVY])
TRAFFIC["lexus_sc_2003"] = (car("roadster", (4.515, 1.825, 1.35, 2.62, .83, .66), "spoke10",
    [F("trim", ellipse(.68, .70, .46, .26, 18, 8), 1), F("headlight", ellipse(.68, .70, .42, .22, 18, 8), 2), F("lit:ffffff", ellipse(.60, .69, .13, .15, 12), 3), F("lit:ffffff", ellipse(.77, .71, .11, .13, 12), 3)] + gr(.50, .56, .74, bars=2, taper=.3) + low(1.0, .26, .15) + [R("trim", ellipse(.72, .70, .46, .28, 18), 1), R("taillight", ellipse(.72, .70, .42, .24, 18), 2), R("lit:ffffff", ellipse(.62, .70, .10, .10, 12), 3), R("lit:ff5a4a", ellipse(.80, .70, .13, .13, 12), 3)] + back(),
    nose_top=.50, hood_f=.60, cowl=.68, belt_r=.72, deck=.73, tail_top=.67, ws=.36, cockpit=(.43, .70), drive="L", rho=1.0, nose_round=.20, tail_round=.16, nose_pinch=.18, tail_pinch=.14, tire_w=.24, extras=[("exhaust", 1, .34, .07, .028)]), [SILVER, BLACK, GOLD, WINE, WHITE])
TRAFFIC["lincoln_continental_1997"] = (car("lux", (5.24, 1.87, 1.42, 2.77, 1.10, .66), "multi",
    hl(.42, .93, .62, .80, -.01, .08, rim="chrome", amber="out") + gr(.52, .54, .81, vert=6, r=.5) + low(1.0, .25, .11, line=.41) + tl(.42, .94, .60, .82, .0, .05, amber=None, white="in", strip="taillight") + back(.39, chrome=.86),
    rho=.80, tumble=.33, ws=.33, rf=.465, rr=.69, bw=.825, ws_curve=.38, rear_curve=.12, roof_drop=.035, side_glass_end=.20, pil=.67, nose_top=.525, hood_f=.585, cowl=.65, belt_r=.68, deck=.71, tail_top=.665, nose_round=.15, tail_round=.12, nose_pinch=.12, tail_pinch=.09, frame_tag="chrome", tire_w=.21), [WHITE, BEIGE, BLACK, GREEN, SILVER])
TRAFFIC["jaguar_x_type_2002"] = (car("sedan", (4.67, 1.79, 1.39, 2.71, .87, .64), "spoke10",
    [F("col:b9bcc0", ellipse(.52, .67, .17, .23, 18), 1)] + rounds((.52,), .67, .17, "headlight") + [F("col:b9bcc0", ellipse(.77, .70, .22, .30, 18), 1)] + rounds((.77,), .70, .23, "headlight") + gr(.52, .54, .80, r=.7, bars=1, vert=5, bar="col:a9adb1") + low(1.1, .25, .12, line=.40) + tl(.68, .95, .50, .84, .02, .14, amber="top", white="in") + back(.38, chrome=.78),
    rho=.85, tumble=.34, ws=.335, rf=.475, rr=.70, bw=.85, ws_curve=.38, rear_curve=.20, roof_drop=.045, side_glass_end=.30, nose_top=.52, hood_f=.59, cowl=.655, belt_r=.685, deck=.71, tail_top=.655, hood_ridge=.025, nose_round=.15, tail_round=.11, nose_pinch=.13, tail_pinch=.09, frame_tag="chrome", tire_w=.21), [GREEN, SILVER, BLACK, NAVY, WINE])
TRAFFIC["cadillac_deville_1999"] = (car("lux", (5.33, 1.945, 1.43, 2.89, 1.13, .68), "multi",
    hl(.48, .94, .62, .82, 0, .02, bulbs=2, rim="chrome", amber="out") + gr(.78, .57, .82, bars=3, vert=6, r=.12, bar="col:b5b9bd") + low(.9, .24, .10, line=.41) + tl(.85, .97, .36, .96, amber=None, white="low", wrap=.03) + back(.36, chrome=.72) + [P("chrome", .33, .68, (.10, .14), (.10, .14))],
    rho=.55, tumble=.30, ws=.335, rf=.465, rr=.685, bw=.815, ws_curve=.25, rear_curve=.04, roof_drop=.025, side_glass_end=.12, pil=.665, nose_top=.555, hood_f=.61, cowl=.66, belt_r=.68, deck=.71, tail_top=.68, nose_round=.10, tail_round=.07, nose_pinch=.08, tail_pinch=.05, frame_tag="chrome", tire_w=.21), [WHITE, WINE, BLACK, GOLD, SKY])

# ---------------------------------------------------------------- Miami (with the DeVille)
TRAFFIC["porsche_boxster_1996"] = (car("roadster", (4.315, 1.78, 1.29, 2.415, .89, .63), "y5",
    [F("trim", ellipse(.70, .70, .44, .36, 18, -10), 1), F("headlight", ellipse(.70, .70, .40, .32, 18, -10), 2), F("lit:ffffff", ellipse(.66, .74, .17, .18, 14), 3), F("lit:e0861c", ellipse(.77, .60, .20, .10, 12), 3)] + low(.70, .26, .16, None) + [F("grille", rrect(.68, .27, .34, .14, .5), 1)] + [R("trim", ellipse(.74, .70, .42, .26, 18, 8), 1), R("taillight", ellipse(.74, .70, .38, .22, 18, 8), 2), R("lit:e0861c", ellipse(.84, .72, .12, .13, 12), 3), R("lit:ffffff", ellipse(.62, .68, .09, .10, 12), 3)] + back(dark=1.1),
    nose_top=.44, hood_f=.54, cowl=.66, belt_r=.72, deck=.73, tail_top=.64, ws=.35, cockpit=(.42, .62), drive="L", rho=1.0, fender=.03, nose_round=.20, tail_round=.17, nose_pinch=.18, tail_pinch=.15, tire_w=.25, extras=[("exhaust", 1, .04, .06, .045)]), [YELLOW, SILVER, RED, BLUE, BLACK])
TRAFFIC["mercedes_slk_2001"] = (car("roadster", (4.01, 1.715, 1.285, 2.40, .80, .61), "spoke7",
    hl(.46, .94, .60, .83, .02, .10, amber="out") + gr(.66, .58, .80, bars=2, taper=.12, bar="col:a9adb1") + [F("chrome", ellipse(0, .69, .16, .20, 16), 5), F("grille", ellipse(0, .69, .11, .14, 14), 6)] + low(1.1, .25, .15) + tl(.62, .95, .50, .86, .0, .12, amber="top", white="in") + back(),
    nose_top=.53, hood_f=.62, cowl=.69, belt_r=.73, deck=.75, tail_top=.71, ws=.39, cockpit=(.46, .69), drive="L", rho=.65, hood_ridge=.02, nose_round=.13, tail_round=.08, nose_pinch=.12, tail_pinch=.05, tire_w=.23), [SILVER, YELLOW, RED, BLACK, BLUE])
TRAFFIC["ford_ranger_1998"] = (car("pickup", (4.76, 1.76, 1.65, 2.83, .82, .70), "spoke5",
    hl(.56, .94, .60, .82, 0, .02, bulbs=1, rim="chrome", amber="out") + gr(.94, .57, .83, bars=1, taper=.06, bar="col:c4c8cc") + [F("chrome", rrect(0, .32, 1.90, .15, .2), 1), F("trim", rrect(0, .16, 1.4, .10, .3), 1)] + tl(.83, .97, .42, .84, amber=None, white="low", wrap=.02) + [R("chrome", rrect(0, .27, 1.86, .14, .2), 1)],
    ws=.305, rf=.385, rr=.525, bw=.555, bed=(.59, .985), bed_depth=.20, nose_top=.57, hood_f=.615, cowl=.65, belt_r=.65, deck=.65, tail_top=.65, sill=.19, nose_bot=.20, tail_bot=.27, rho=.45, tumble=.18, bpillar=.0, tire_w=.23, nose_round=.08, nose_pinch=.07), [RED, GREEN, WHITE, BLACK, SKY])
TRAFFIC["toyota_pickup_1991"] = (car("pickup", (4.43, 1.69, 1.55, 2.62, .77, .67), "dish",
    [F("trim", rrect(0, .70, 1.84, .30, .1), 1)] + hl(.56, .82, .60, .80, 0, 0, bulbs=1, rim="chrome", amber=None) + [F("lit:e0861c", rrect(.885, .70, .09, .20, .2), 2)] + gr(.96, .60, .80, "chrome", bars=2, bar="col:55595d", r=.1) + [F("col:2a2b2e", rrect(0, .32, 1.92, .16, .2), 1)] + tl(.84, .97, .42, .78, amber="top", white="low", wrap=.02) + [R("col:2a2b2e", rrect(0, .27, 1.88, .13, .2), 1), P("col:e08a2c", .31, .65, (.38, .43), (.38, .43)), P("col:b8461f", .31, .65, (.32, .37), (.32, .37))],
    ws=.315, rf=.395, rr=.52, bw=.55, bed=(.585, .985), bed_depth=.20, nose_top=.58, hood_f=.61, cowl=.64, belt_r=.64, deck=.64, tail_top=.64, sill=.19, nose_bot=.20, tail_bot=.27, rho=.20, tumble=.17, tire_w=.22, nose_round=.04, nose_pinch=.03, ws_curve=.12), [WHITE, SAND, SILVER, GREY])

# ---------------------------------------------------------------- Paris
TRAFFIC["peugeot_306_2002"] = (car("hatch", (4.03, 1.69, 1.38, 2.58, .79, .60), "spoke7",
    hl(.38, .94, .61, .79, .04, .10, amber="out") + gr(.46, .63, .73, None) + low(1.1, .28, .17) + tl(.66, .95, .50, .78, .02, .06, amber="top", white="in") + back(dark=1.2),
    rho=.70, tumble=.30, ws=.325, rf=.47, rr=.82, bw=.95, rear_end=.77, roof_drop=.045, side_glass_end=.62, bpillar=.585, pillars=[(.79, .03, "paint")], nose_top=.52, hood_f=.59, cowl=.655, belt_r=.685, deck=.685, tail_top=.65, nose_round=.14, tail_round=.08, nose_pinch=.13, tail_pinch=.07, tire_w=.19), [BLUE, SILVER, RED, GREEN, WHITE])
TRAFFIC["renault_clio_1998"] = (car("hatch", (3.77, 1.64, 1.417, 2.472, .75, .58), "spoke5",
    [F("trim", ellipse(.68, .69, .50, .30, 18, 12), 1), F("headlight", ellipse(.68, .69, .46, .26, 18, 12), 2), F("lit:ffffff", ellipse(.62, .68, .16, .17, 14), 3), F("lit:e0861c", ellipse(.82, .73, .11, .13, 12), 3)] + [F("grille", rrect(.20, .66, .26, .09, .6), 2), F("chrome", [(0, .57), (.07, .68), (0, .79), (-.07, .68)], 4)] + low(1.0, .27, .15) + tl(.76, .96, .44, .78, amber="top", white="low") + back(),
    rho=.95, tumble=.30, ws=.29, rf=.45, rr=.80, bw=.95, rear_end=.75, roof_drop=.05, side_glass_end=.55, bpillar=.60, doors=2, pillars=[(.80, .05, "paint")], nose_top=.52, hood_f=.60, cowl=.665, belt_r=.70, deck=.70, tail_top=.645, nose_round=.19, tail_round=.12, nose_pinch=.18, tail_pinch=.11, tire_w=.18), [YELLOW, SILVER, BLUE, RED, GREEN])
TRAFFIC["renault_9_1982"] = (car("box_sedan", (4.06, 1.65, 1.40, 2.477, .80, .56), "dish",
    [F("trim", rrect(0, .70, 1.84, .28, .1), 1)] + hl(.50, .84, .60, .80, 0, 0, bulbs=1, amber=None, rim="chrome") + [F("lit:e0861c", rrect(.90, .70, .08, .20, .2), 2)] + gr(.88, .60, .80, None, bars=3, bar="col:55595d", r=.1) + [F("chrome", [(0, .60), (.05, .70), (0, .80), (-.05, .70)], 5), F("col:2a2b2e", rrect(0, .30, 1.96, .22, .2), 1)] + tl(.56, .95, .56, .84, amber="out", white="in", wrap=.025) + [R("col:2a2b2e", rrect(0, .30, 1.96, .22, .2), 1), P("trim", .325, .68, (.24, .29), (.24, .29))],
    rho=.15, tumble=.24, ws=.335, rf=.455, rr=.73, bw=.825, ws_curve=.10, rear_curve=.0, roof_drop=.01, side_glass_end=.10, pil=.70, nose_top=.595, hood_f=.62, hood_u=.03, cowl=.655, belt_r=.665, deck=.68, tail_top=.665, nose_round=.05, tail_round=.03, nose_pinch=.04, tail_pinch=.02, sill=.17, tire_w=.16), [BEIGE, RED, SKY, WHITE, BROWN])
TRAFFIC["peugeot_607_2003"] = (car("sedan", (4.87, 1.83, 1.46, 2.80, .98, .66), "spoke10",
    hl(.34, .95, .64, .79, .09, .10, amber="out") + gr(.54, .62, .74, "trim", bars=1) + low(1.3, .28, .18) + tl(.50, .95, .60, .84, .05, .14, amber="top", white="in") + back(dark=1.2),
    rho=.80, tumble=.34, ws=.315, rf=.47, rr=.70, bw=.86, ws_curve=.45, rear_curve=.28, roof_drop=.05, side_glass_end=.40, pil=.71, nose_top=.50, hood_f=.59, cowl=.66, belt_r=.695, deck=.735, tail_top=.70, nose_round=.16, tail_round=.10, nose_pinch=.15, tail_pinch=.08, tire_w=.22, frame_tag="chrome", extras=[("exhaust", 1, .34, .06, .026)]), [BLACK, SILVER, NAVY, GREY])
TRAFFIC["toyota_yaris_2006"] = (car("hatch", (3.75, 1.695, 1.53, 2.46, .77, .60), "spoke7",
    hl(.46, .95, .62, .86, .06, .12, amber="out") + gr(.54, .66, .78, "trim", bars=1, taper=.25) + low(1.0, .29, .20) + tl(.78, .96, .48, .84, amber="mid", white="low") + back(),
    rho=.85, tumble=.27, ws=.25, rf=.43, rr=.84, bw=.96, rear_end=.76, roof_drop=.04, side_glass_end=.55, ws_curve=.40, bpillar=.565, pillars=[(.80, .035, "paint")], nose_top=.53, hood_f=.60, cowl=.65, belt_r=.68, deck=.68, tail_top=.64, nose_round=.18, tail_round=.10, nose_pinch=.16, tail_pinch=.09, tire_w=.19), [SILVER, RED, SKY, BLACK, LIME])

# ---------------------------------------------------------------- USA Speedway: five stock cars, stuck-on lamps and grilles, made-up numbers and colours
def stock(face, tail, stripe, number, colours, **ov):
    d = dict(sill=.095, nose_bot=.09, tail_bot=.16, nose_top=.45, hood_f=.56, hood_u=.06, cowl=.65, belt_r=.69, deck=.745, tail_top=.735, ws=.335, rf=.475, rr=.675, bw=.86, ws_curve=.35, rear_curve=.15, roof_drop=.04, rho=.65, tumble=.40,
             side_glass_end=.35, bpillar=None, nose_round=.15, tail_round=.05, nose_pinch=.13, tail_pinch=.02, flare=.02, wing=None, lower_tag="col:" + stripe, handle_tag="paint", extras=["ducktail", "side_exhaust"], pil=None, number=number)
    d.update(ov)
    s = "col:" + stripe
    return (car("coupe", (5.10, 1.88, 1.30, 2.794, 1.05, .71), "race", face + [F("grille", rrect(0, .20, 1.0, .16, .3), 1), F(s, rrect(0, .055, 1.9, .09, .2), 1)] + tail + [R("trim", rrect(0, .20, 1.7, .16, .3), 1), P(s, .10, .33, (.80, 1.0), (.90, 1.0))], tire_w=.29, **d), colours)
TRAFFIC["nascar_monte_carlo_2005"] = stock(hl(.48, .94, .62, .82, .03, .14, amber=None) + gr(.60, .60, .72, None, bars=1), tl(.66, .95, .52, .84, .02, .08, amber=None, white=None), "f2f2ee", "46", ["c4161c", "1d4fa8", "161719"])
TRAFFIC["nascar_taurus_1998"] = stock([F("trim", ellipse(.70, .70, .48, .28, 18, 10), 1), F("headlight", ellipse(.70, .70, .44, .24, 18, 10), 2), F("lit:ffffff", ellipse(.66, .70, .18, .16, 12), 3), F("grille", ellipse(0, .68, .46, .18, 18), 2)], [R("trim", ellipse(.70, .66, .44, .30, 18), 1), R("taillight", ellipse(.70, .66, .40, .26, 18), 2)], "e8b21a", "73", ["1c3f94", "1d6b3c", "7a1530"], rho=.85, nose_round=.19, nose_pinch=.17)
TRAFFIC["nascar_intrepid_2000"] = stock(hl(.44, .94, .62, .78, .05, .12, amber=None) + [F("grille", rrect(.15, .73, .24, .09, .2), 2), F("grille", rrect(.13, .61, .20, .09, .2), 2)], tl(.44, .95, .60, .82, .02, .05, amber=None, white=None, strip="col:5c0d10"), "d0d3d6", "58", ["d2601a", "a3181d", "20262e"], cowl=.64, hood_f=.545)
TRAFFIC["nascar_fusion_2007"] = stock(hl(.50, .95, .62, .84, .02, .02, amber=None) + gr(.84, .60, .80, "trim", bars=3, bar="chrome", taper=.10), tl(.68, .95, .54, .86, 0, .08, amber=None, white=None), "14161a", "31", ["e6b81c", "eceae4", "2f8fd0"], rho=.50)
TRAFFIC["nascar_camry_1996"] = stock(hl(.46, .94, .61, .81, 0, .04, amber=None) + gr(.62, .63, .79, None, bars=2, bar="col:9a9da0"), tl(.54, .95, .56, .82, 0, .02, amber=None, white=None), "1f9e96", "84", ["eceae4", "e2559a", "5b2d86"])

# ---------------------------------------------------------------- London (with the X-Type)
TRAFFIC["ford_fiesta_2003"] = (car("hatch", (3.92, 1.68, 1.46, 2.486, .78, .60), "spoke5",
    hl(.48, .95, .60, .86, .04, .10, amber="out") + gr(.60, .62, .76, "trim", bars=1, taper=.10) + low(1.1, .28, .16) + tl(.80, .96, .50, .98, amber="mid", white="low") + back(),
    rho=.60, tumble=.26, ws=.285, rf=.44, rr=.85, bw=.96, rear_end=.77, roof_drop=.035, side_glass_end=.55, ws_curve=.32, bpillar=.575, pillars=[(.80, .035, "paint")], nose_top=.55, hood_f=.61, cowl=.655, belt_r=.68, deck=.68, tail_top=.65, nose_round=.14, tail_round=.07, nose_pinch=.12, tail_pinch=.06, tire_w=.19), [SILVER, BLUE, RED, BLACK, GREEN])
TRAFFIC["rover_75_2001"] = (car("lux", (4.747, 1.778, 1.424, 2.746, .90, .64), "multi",
    rounds((.52,), .66, .20) + rounds((.76,), .68, .24) + gr(.50, .54, .82, vert=5, r=.5, bar="col:b5b9bd") + low(1.1, .24, .12, line=.40) + [F("chrome", rrect(0, .43, 1.86, .02, .3), 1)] + tl(.64, .95, .52, .80, .02, .06, amber="top", white="in") + [R("chrome", rrect(0, .82, .70, .035, .3), 2), P("chrome", .325, .68, (.44, .46), (.44, .46))] + back(.39),
    rho=.85, tumble=.32, ws=.325, rf=.465, rr=.70, bw=.85, ws_curve=.38, rear_curve=.20, roof_drop=.045, side_glass_end=.30, nose_top=.53, hood_f=.60, cowl=.66, belt_r=.685, deck=.71, tail_top=.655, nose_round=.14, tail_round=.12, nose_pinch=.12, tail_pinch=.09, frame_tag="chrome", tire_w=.20), [GREEN, WINE, SILVER, NAVY, GOLD])
TRAFFIC["ford_mondeo_2001"] = (car("sedan", (4.73, 1.81, 1.43, 2.754, .94, .64), "spoke7",
    hl(.42, .95, .60, .85, .03, .10, amber="out") + gr(.56, .62, .77, "chrome", bars=1, taper=.12) + low(1.2, .27, .16) + tl(.70, .96, .46, .92, amber="mid", white="low") + back(chrome=.76),
    rho=.50, tumble=.32, ws=.315, rf=.465, rr=.71, bw=.865, ws_curve=.38, rear_curve=.20, roof_drop=.04, side_glass_end=.32, pil=.705, nose_top=.56, hood_f=.61, cowl=.66, belt_r=.695, deck=.735, tail_top=.71, nose_round=.12, tail_round=.07, nose_pinch=.10, tail_pinch=.05, tire_w=.21), [BLUE, SILVER, BLACK, RED, GREEN])
TRAFFIC["toyota_avensis_2005"] = (car("sedan", (4.63, 1.76, 1.48, 2.70, .93, .64), "spoke5",
    hl(.42, .95, .60, .87, .04, .12, amber="out") + gr(.54, .62, .79, "chrome", bars=2, taper=.20) + low(1.0, .27, .15) + tl(.72, .96, .50, .94, amber="mid", white="low") + back(chrome=.78),
    rho=.70, tumble=.31, ws=.30, rf=.455, rr=.715, bw=.86, ws_curve=.40, rear_curve=.16, roof_drop=.035, side_glass_end=.28, nose_top=.57, hood_f=.62, cowl=.665, belt_r=.70, deck=.75, tail_top=.72, nose_round=.14, tail_round=.08, nose_pinch=.12, tail_pinch=.06, tire_w=.20), [SILVER, GREY, NAVY, WHITE, WINE])
TRAFFIC["audi_a6_1997"] = (car("sedan", (4.80, 1.81, 1.45, 2.76, .96, .65), "spoke10",
    hl(.42, .94, .60, .82, .01, .06, amber="out") + gr(.62, .59, .80, bars=3, taper=.16, bar="col:3a3d40") + low(1.2, .26, .13, line=.41) + tl(.70, .95, .50, .82, .0, .02, amber="top", white="in") + back(.39),
    rho=.75, tumble=.33, ws=.315, rf=.475, rr=.695, bw=.875, ws_curve=.45, rear_curve=.38, roof_drop=.06, side_glass_end=.50, pil=.71, nose_top=.55, hood_f=.605, cowl=.66, belt_r=.69, deck=.72, tail_top=.68, nose_round=.13, tail_round=.12, nose_pinch=.11, tail_pinch=.08, tire_w=.22), [SILVER, GREEN, BLACK, NAVY, RED])

# Which cars drive where (kept in step with track_traffic in Race/main.gd)
TRACKS = {
    "BogotaAirport": ["honda_odyssey_2008", "ford_taurus_2001", "chevrolet_malibu_2004", "lincoln_town_car_2003", "gmc_safari_1996"],
    "Chernobyl": ["lada_2107_1989", "mercedes_230e_1982", "audi_100_avant_1992", "gaz_24_volga_1978", "volvo_240_1985"],
    "AbuDhabi": ["nissan_patrol_2004", "toyota_camry_2002", "lexus_es_2012", "bmw_5_series_2008", "toyota_land_cruiser_2009"],
    "Split": ["vw_passat_2002", "vw_golf_1997", "audi_a4_1998", "bmw_5_touring_2001", "mercedes_e_class_1997"],
    "NewYork": ["ford_fusion_2008", "ford_crown_victoria_2002", "chevrolet_silverado_2001", "lexus_ls_2004", "acura_tl_2009"],
    "LasVegas": ["mercedes_sl_1996", "lexus_sc_2003", "lincoln_continental_1997", "jaguar_x_type_2002", "cadillac_deville_1999"],
    "Miami": ["cadillac_deville_1999", "porsche_boxster_1996", "mercedes_slk_2001", "ford_ranger_1998", "toyota_pickup_1991"],
    "Paris": ["peugeot_306_2002", "renault_clio_1998", "renault_9_1982", "peugeot_607_2003", "toyota_yaris_2006"],
    "USASpeedway": ["nascar_monte_carlo_2005", "nascar_taurus_1998", "nascar_intrepid_2000", "nascar_fusion_2007", "nascar_camry_1996"],
    "London": ["ford_fiesta_2003", "rover_75_2001", "jaguar_x_type_2002", "ford_mondeo_2001", "toyota_avensis_2005", "audi_a6_1997"],
}
