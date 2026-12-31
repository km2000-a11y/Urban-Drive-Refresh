"""The seven songs, written out as patterns. Lengths are in 16th notes, 16 to a bar.

All melodies, riffs, basslines and drum patterns here were written for Urban Drive. The racing
games that inspired them only set the brief for each song: genre, mood and a rough tempo."""
from synth import (Song, acid, bass, brass, chip, chug, comp, crunch, epiano, figure, grit, lead, marimba,
                   organ, pad, piano, pluck, power, rubber, solo, talk)


def span(*sections, step=1):
    """Bars covered by 8-bar sections: span(0, 2) = bars 0-7 and 16-23."""
    return [b for s in sections for b in range(s * 8, s * 8 + 8, step)]


def last(*sections):
    return [s * 8 + 7 for s in sections]


def drops(s, *sections, level=-24):
    """Crash on the first beat of each section and a noise riser over the two bars before it."""
    s.track("fx", level, verb=.4, hp=300)
    for i in sections:
        s.beat("fx", "crash", "X" + "." * 15, [i * 8])
        s.beat("fx", "riser", "o" + "." * 15, [i * 8 - 2])


def four_on_the_grid():
    """Menu. Brief: relaxed, bass-heavy electro-funk for picking a car with friends. D dorian."""
    s = Song(135, 64, swing=.12)
    s.track("kick", -17); s.track("snare", -20, verb=.18); s.track("hats", -29, pan=.15); s.track("perc", -28, pan=-.3, echo=.25)
    s.track("bass", -18, duck=.45); s.track("keys", -23, verb=.3, echo=.12, duck=.2, hp=160); s.track("pad", -28, verb=.4, duck=.35, hp=200)
    s.track("lead", -20.5, echo=.3, verb=.22, hp=250); s.track("bell", -25, pan=.25, echo=.4, verb=.3)
    drops(s, 1, 3, 5, 6, level=-27)

    s.beat("kick", "kick", "X.....x...x..... X..x......x....x", span(1, 2, 3, 5, 6, 7, step=2))
    s.beat("kick", "kick", "X...............", span(0, 4, step=2))
    s.beat("snare", "clap", "....X.......X...", span(1, 2, 3, 5, 6, 7))
    s.beat("snare", "snare", "....x..o.o..x... ....x..o.o..x.oo", span(2, 3, 5, 6, step=2), .7)
    s.beat("snare", "snare", "........x.x.xxXX", last(0, 2, 4), .8)
    s.beat("hats", "hat", "x.oxx.oxx.oxx.ox", span(0, 1, 2, 3, 5, 6, 7))
    s.beat("hats", "open", "..x.......x.....", span(2, 3, 5, 6), .8)
    s.beat("hats", "shaker", "xoxoxoxoxoxoxoxo", span(3, 4, 6), 1.2)
    s.beat("perc", "rim", "...x..x......x.. ......x..x..x...", span(0, 1, 2, 4, 5, 7, step=2))
    s.beat("perc", "cowbell", "..........x..x..", span(3, 6), .7)

    roots_a, roots_b = "D2 D2 G1 G1 A#1 A#1 A1 A1", "G1 C2 F1 A#1 E2 A1 D2 D2"
    groove = "0/2 _/1 0/1 _/2 7/2 10/2 12/2 _/2 10/1 7/1 | 0/2 _/1 0/1 _/2 12/1 10/1 _/2 7/2 0/2 _/2"
    s.play("bass", bass, figure(roots_a, groove), [8, 16, 40, 56])
    s.play("bass", bass, figure(roots_b, "0/3 0/1 _/2 7/2 _/2 0/2 10/2 12/2"), [24, 48])
    s.play("bass", bass, figure(roots_a, "0/14 _/2"), [32], .8)
    chords_a = "F3+A3+C4+E4 F3+A3+C4+E4 F3+A3+B3+E4 F3+A3+B3+E4 F3+A3+C4+D4 F3+A3+C4+D4 G3+A3+C#4+F4 G3+A3+C#4+E4"
    chords_b = "F3+A3+A#3+D4 E3+G3+A#3+D4 E3+A3+C4+G4 F3+A3+D4 G3+A#3+D4+E4 G3+C#4+E4+A4 F3+A3+C4+E4 F3+A3+D4+E4"
    s.play("keys", epiano, comp(chords_a, "x/3 _/3 x/2 _/2 x/3 _/3 | _/2 x/2 _/4 x/2 _/2 x/2 _/2"), [0, 8, 16, 40, 56])
    s.play("keys", epiano, comp(chords_b, "x/6 x/2 _/2 x/4 _/2"), [24, 48])
    s.play("keys", epiano, comp(chords_a, "a/2 b/2 c/2 d/2 c/2 b/2 c/2 d/2"), [32])
    s.play("pad", pad, comp(chords_a, "x/16"), [0, 16, 32, 40]); s.play("pad", pad, comp(chords_b, "x/16"), [24, 48])

    tune = """A4/3 C5/3 D5/2 -/2 E5/2 D5/2 C5/2 | A4/6 -/2 G4/2 A4/2 -/4 | B4/3 D5/3 E5/2 -/2 F5/2 E5/2 D5/2 | B4/8 -/8 |
        D5/3 F5/3 A5/2 -/2 G5/2 F5/2 D5/2 | F5/6 -/2 D5/2 C5/2 -/4 | C#5/3 E5/3 G5/2 -/2 F5/2 E5/2 C#5/2 | A4/4 C#5/4 E5/4 -/4"""
    s.play("lead", pluck, tune, [16]); s.play("lead", lead, tune, [40], .9)
    s.play("lead", talk, """-/4 D4/2 F4/2 D4/2 -/2 A#3/4 | -/4 E4/2 G4/2 E4/2 -/2 C4/4 | -/4 F4/2 A4/2 F4/2 -/2 C4/2 D4/2 | D4/12 -/4 |
        -/4 D4/2 G4/2 D4/2 -/2 A#3/4 | C#4/4 E4/4 G4/4 A4/4 | F4/6 E4/2 D4/8 | -/16""", [24, 48], extra=("oa",))
    s.play("bell", marimba, "-/6 D6/1 A5/1 -/8 | -/10 E6/1 D6/1 A5/2 -/2", [8, 10, 12, 14, 56, 58, 60, 62])
    s.play("bell", marimba, "-/8 A5/2 F5/2 D5/2 C5/2 | -/16", [24, 28, 48, 52])
    s.play("bell", chip, "-/12 D5/1 F5/1 A5/2 | -/16", [40, 44, 50], .7)
    return s


def hot_tarmac():
    """Race. Brief: rubbery, cheeky street funk over a house beat. F minor."""
    s = Song(128, 64, swing=.16)
    s.track("kick", -16); s.track("snare", -19.5, verb=.15); s.track("hats", -28, pan=-.12); s.track("perc", -27, pan=.35, echo=.2)
    s.track("bass", -16.5, duck=.5); s.track("organ", -23, pan=-.2, echo=.18, verb=.2, duck=.3, hp=180)
    s.track("voice", -20, echo=.25, verb=.15, hp=150); s.track("stab", -23, pan=.2, verb=.25, echo=.15); s.track("pad", -29, verb=.4, duck=.5, hp=200)
    drops(s, 1, 2, 4, 6, level=-25)

    s.beat("kick", "kick", "X...X...X...X...", span(1, 2, 3, 5, 6, 7)); s.beat("kick", "kick", "X...X...X...X.x.", span(0))
    s.beat("kick", "boom", "X.........x.....", span(4))
    s.beat("snare", "clap", "....X.......X...", span(1, 2, 3, 4, 5, 6, 7)); s.beat("snare", "crack", ".......o.o.....o", span(2, 3, 6), .6)
    s.beat("snare", "snare", "x...x...x.x.xxXX", last(0, 3, 5), .8); s.beat("snare", "snare", "..........x.xxX.", last(1, 2, 6), .8)
    s.beat("hats", "open", "..x...x...x...x.", span(1, 2, 3, 5, 6, 7)); s.beat("hats", "hat", "xoxoxoxoxoxoxoxx", span(0, 2, 3, 4, 6), .8)
    s.beat("perc", "conga", "...x..x....x.... ...x..x.......xx", span(1, 2, 5, 6, step=2)); s.beat("perc", "tumba", "..........x...x.", span(1, 2, 5, 6))
    s.beat("perc", "cowbell", "x..x..x..x..x...", span(3, 7), .6)

    wobble = "0/2 _/2 12/1 0/1 _/2 10/2 7/2 _/2 3/1 5/1 | 0/2 _/1 0/1 _/2 12/2 _/2 10/2 7/2 5/1 3/1"
    s.play("bass", rubber, figure("F1 F1 F1 F1 C#2 C#2 D#2 D#2", wobble), [0, 8, 16, 40, 48])
    s.play("bass", rubber, figure("A#1 A#1 F1 F1 C#2 C#2 C2 C2", "0/3 0/3 _/2 12/2 _/1 10/1 7/2 _/2 | 0/3 0/3 _/2 7/1 10/1 12/2 _/4"), [24, 56])
    s.play("bass", rubber, figure("F1 F1 G#1 G#1 A#1 A#1 C2 C2", "0/4 _/6 12/1 _/1 0/4"), [32])
    chords = "G#3+C4+D#4+G4 " * 4 + "G#3+C4+C#4+F4 G#3+C4+C#4+F4 G3+A#3+D#4+F4 G3+A#3+D#4+F4"
    chords_b = "G#3+A#3+C#4+F4 G#3+A#3+C#4+F4 G#3+C4+D#4+F4 G#3+C4+D#4+F4 G#3+C#4+F4+G#4 G#3+C#4+F4+G#4 G3+A#3+C4+E4 G3+C4+E4+A#4"
    s.play("organ", organ, comp(chords, "_/2 x/1 _/3 x/1 _/3 x/1 _/1 x/2 _/2"), [8, 16, 48]); s.play("organ", organ, comp(chords_b, "x/2 _/1 x/2 _/1 x/2 _/8"), [24, 56])
    s.play("organ", organ, comp(chords, "_/2 x/2 _/2 x/2 _/2 x/2 _/2 x/2"), [40])
    s.play("pad", pad, comp(chords, "x/16"), [0, 48]); s.play("pad", pad, comp(chords_b, "x/16"), [24, 56])
    s.play("voice", talk, """F3/3 F3/1 G#3/2 -/2 A#3/3 G#3/1 F3/2 -/2 | C4/4 A#3/2 G#3/2 -/8 | F3/3 F3/1 G#3/2 -/2 C4/3 D#4/1 C4/2 -/2 | A#3/6 G#3/2 -/8 |
        C#4/3 C#4/1 C4/2 -/2 G#3/4 -/4 | F4/4 D#4/2 C#4/2 -/8 | D#4/3 D#4/1 C#4/2 -/2 A#3/2 C4/2 A#3/2 G3/2 | G#3/4 G3/4 -/8""", [16, 48], extra=("ua",))
    s.play("voice", talk, "F3/2 -/2 F3/1 -/3 G#3/2 -/6 | -/16", [32, 34, 36, 38], extra=("ia",))
    s.play("stab", brass, """C#5/3 A#4/3 F4/2 -/2 G#4/2 A#4/4 | -/16 | C5/3 G#4/3 F4/2 -/2 D#4/2 F4/4 | -/16 |
        F5/3 C#5/3 G#4/2 -/2 A#4/2 C#5/4 | -/8 C5/2 C#5/2 D#5/2 F5/2 | E5/3 C5/3 A#4/2 -/2 G4/2 C5/4 | E5/8 -/8""", [24, 56])
    s.play("stab", chip, "-/4 C5/1 -/1 D#5/1 F5/1 -/8 | -/8 F5/1 D#5/1 C5/1 -/1 A#4/2 -/2", range(40, 48, 2), .8)
    s.play("stab", chip, "-/12 G#5/1 F5/1 C5/2", [35, 39, 51, 55], .8)
    return s


def mango_boulevard():
    """Race. Brief: sunny mambo meets house: montuno piano, brass, congas. G dorian."""
    s = Song(132, 64)
    s.track("kick", -17.5); s.track("snare", -21.5, verb=.2); s.track("hats", -28, pan=.1); s.track("conga", -21.5, pan=-.25, verb=.12)
    s.track("bell", -26, pan=.35, verb=.15); s.track("bass", -17, duck=.35); s.track("piano", -20, verb=.18, duck=.15, hp=170)
    s.track("brass", -19, verb=.25, echo=.1, hp=180); s.track("solo", -20.5, pan=.1, verb=.25, echo=.25); s.track("pad", -30, verb=.4, duck=.4, hp=220)
    drops(s, 1, 3, 5, 6, level=-26)

    s.beat("kick", "kick", "X...X...X...X...", span(1, 2, 3, 5, 6, 7)); s.beat("kick", "kick", "X.....x...x.....", span(4))
    s.beat("snare", "clap", "....x.......x...", span(1, 2, 3, 5, 6)); s.beat("snare", "timbale", "X.xx.x.xx.X.xxXX", last(0, 1, 2, 4, 5))
    s.beat("snare", "timbale", "......x.......x. ..x...x...x.x...", span(3, 6, step=2), .6)
    s.beat("hats", "shaker", "XoxoXoxoXoxoXoxo", span(0, 1, 2, 3, 4, 5, 6, 7), 1.3); s.beat("hats", "open", "..x...x...x...x.", span(2, 3, 5, 6))
    s.beat("conga", "slap", "....X.......x..."  "....X.....x.x...", span(0, 1, 2, 3, 4, 5, 6, 7, step=2)); s.beat("conga", "conga", "o.o...xxo.o...x.", span(0, 1, 2, 3, 4, 5, 6, 7))
    s.beat("conga", "tumba", "..............xx"  "...x......xx....", span(1, 2, 3, 4, 5, 6, step=2))
    s.beat("bell", "clave", "x..x..x...x.x...", span(0, 1, 2, 4, 5, 7)); s.beat("bell", "cowbell", "x.x.xx.xx.x.xx.x", span(3, 6), .7)

    a, b = "G1 G1 C2 C2 F1 F1 D2 D2", "A#1 A#1 A1 A1 G1 C2 F1 D2"
    s.play("bass", bass, figure(a, "0/3 _/3 7/2 _/4 12/2 7/2 | 0/2 _/1 7/3 12/2 _/4 7/2 0/2"), [8, 16, 40, 56])
    s.play("bass", bass, figure(b, "0/3 0/3 _/2 7/2 _/2 10/2 7/2"), [24, 48]); s.play("bass", bass, figure(a, "0/6 7/6 12/2 _/2"), [32])
    ca = "D4+F4+A#4+D5 D4+G4+A#4+D5 E4+G4+A#4+E5 D4+G4+A#4+D5 C4+E4+A4+C5 C4+F4+A4+C5 C4+F#4+A4+C5 D4+F#4+A4+D5"
    cb = "D4+F4+A#4+D5 C4+F4+A#4+C5 C4+E4+A4+C5 C#4+E4+G4+C#5 D4+F4+A#4+D5 E4+G4+A#4+E5 F4+A4+C5+F5 F#4+A4+C5+F#5"
    montuno = "a+d/3 b/1 c/2 a+d/2 _/1 b/2 c/1 a+d/2 b/2 | b/1 a+d/3 c/2 b/2 a+d/3 c/1 b/2 a+d/2"
    s.play("piano", piano, comp(ca, montuno), [0, 8, 16, 40, 56]); s.play("piano", piano, comp(cb, montuno), [24, 48])
    s.play("piano", piano, comp(ca, "x/2 _/4 x/2 _/2 x/2 _/4"), [32], .8)
    s.play("pad", pad, comp(ca, "x/16"), [32]); s.play("pad", pad, comp(cb, "x/16"), [24, 48])
    s.play("brass", brass, """-/2 D5/2 F5/2 G5/3 -/1 F5/2 D5/2 -/2 | A#4/2 C5/2 D5/4 -/8 | -/2 E5/2 G5/2 A#5/3 -/1 G5/2 E5/2 -/2 | C5/2 D5/2 E5/4 -/8 |
        -/2 C5/2 F5/2 A5/3 -/1 G5/2 F5/2 -/2 | E5/2 F5/2 C5/4 -/8 | -/2 D5/2 F#5/2 A5/3 -/1 C6/2 A5/2 -/2 | F#5/3 A5/3 D5/2 -/8""", [16, 56])
    s.play("brass", brass, """D5+F5/1 -/2 D5+F5/1 -/2 D5+F5/2 -/8 | -/8 F5/2 D5/2 A#4/2 C5/2 | C5+E5/1 -/2 C5+E5/1 -/2 C5+E5/2 -/8 | -/8 G5/2 E5/2 C#5/2 A4/2 |
        D5+A#5/3 A5/3 G5/2 -/8 | E5+A#5/3 G5/3 E5/2 -/8 | F5+A5/6 G5/2 F5/8 | F#5+C6/2 -/2 A5/2 F#5/2 D5/8""", [24, 48])
    s.play("brass", brass, "-/16 | -/10 D4+G4/2 -/2 D4+G4/2", [8, 12, 40, 44], .8)
    s.play("solo", marimba, """D5/2 F5/1 G5/1 -/2 A#5/2 A5/2 G5/2 F5/2 D5/2 | G5/3 A#5/3 D6/2 -/8 | E5/2 G5/1 A#5/1 -/2 C6/2 A#5/2 G5/2 E5/2 C5/2 | E5/3 G5/3 C6/2 -/8 |
        F5/2 A5/1 C6/1 -/2 E6/2 D6/2 C6/2 A5/2 F5/2 | A5/3 C6/3 F6/2 -/8 | F#5/2 A5/1 C6/1 -/2 D6/2 C6/2 A5/2 F#5/2 D5/2 | A5/2 C6/2 D6/2 F#6/2 -/8""", [32])
    s.play("solo", marimba, "-/8 G5/1 A#5/1 D6/2 -/4 | -/16", range(40, 48, 2))
    return s


def kick_the_kerb():
    """Race. Brief: big-beat block party: heavy breakbeat, scratches, robot shouts. E minor."""
    s = Song(124, 56, swing=.1)
    s.track("kick", -15.5); s.track("snare", -18, verb=.14); s.track("hats", -27, pan=.12); s.track("scratch", -23.5, pan=-.3, echo=.12)
    s.track("bass", -17, duck=.35); s.track("organ", -21.5, pan=.18, verb=.18, hp=170); s.track("voice", -20.5, echo=.28, verb=.12, hp=140)
    s.track("lead", -20.5, echo=.2, verb=.15, hp=200); s.track("guitar", -24, verb=.1, hp=150)
    drops(s, 1, 2, 4, 5, level=-25)

    s.beat("kick", "boom", "X.x.......x..x.. X......x..x.....", span(1, 2, 3, 5, 6, step=2)); s.beat("kick", "boom", "X.........x.....", span(4))
    s.beat("kick", "kick", "X...............", [4, 5, 6]);
    s.beat("snare", "crack", "....X..o.o..X..o ....X..o.o..X.x.", span(1, 2, 3, 5, 6, step=2)); s.beat("snare", "clap", "....x.......x...", span(3, 4, 5, 6), .6)
    s.beat("snare", "crack", "x..x..x.x.xxXXXX", last(0, 4), .85); s.beat("snare", "crack", "..........xxX.xX", last(1, 2, 3, 5), .8)
    s.beat("hats", "hat", "x.x.x.xxx.x.x.x.", span(0, 1, 2, 3, 4, 5, 6)); s.beat("hats", "ride", "x...x...x...x...", span(3, 5, 6), .8)
    s.beat("hats", "open", "......x.........", span(1, 2, 4))
    s.beat("scratch", "scrup", "x...x.....x.....", [1, 5, 15, 31, 33, 37, 47]); s.beat("scratch", "scrdn", "..x...x.x...x...", [1, 5, 15, 31, 33, 37, 47])
    s.beat("scratch", "scrup", "............x.x.", [3, 11, 19, 27, 43, 51]); s.beat("scratch", "scrdn", ".............x.x", [3, 11, 19, 27, 43, 51])

    riff = "0/2 0/1 _/1 3/2 0/2 _/2 5/1 6/1 7/2 _/2 | 0/2 0/1 _/1 10/2 7/2 _/2 5/2 3/2 _/2"
    s.play("bass", grit, figure("E1 E1 E1 E1 G1 G1 A1 A1", riff), [8, 16, 40]); s.play("bass", grit, figure("C2 C2 G1 G1 A1 A1 B1 B1", "0/3 0/3 0/2 _/2 7/2 12/2 7/2"), [24, 48])
    s.play("bass", grit, "E1/12 -/4 | -/16 | G1/12 -/4 | A1/12 -/4", [32, 36])
    ce = "E3+G3+B3+D4 E3+G3+B3+D4 E3+G3+A3+D4 E3+G3+B3+D4 D3+G3+B3+D4 D3+G3+B3+F4 E3+G3+C#4+A4 E3+A3+C#4+G4"
    cc = "E3+G3+C4+E4 E3+G3+C4+D4 D3+G3+B3+D4 D3+G3+B3+G4 E3+A3+C4+E4 E3+A3+C4+G4 D#3+F#3+B3+D#4 F#3+B3+D#4+A4"
    s.play("organ", organ, comp(ce, "_/4 x/1 _/2 x/1 _/4 x/2 _/2 | _/2 x/2 _/2 x/2 _/4 x/1 _/1 x/2"), [0, 16, 40]); s.play("organ", organ, comp(cc, "x/3 x/3 x/2 _/2 x/2 _/2 x/2"), [24, 48])
    s.play("voice", talk, "-/8 E3/2 G3/2 A3/2 -/2 | B3/3 -/13 | -/16 | -/16", [8, 12, 32, 36], extra=("ea",))
    s.play("voice", talk, "E3/2 -/2 E3/2 -/2 G3/1 A3/1 -/2 E3/2 -/2 | -/16", [0, 2, 4, 40, 44], extra=("oi",))
    s.play("lead", lead, """E5/2 -/1 D5/1 B4/2 G4/2 A4/2 B4/2 -/4 | -/16 | E5/2 -/1 D5/1 B4/2 D5/2 E5/2 G5/2 -/4 | -/16 |
        G5/2 -/1 F5/1 D5/2 B4/2 D5/2 F5/2 -/4 | -/16 | A5/2 -/1 G5/1 E5/2 C#5/2 E5/2 G5/2 -/4 | E5/3 C#5/3 A4/2 -/8""", [16, 40])
    s.play("lead", lead, """G5/3 E5/3 C5/4 D5/2 E5/4 | G5/3 A5/3 G5/2 -/8 | B5/3 G5/3 D5/4 E5/2 G5/4 | D5/8 -/8 |
        A5/3 E5/3 C5/4 D5/2 E5/4 | C6/3 B5/3 A5/2 -/8 | F#5/3 D#5/3 B4/4 D#5/2 F#5/4 | A5/4 F#5/4 D#5/4 -/4""", [24, 48])
    c, h = power("E2/1c E2/1c -/2 E2/1c -/1 G2/2h -/2 E2/1c E2/1c A2/2h -/2 | E2/1c E2/1c -/2 E2/1c -/1 D3/2h -/2 B2/2h A2/2h -/2")
    s.play("guitar", chug, c, range(40, 44, 2)); s.play("guitar", crunch, h, range(40, 44, 2)); s.play("guitar", crunch, h, range(8, 12, 2))
    return s


def steel_overpass():
    """Race. Brief: fast electronic metal: palm-muted riffs, double kick, screaming lead. D minor."""
    s = Song(156, 80)
    s.track("kick", -17); s.track("snare", -18, verb=.16); s.track("hats", -26.5, pan=.15); s.track("tom", -21, verb=.15)
    s.track("bass", -20, duck=.25); s.track("chug", -18.5, verb=.05, hp=70); s.track("guitar", -18, verb=.08, hp=80)
    s.track("solo", -18.5, echo=.28, verb=.22, hp=250); s.track("synth", -24, echo=.2, verb=.2, duck=.3, hp=250); s.track("pad", -28, verb=.4, hp=200)
    drops(s, 1, 3, 5, 6, 8, level=-24)

    s.beat("kick", "rock", "X..xx.x.X..xx.x. X..xx.x.X.xxxxxx", span(1, 2, 5, 9, step=2)); s.beat("kick", "rock", "xxxxxxxxxxxxxxxx", span(4, 7), .85)
    s.beat("kick", "rock", "X.....x.x.x.....", span(3, 8)); s.beat("kick", "rock", "X...............", span(0, 6))
    s.beat("snare", "crack", "....X.......X...", span(1, 2, 3, 4, 5, 7, 8, 9)); s.beat("snare", "crack", "........X.......", span(6))
    s.beat("snare", "crack", "....x.x.x.xxXXXX", last(0, 6)); s.beat("snare", "crack", "..........xxXXXX", last(2, 4, 7))
    s.beat("tom", "tom", "x.xxx.xx........", last(1, 2, 3, 5, 8)); s.beat("tom", "floor", "........x.xxx.xx", last(1, 3, 5, 8))
    s.beat("tom", "floor", "X..x..x...x..x..", span(0, 6), .8)
    s.beat("hats", "hat", "x.x.x.x.x.x.x.x.", span(1, 2, 5, 9)); s.beat("hats", "ride", "x...x...x...x...", span(3, 4, 7, 8)); s.beat("hats", "hat", "xoxoxoxoxoxoxoxo", span(0, 6), .7)

    c, h = power("""D2/1c D2/1c -/1 D2/1c D2/1c -/1 F2/2h D2/1c D2/1c -/1 D2/1c D2/1c -/1 D#2/2h | D2/1c D2/1c -/1 D2/1c D2/1c -/1 G2/2h -/1 F2/3h D2/4h |
        D2/1c D2/1c -/1 D2/1c D2/1c -/1 F2/2h D2/1c D2/1c -/1 D2/1c D2/1c -/1 A#2/2h | A2/3h G2/3h F2/2h D#2/4h C2/4h""")
    c2, h2 = power("""A#1/1c A#1/1c A#1/1c A#1/1c A#2/4h A#1/1c A#1/1c A#1/1c A#1/1c F2/4h | C2/1c C2/1c C2/1c C2/1c C3/4h C2/1c C2/1c C2/1c C2/1c G2/4h |
        D2/1c D2/1c D2/1c D2/1c D3/4h D2/1c D2/1c D2/1c D2/1c A2/4h | F2/6h E2/6h C2/4h""")
    for name, inst, notes, bars in (("chug", chug, c, (8, 12, 16, 20, 40, 44, 72, 76)), ("guitar", crunch, h, (8, 12, 16, 20, 40, 44, 72, 76)),
                                    ("chug", chug, c2, (32, 36, 56, 60)), ("guitar", crunch, h2, (32, 36, 56, 60))):
        s.play(name, inst, notes, bars)
    hold = "A#1+F2+A#2/16 | C2+G2+C3/16 | D2+A2+D3/16 | D2+A2+D3/6 C2+G2+C3/6 A1+E2+A2/4 | G1+D2+G2/16 | A#1+F2+A#2/16 | C2+G2+C3/16 | A1+E2+A2/16"
    s.play("guitar", crunch, hold, [24, 64], gate=.98)
    s.play("bass", grit, figure("D1 " * 8, "0/1 0/1 _/1 0/1 0/1 _/1 3/2 0/1 0/1 _/1 0/1 0/1 _/1 1/2 | 0/1 0/1 _/1 0/1 0/1 _/1 5/2 _/1 3/3 0/4"), [8, 16, 40, 72])
    s.play("bass", grit, figure("A#1 C2 D2 F1 A#1 C2 D2 F1", "0/2 0/2 0/2 0/2 0/2 0/2 0/2 0/2"), [32, 56]); s.play("bass", grit, figure("A#1 C2 D2 D2 G1 A#1 C2 A1", "0/2 0/2 0/2 0/2 0/2 0/2 0/2 0/2"), [24, 64])
    arp = "D4/1 A4/1 D5/1 A4/1 F4/1 A4/1 D5/1 E5/1 D4/1 A4/1 D5/1 A4/1 F5/1 E5/1 D5/1 A4/1"
    s.play("synth", acid, arp, span(0, 6)); s.play("synth", chip, arp, [*span(2), *range(72, 80)], .7)
    pads = "D3+F3+A3 " * 4 + "D3+F3+A#3 D3+F3+A#3 E3+G3+C4 E3+A3+C#4"
    s.play("pad", pad, comp(pads, "x/16"), [0, 48]); s.play("pad", pad, comp("D3+F3+A#3 E3+G3+C4 F3+A3+D4 F3+A3+D4 D3+G3+A#3 D3+F3+A#3 E3+G3+C4 E3+A3+C#4", "x/16"), [24, 64])
    s.play("solo", solo, """F5/6 E5/2 D5/4 A#4/4 | G5/6 F5/2 E5/4 C5/4 | A5/10 -/2 F5/2 G5/2 | A5/4 G5/4 E5/4 C5/4 |
        A#5/6 A5/2 G5/4 D5/4 | F5/6 G5/2 A5/4 F5/4 | G5/8 E5/4 C5/4 | E5/4 C#5/4 A4/4 E5/4""", [24, 64])
    s.play("solo", solo, """D5/1 F5/1 A5/1 F5/1 A#5/2 A5/2 F5/1 D5/1 F5/2 -/4 | E5/1 G5/1 C6/1 G5/1 E5/2 G5/2 C5/1 E5/1 G5/2 -/4 | A5/2 D6/4 C6/2 A5/2 F5/2 A5/4 | A5/6 G5/6 E5/4 |
        A#5/1 A5/1 F5/1 D5/1 A#5/1 A5/1 F5/1 D5/1 F5/4 -/4 | C6/1 A#5/1 G5/1 E5/1 C6/1 A#5/1 G5/1 E5/1 G5/4 -/4 | D6/6 C6/2 A5/4 F5/4 | F5/4 A5/4 C6/4 E6/4""", [56])
    return s


def scrapyard_carnival():
    """Race. Brief: tribal drums on scrap metal over drum and bass. C# minor pentatonic."""
    s = Song(168, 80)
    s.track("kick", -17); s.track("snare", -19, verb=.12); s.track("hats", -28, pan=-.1); s.track("toms", -17.5, verb=.2); s.track("metal", -22, pan=.3, verb=.25, echo=.15)
    s.track("conga", -23.5, pan=-.35, verb=.15); s.track("bass", -17, duck=.4); s.track("mallet", -20, pan=.08, echo=.25, verb=.2)
    s.track("chant", -21, verb=.4, echo=.15, hp=130); s.track("pad", -27, verb=.5, duck=.3, hp=140); s.track("stab", -23.5, pan=-.15, verb=.25, echo=.2, hp=200)
    drops(s, 1, 2, 4, 6, 8, level=-25)

    s.beat("kick", "kick", "X.........x..... X.x.......x.....", span(2, 3, 4, 6, 7, 8, step=2)); s.beat("kick", "boom", "X...............", span(0, 1, 5, 9, step=2))
    s.beat("snare", "snare", "....X..o.o..X..o", span(2, 3, 4, 6, 7, 8)); s.beat("snare", "snare", "x.xxx.xxx.xxXXXX", last(1, 5), .8); s.beat("snare", "rim", "...x..x...x..x..", span(1, 5, 9))
    s.beat("toms", "floor", "X..x..X...x..x.. X..x..X..x.x.x..", span(0, 1, 4, 5, 8, 9, step=2)); s.beat("toms", "tom", "..x..x...x..x.xx", span(1, 4, 5, 8, 9), .7)
    s.beat("toms", "floor", "X.....x.........", span(2, 3, 6, 7), .8); s.beat("toms", "tom", "xx.xx.xxxx.xx.xx", last(2, 3, 6, 7), .8)
    s.beat("metal", "bin", "......X......... ...x......X..x..", span(0, 1, 2, 4, 6, 8, 9, step=2)); s.beat("metal", "bin", "..x..x....x..x..", span(3, 5, 7), .7)
    s.beat("conga", "conga", "x.xx.x.xx.xx.x.x", span(1, 2, 3, 4, 6, 7, 8), .8); s.beat("conga", "slap", "....x.....x...x.", span(1, 3, 4, 5, 7, 8))
    s.beat("hats", "hat", "x.x.x.xox.x.x.xo", span(2, 3, 4, 6, 7, 8)); s.beat("hats", "shaker", "xoxxxoxxxoxxxoxx", span(1, 3, 5, 7, 9), 1.2)

    s.play("bass", bass, figure("C#2 C#2 C#2 C#2 A1 A1 B1 B1", "0/6 _/4 0/2 7/2 10/2 | 0/6 _/2 12/2 10/2 7/2 _/2"), [16, 48, 64]); s.play("bass", bass, figure("F#1 F#1 A1 A1 E2 E2 B1 G#1", "0/4 _/2 0/4 _/2 0/2 7/2"), [24, 56])
    s.play("bass", grit, figure("C#2 C#2 C#2 C#2 E2 E2 B1 B1", "0/3 0/3 0/2 _/2 0/3 3/3 | 0/3 0/3 0/2 _/2 -2/3 0/3"), [32]); s.play("bass", bass, "C#2/16 | -/16", [8, 12, 40, 44])
    hook = """C#5/2 E5/1 C#5/2 B4/1 G#4/2 -/2 B4/1 C#5/2 E5/1 F#5/2 | E5/3 C#5/3 B4/2 -/8 | C#5/2 E5/1 C#5/2 B4/1 G#4/2 -/2 E5/1 F#5/2 G#5/1 B5/2 | G#5/3 F#5/3 E5/2 -/8 |
        A4/2 C#5/1 E5/2 C#5/1 A5/2 -/2 G#5/1 E5/2 C#5/1 E5/2 | F#5/3 E5/3 C#5/2 -/8 | B4/2 D#5/1 F#5/2 D#5/1 B5/2 -/2 G#5/1 F#5/2 D#5/1 F#5/2 | G#5/3 F#5/3 D#5/2 -/8"""
    s.play("mallet", marimba, hook, [16, 48, 64]); s.play("mallet", marimba, hook, [48, 64], .5, shift=-12)
    s.play("mallet", marimba, "C#4/1 G#4/1 C#5/1 G#4/1 B4/1 G#4/1 E4/1 G#4/1 C#4/1 G#4/1 E5/1 G#4/1 B4/1 G#4/1 F#4/1 E4/1", [*span(1, 5), *range(72, 80)], .7)
    s.play("mallet", marimba, comp("F#4+A4+C#5+E5 F#4+A4+C#5+F#5 E4+A4+C#5+E5 E4+A4+C#5+A5 E4+G#4+B4+E5 E4+G#4+B4+G#5 F#4+B4+D#5+F#5 G#4+B4+D#5+G#5", "a/1 b/1 c/1 d/1 c/1 b/1 c/1 d/1 b/1 c/1 d/1 c/1 a/1 c/1 b/1 d/1"), [24, 56], .7)
    s.play("chant", talk, "C#3+G#3/3 -/3 C#3+G#3/2 -/2 E3+B3/4 -/2 | -/16 | C#3+G#3/3 -/3 B2+F#3/2 -/2 C#3+G#3/4 -/2 | -/16", [8, 12, 32, 36, 40, 44, 72, 76], extra=("ea",))
    s.play("chant", talk, "F#3+C#4/12 -/4 | E3/4 F#3/8 -/4 | A3+E4/12 -/4 | G#3/4 A3/8 -/4 | B3+E4/12 -/4 | G#3/4 B3/8 -/4 | D#4+B3/12 -/4 | D#4+G#3/8 -/8", [24, 56], extra=("oa",))
    s.play("pad", pad, "C#2+G#2+C#3/16 | C#2+G#2+C#3/16", [0, 2, 4, 6, 72, 74, 76, 78]); s.play("pad", pad, comp("F#3+A3+C#4 F#3+A3+C#4 E3+A3+C#4 E3+A3+C#4 E3+G#3+B3 E3+G#3+B3 F#3+B3+D#4 G#3+B3+D#4", "x/16"), [24, 56])
    s.play("stab", brass, "C#4+G#4/2 -/4 C#4+G#4/2 -/2 B3+F#4/3 -/3 | -/16 | C#4+G#4/2 -/4 E4+B4/2 -/2 F#4+C#5/3 -/3 | -/16", [32, 36, 48, 52, 64, 68])
    return s


def neon_claws():
    """Race. Brief: prowling electro: acid lines, big saw hook, stop-start beat. F# minor."""
    s = Song(142, 72)
    s.track("kick", -16); s.track("snare", -19.5, verb=.15); s.track("hats", -27, pan=.1); s.track("perc", -27, pan=-.35, echo=.3)
    s.track("bass", -18, duck=.6); s.track("acid", -21, pan=-.1, echo=.15, duck=.35, hp=140); s.track("arp", -24.5, pan=.2, echo=.35, verb=.2, duck=.3, hp=250)
    s.track("lead", -18.5, echo=.28, verb=.22, duck=.15, hp=220); s.track("pad", -25.5, verb=.4, duck=.6, hp=180); s.track("voice", -22, echo=.3, verb=.2)
    drops(s, 1, 2, 3, 5, 7, level=-24)

    s.beat("kick", "kick", "X...X...X...X...", span(1, 3, 5, 7)); s.beat("kick", "kick", "X..x..x...x.x... X..x..x...x...x.", span(2, 6, 8, step=2)); s.beat("kick", "boom", "X...............", span(0, 4, step=2))
    s.beat("snare", "clap", "....X.......X...", span(1, 2, 3, 5, 6, 7, 8)); s.beat("snare", "snare", "....x.......x..o", span(2, 3, 6, 7), .7)
    s.beat("snare", "snare", "x...x...x...x... x.x.x.x.xxxxXXXX", [6, 38], .75); s.beat("snare", "snare", "........x.xxX.XX", last(1, 2, 5, 6), .8)
    s.beat("hats", "open", "..X...X...X...X.", span(1, 3, 5, 7)); s.beat("hats", "hat", "xoxxxoxxxoxxxoxx", span(0, 2, 3, 6, 7, 8), .8)
    s.beat("perc", "rim", "x..x..x..x..x.x.", span(1, 2, 5, 6)); s.beat("perc", "tom", "..........x..x..", span(2, 6, 8), .9); s.beat("perc", "cowbell", "...x......x.....", span(3, 7), .6)

    ra, rb = "F#1 F#1 F#1 F#1 D2 D2 E2 E2", "D2 D2 A1 A1 E2 E2 F#1 C#2"
    s.play("bass", grit, figure(ra, "_/2 0/2 _/2 0/2 _/2 0/2 _/2 0/2"), [8, 40]); s.play("bass", grit, figure(rb, "_/2 0/1 0/1 _/2 0/1 0/1 _/2 0/1 0/1 _/2 12/2"), [24, 56])
    s.play("bass", grit, figure(ra, "0/2 _/1 0/2 _/1 0/2 _/2 12/1 _/1 10/2 _/2 | 0/2 _/1 0/2 _/1 0/2 _/2 7/1 _/1 6/2 _/2"), [16, 48, 64])
    prowl = "0/1 0/1 12/1 0/1 _/1 3/1 0/1 10/1 0/1 _/1 12/1 13/1 0/1 7/1 6/1 3/1 | 0/1 _/1 12/1 0/1 3/1 _/1 0/1 15/1 12/1 0/1 _/1 10/1 7/1 0/1 3/1 5/1"
    s.play("acid", acid, figure("F#2 " * 8, prowl), [0, 8, 16, 32, 48, 64]); s.play("acid", acid, figure("D2 D2 A2 A2 E2 E2 F#2 C#2", "0/1 _/1 12/1 0/1 _/1 7/1 0/1 12/1 _/1 0/1 7/1 _/1 12/1 0/1 7/1 0/1"), [24, 56])
    ca = "F#3+A3+C#4+F#4 " * 4 + "F#3+A3+D4+F#4 F#3+A3+D4+A4 G#3+B3+E4+G#4 G#3+B3+E4+B4"
    cb = "F#3+A3+D4+F#4 F#3+A3+D4+F#4 E3+A3+C#4+E4 E3+A3+C#4+E4 E3+G#3+B3+E4 E3+G#3+B3+E4 F#3+A3+C#4+F#4 F3+G#3+C#4+F4"
    run = "a/1 c/1 d/1 c/1 b/1 d/1 c/1 b/1 a/1 c/1 d/1 c/1 d/1 c/1 b/1 c/1"
    s.play("arp", pluck, comp(ca, run), [32, 40, 48], shift=12); s.play("arp", pluck, comp(cb, run), [24, 56], shift=12)
    s.play("pad", pad, comp(ca, "x/16"), [0, 32, 40]); s.play("pad", pad, comp(cb, "x/16"), [24, 56])
    s.play("lead", lead, """F#5/6 A5/2 G#5/2 F#5/2 D5/4 | -/2 F#5/2 A5/2 B5/2 A5/4 F#5/4 | E5/6 A5/2 G#5/2 E5/2 C#5/4 | -/2 C#5/2 E5/2 A5/2 G#5/8 |
        B5/6 G#5/2 E5/4 B4/4 | -/2 E5/2 G#5/2 B5/2 C#6/4 B5/4 | A5/6 G#5/2 F#5/4 C#5/4 | F5/4 G#5/4 C#6/8""", [24, 56])
    s.play("lead", chip, "F#5/2 -/1 C#5/2 -/1 E5/2 F#5/1 -/1 A5/2 G5/2 F#5/2 | -/16", [16, 18, 48, 50, 64, 66]); s.play("lead", chip, "D5/2 -/1 A4/2 -/1 C#5/2 D5/1 -/1 F#5/2 E5/2 D5/2 | -/16 | E5/2 -/1 B4/2 -/1 D5/2 E5/1 -/1 G#5/2 F#5/2 E5/2 | -/8 C#5/2 E5/2 F#5/2 G#5/2", [20, 52, 68])
    s.play("voice", talk, "-/16 | F#3/2 -/1 F#3/1 A3/2 -/2 F#3/4 -/4", [16, 18, 20, 48, 50, 52, 64, 66, 68], extra=("ai",)); s.play("voice", talk, "F#3/8 -/8 | -/16", [32, 36], extra=("ua",))
    return s


# File name (also the title shown in the pause menu) -> how to build it.
SONGS = {
    "Four on the Grid": four_on_the_grid,
    "Hot Tarmac": hot_tarmac,
    "Mango Boulevard": mango_boulevard,
    "Kick the Kerb": kick_the_kerb,
    "Steel Overpass": steel_overpass,
    "Scrapyard Carnival": scrapyard_carnival,
    "Neon Claws": neon_claws,
}
