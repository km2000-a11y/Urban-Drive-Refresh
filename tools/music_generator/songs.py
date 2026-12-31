"""The eight songs, written out as patterns. Lengths are in 16th notes, 16 to a bar.

All melodies, riffs, basslines and drum patterns here were written for Urban Drive. The racing
games that inspired them only set the brief for each song: genre, mood and a rough tempo."""
from synth import (Song, acid, bass, brass, chank, chip, chug, comp, crunch, epiano, figure, grit, hit, marimba,
                   organ, pad, piano, pluck, power, rubber, solo, talk)


# Target tone per song (dB in the 20 bands of measure.tone_balance) and stereo width: the dark, bassy,
# almost mono sound of a 2004 handheld racer. These set the overall colour only, not the notes.
SOUND = {
    "four_on_the_grid": dict(tone=[-14, -6, -8, -10, -9, -10, -13, -13, -10, -16, -22, -24, -28, -28, -29, -30, -31, -33, -35, -40], width=-32),
    "hot_tarmac": dict(tone=[-19, -8, -6, -9, -6, -11, -13, -18, -24, -24, -23, -21, -24, -19, -20, -23, -26, -32, -35, -40], width=-27),
    "mango_boulevard": dict(tone=[-16, -8, -8, -7, -7, -9, -15, -14, -17, -22, -25, -29, -28, -30, -30, -29, -30, -32, -34, -39], width=-30),
    "kick_the_kerb": dict(tone=[-13, -10, -6, -7, -7, -9, -13, -14, -17, -19, -23, -26, -28, -29, -28, -29, -31, -33, -36, -41], width=-30),
    "rattle_the_block": dict(tone=[-13, -10, -6, -7, -7, -9, -13, -14, -17, -19, -23, -26, -28, -29, -28, -29, -31, -33, -36, -41], width=-30),
    "steel_overpass": dict(tone=[-14, -9, -6, -5, -11, -12, -15, -21, -23, -18, -19, -19, -19, -20, -23, -27, -27, -29, -32, -37], width=-26),
    "scrapyard_carnival": dict(tone=[-13, -10, -10, -6, -6, -9, -15, -13, -13, -16, -20, -24, -25, -27, -28, -29, -30, -32, -35, -40], width=-29),
    "neon_claws": dict(tone=[-13, -7, -4, -7, -13, -14, -13, -19, -22, -19, -20, -19, -22, -22, -25, -28, -28, -29, -32, -37], width=-27),
}


def span(*sections, step=1):
    """Bars covered by 8-bar sections: span(0, 2) = bars 0-7 and 16-23."""
    return [b for s in sections for b in range(s * 8, s * 8 + 8, step)]


def last(*sections):
    return [s * 8 + 7 for s in sections]


def four_on_the_grid():
    """Menu. Brief: shuffled, bass-heavy club groove with warm keys, for picking a car with friends. D dorian."""
    s = Song(135, 64, swing=.36, **SOUND["four_on_the_grid"])
    s.track("kick", -16.5); s.track("snare", -20, verb=.12); s.track("hats", -23, pan=.15); s.track("perc", -24, pan=-.3)
    s.track("bass", -18, duck=.4); s.track("keys", -20, verb=.25, duck=.2, hp=160); s.track("pad", -21, verb=.3, duck=.35, hp=150)
    s.track("chop", -21, echo=.15, hp=300); s.track("lead", -21, echo=.3, verb=.2, hp=250)
    every = span(*range(8))
    s.beat("kick", "kick", "X...X...X...X...", every)
    s.beat("snare", "clap", "....X.......X...", span(1, 2, 3, 4, 5, 6, 7)); s.beat("snare", "snare", "....x..o....x..o", span(2, 3, 5, 6), .7)
    s.beat("snare", "snare", "..........x.x.XX", last(0, 1, 2, 3, 4, 5, 6), .7)
    s.beat("hats", "open", "..x...x...x...x.", every, 1.1); s.beat("hats", "hat", "x..xx..xx..xx..x", every, .8)
    s.beat("perc", "rim", "...x..x......x.x", every); s.beat("perc", "shaker", "xoxoxoxoxoxoxoxo", every, 1.2); s.beat("perc", "conga", ".......x.xx....x", span(1, 3, 4, 6, 7), .8)
    roots_a, roots_b = "D2 D2 G1 G1 D2 D2 A1 C2", "G1 G1 D2 D2 A#1 A#1 A1 A1"
    groove = "0/1 _/2 0/1 _/2 12/1 0/1 _/2 10/1 _/1 12/1 _/2 7/1 | 0/1 _/2 0/1 _/2 12/1 0/1 _/2 7/1 _/1 10/1 12/2 _/1"
    s.play("bass", bass, figure(roots_a, groove), [0, 8, 16, 32, 40, 56], gate=.7); s.play("bass", bass, figure(roots_b, groove), [24, 48], gate=.7)
    ca = "F3+A3+C4+E4 F3+A3+C4+E4 F3+A3+B3+D4 F3+A3+B3+D4 F3+A3+C4+E4 F3+A3+C4+E4 E3+G3+C4+D4 E3+G3+A#3+D4"
    cb = "F3+A3+A#3+D4 F3+A3+A#3+D4 F3+A3+C4+E4 F3+A3+C4+E4 F3+A#3+C4+D4 F3+A#3+C4+D4 G3+A3+C#4+E4 G3+A3+C#4+F4"
    for ch, bars in ((ca, [0, 8, 16, 32, 40, 56]), (cb, [24, 48])):
        s.play("keys", epiano, comp(ch, "x/3 x/3 _/2 x/2 _/1 x/3 _/2"), bars); s.play("pad", pad, comp(ch, "x/16"), bars)
        s.play("chop", hit, comp(ch, "_/3 x/1 _/2 x/1 _/3 x/1 _/2 x/1 _/2 | _/3 x/1 _/2 x/1 _/1 x/1 _/4 x/1 _/1 x/1"), bars)
    s.play("lead", pluck, "-/6 A4/1 C5/1 D5/3 C5/1 A4/2 -/2 | -/16 | -/6 G4/1 B4/1 D5/3 B4/1 A4/2 -/2 | -/16", [16, 20, 40, 44, 56, 60])
    s.play("lead", talk, "D4/2 -/1 D4/1 F4/2 D4/1 -/9 | -/16", [24, 26, 28, 30, 48, 50, 52, 54], extra=("oa",))
    return s


def hot_tarmac():
    """Race. Brief: one-chord street funk: rubbery bass, muted wah guitar, whining lead over a busy break. F7."""
    s = Song(128, 64, swing=.06, **SOUND["hot_tarmac"])
    s.track("kick", -16); s.track("snare", -18.5, verb=.1); s.track("hats", -22.5, pan=-.12); s.track("perc", -24, pan=.35)
    s.track("bass", -16.5, duck=.35); s.track("wah", -19.5, pan=-.25, hp=250); s.track("chop", -21, pan=.2, verb=.12, hp=200)
    s.track("lead", -18.5, echo=.15, verb=.12, hp=350); s.track("voice", -21, echo=.2, hp=150)
    every = span(*range(8))
    s.beat("kick", "kick", "X..x..x...x..... X..x......xx.x..", span(*range(8), step=2)); s.beat("snare", "snare", "....X..o.o..X..o", every); s.beat("snare", "clap", "....x.......x...", span(1, 2, 3, 5, 6, 7), .7)
    s.beat("snare", "snare", "..........x.xxX.", last(*range(0, 8)), .8)
    s.beat("hats", "hat", "x.x.x.x.x.x.x.xo", every); s.beat("hats", "open", "..............x.", every, .8)
    s.beat("perc", "conga", "...x..xx...x..x. ...x..x..x....xx", span(*range(8), step=2)); s.beat("perc", "cowbell", "x..x..x..x..x...", span(3, 7), .6)
    one = "0/2 _/1 12/1 0/1 _/2 10/1 _/1 12/2 _/1 3/1 4/2 _/1 | 0/2 _/1 12/1 0/1 _/2 10/1 _/1 7/2 _/1 10/1 9/1 7/2"
    s.play("bass", rubber, figure("F1 F1", one), span(0, 1, 2, 4, 5, 6, step=2)); s.play("bass", rubber, figure("A#1 A#1", one), span(3, 7, step=2))
    s.play("wah", chank, "C4+D#4+A4/1 -/1 C4+D#4+A4/1 C4+D#4+A4/1 -/2 C4+D#4+A4/1 -/1 C4+D#4+A4/1 C4+D#4+A4/1 -/1 C4+D#4+A4/1 -/2 C4+D#4+A4/1 C4+D#4+A4/1", span(0, 1, 2, 4, 5, 6))
    s.play("wah", chank, "D4+F4+G#4/1 -/1 D4+F4+G#4/1 D4+F4+G#4/1 -/2 D4+F4+G#4/1 -/1 D4+F4+G#4/1 D4+F4+G#4/1 -/1 D4+F4+G#4/1 -/2 D4+F4+G#4/1 D4+F4+G#4/1", span(3, 7))
    s.play("chop", hit, "A3+C4+D#4/2 -/8 A3+C4+D#4/1 -/2 A3+C4+D#4/1 -/2 | -/16", span(1, 2, 5, 6, step=2)); s.play("chop", hit, "A#3+D4+G#4/2 -/4 A#3+D4+G#4/2 -/8 | -/16", span(3, 7, step=2))
    s.play("lead", solo, "C5/6 D#5/4 C5/2 A#4/4 | C5/8 -/2 G#4/2 A#4/4", span(0, 2, 6, step=4)); s.play("lead", solo, "C5/6 F5/4 D#5/2 C5/4 | D#5/3 C5/3 A#4/2 F4/8", [2, 6, 18, 22, 50, 54])
    s.play("lead", solo, "F5/10 D5/2 F5/4 | G#5/6 F5/6 D5/4", span(3, 7, step=2)); s.play("lead", chip, "F5/1 -/2 F5/1 -/2 D#5/1 F5/1 -/2 C5/1 -/2 D#5/1 -/2", span(1, 4, 5), .8)
    s.play("voice", talk, "-/10 F3/1 -/1 F3/1 G#3/1 -/2 | -/16", span(1, 4, 5, 6, step=2), extra=("ia",))
    return s


def mango_boulevard():
    """Race. Brief: mambo cut-up over a break: one piano vamp, brass jabs, wall-to-wall percussion. G minor."""
    s = Song(133, 64, **SOUND["mango_boulevard"])
    s.track("kick", -17); s.track("snare", -20.5, verb=.12); s.track("hats", -23, pan=.1); s.track("conga", -19.5, pan=-.25, verb=.08); s.track("bell", -21, pan=.3)
    s.track("bass", -17, duck=.3); s.track("piano", -19, verb=.1, duck=.12, hp=170); s.track("brass", -19, verb=.15, hp=180); s.track("mallet", -22, pan=.15, echo=.12)
    every = span(*range(8)); two = span(*range(8), step=2)
    s.beat("kick", "kick", "X..x....x.x..... X..x....x..x.x..", two); s.beat("snare", "snare", "....X.......X..o", every); s.beat("snare", "timbale", "X.xx.x.xx.X.xxXX", last(*range(8)), .9)
    s.beat("snare", "timbale", "......x.......x. ..x...x...x.x...", span(1, 3, 5, 7, step=2), .7)
    s.beat("hats", "hat", "XoxoXoxoXoxoXoxo", every); s.beat("hats", "shaker", "xoxoxoxoxoxoxoxo", every, 1.2)
    s.beat("conga", "slap", "....X.......x... ....X.....x.x...", two); s.beat("conga", "conga", "o.oo..xxo.oo..xx", every); s.beat("conga", "tumba", "...x......xx....", every)
    s.beat("bell", "cowbell", "x.x.xx.xx.x.xx.x", every, .7); s.beat("bell", "clave", "x..x..x...x.x...", every)
    s.play("bass", bass, figure("G1 G1", "0/2 _/4 7/1 _/3 10/2 12/2 _/2 | 0/1 _/2 7/2 _/1 12/1 _/3 10/2 7/2 5/2"), span(0, 1, 2, 4, 5, 6, step=2), gate=.8)
    s.play("bass", bass, figure("C2 C2", "0/2 _/4 7/1 _/3 10/2 12/2 _/2 | 0/1 _/2 7/2 _/1 12/1 _/3 10/2 7/2 5/2"), span(3, 7, step=2), gate=.8)
    m1 = "a+d/2 b/1 c/1 a+d/1 _/1 b/1 c/1 a+d/1 _/1 b/1 a+d/2 c/1 b/1 c/1 | a+d/1 _/1 b/1 a+d/2 c/1 b/1 _/1 a+d/2 b/1 c/1 a+d/1 _/1 c/1 b/1"
    s.play("piano", piano, comp("D4+F4+A#4+D5 D4+G4+A#4+D5", m1), span(0, 1, 2, 4, 5, 6, step=2), gate=.7); s.play("piano", piano, comp("E4+G4+A#4+E5 E4+G4+C5+E5", m1), span(3, 7, step=2), gate=.7)
    s.play("brass", brass, "G4+A#4+D5/1 -/2 G4+A#4+D5/1 -/12 | -/10 F4+A4+C5/1 -/1 G4+A#4+D5/2 -/2", span(0, 1, 2, 4, 5, 6, step=2)); s.play("brass", brass, "G4+C5+E5/2 -/1 G4+C5+E5/1 -/2 G4+A#4+D5/4 -/6 | -/16", span(3, 7, step=2))
    s.play("brass", brass, "-/16 | D5/1 -/1 F5/1 G5/3 -/10", [18, 22, 42, 46, 50, 54])
    s.play("mallet", marimba, "-/4 G5/1 -/1 A#5/1 G5/1 -/1 F5/1 D5/1 -/5 | -/16", span(2, 4, 6, step=2)); s.play("mallet", marimba, "G5/1 A#5/1 C6/1 A#5/1 -/2 G5/1 A#5/1 -/8 | -/16", span(3, 7, step=2))
    return s


def kick_the_kerb():
    """Race. Brief: big-beat block party: one bluesy organ loop, scratches, shouts, fat break. E7."""
    s = Song(123, 56, swing=.12, **SOUND["kick_the_kerb"])
    s.track("kick", -15.5); s.track("snare", -18, verb=.1); s.track("hats", -21.5, pan=.12); s.track("scratch", -21, pan=-.3)
    s.track("bass", -17, duck=.3); s.track("organ", -19, pan=.15, verb=.1, hp=170); s.track("voice", -20, echo=.18, hp=140); s.track("wah", -20.5, pan=-.2, hp=250); s.track("lead", -20.5, echo=.12, hp=250)
    every = span(*range(7)); two = span(*range(7), step=2)
    s.beat("kick", "boom", "X.x.......x..x.. Xx.....x..x.....", two); s.beat("snare", "crack", "....X..o.o..X..o ....X..o.o..X.x.", two); s.beat("snare", "clap", "....x.......x...", span(1, 3, 4, 6), .6)
    s.beat("snare", "crack", "..........xxX.xX", last(*range(7)), .8)
    s.beat("hats", "open", "..x...x...x...x.", every, .8); s.beat("hats", "hat", "xox.xoxxxox.xoxo", every)
    s.beat("scratch", "scrup", "..x...x......... ............x.x.", span(1, 3, 4, 6, step=2)); s.beat("scratch", "scrdn", "...x...x........ .............x.x", span(1, 3, 4, 6, step=2)); s.beat("scratch", "scrup", "........x..x....", span(0, 2, 5, step=2))
    s.play("bass", grit, figure("E1 E1", "0/2 0/1 _/1 12/1 _/1 0/2 _/2 10/1 12/1 _/2 4/1 5/1 | 0/2 0/1 _/1 12/1 _/1 0/2 _/2 7/2 9/1 10/1 _/2"), span(0, 1, 2, 4, 5, step=2)); s.play("bass", grit, figure("A1 A1", "0/2 0/1 _/1 12/1 _/1 0/2 _/2 10/1 12/1 _/2 4/1 5/1 | 0/2 0/1 _/1 12/1 _/1 0/2 _/2 7/2 9/1 10/1 _/2"), span(3, 6, step=2))
    s.play("organ", organ, "D4+G#4+B4/1 -/1 D4+G#4+B4/1 D4+G#4+B4/2 -/1 E4+A4+C#5/1 D4+G#4+B4/1 -/2 D4+G#4+B4/1 -/1 D4+G#4+B4/2 -/2", span(0, 1, 2, 4, 5)); s.play("organ", organ, "E4+G4+C#5/1 -/1 E4+G4+C#5/1 E4+G4+C#5/2 -/1 D4+F#4+B4/1 E4+G4+C#5/1 -/2 E4+G4+C#5/1 -/1 E4+G4+C#5/2 -/2", span(3, 6))
    s.play("wah", chank, "-/1 G#4+B4+D5/1 -/1 G#4+B4+D5/1 -/1 G#4+B4+D5/1 G#4+B4+D5/1 -/1 -/1 G#4+B4+D5/1 -/1 G#4+B4+D5/1 -/1 G#4+B4+D5/1 -/1 G#4+B4+D5/1", span(0, 1, 2, 4, 5)); s.play("wah", chank, "-/1 G4+C#5+E5/1 -/1 G4+C#5+E5/1 -/1 G4+C#5+E5/1 G4+C#5+E5/1 -/1 -/1 G4+C#5+E5/1 -/1 G4+C#5+E5/1 -/1 G4+C#5+E5/1 -/1 G4+C#5+E5/1", span(3, 6))
    s.play("voice", talk, "E3/1 -/1 E3/1 G#3/2 -/11 | -/16", span(1, 2, 4, 5, step=2), extra=("ea",)); s.play("voice", talk, "-/8 A3/2 -/2 A3/1 B3/1 -/2 | -/16", span(3, 6, step=2), extra=("oi",)); s.play("voice", talk, "E3/2 -/14 | -/16", span(0, step=2), extra=("oi",))
    s.play("lead", solo, "E5/1 -/1 E5/1 G5/1 G#5/2 -/2 E5/1 D5/1 B4/2 -/4 | -/16", span(2, 5, step=2)); s.play("lead", solo, "-/16 | A5/3 G5/1 E5/2 C#5/2 -/8", span(3, 6, step=2))
    return s


def rattle_the_block():
    """Race. Brief: a second big-beat block party, built on one rhythm you can clap along to. G7.

    The hook is two bars: 'X.xx..X...xx..X.' then 'X.xx..X.X.X.....', and the hole at the end is
    answered by claps. Kick, bass, organ, guitar and shouts all hit it together."""
    s = Song(124, 56, swing=.12, **SOUND["rattle_the_block"])
    s.track("kick", -15.5); s.track("snare", -18.5, verb=.1); s.track("claps", -17.5, verb=.15); s.track("hats", -22, pan=.12); s.track("perc", -23, pan=-.3)
    s.track("bass", -16.5, duck=.2); s.track("organ", -18.5, pan=.15, verb=.08, hp=170); s.track("wah", -21, pan=-.2, hp=250)
    s.track("voice", -18.5, echo=.1, verb=.08, hp=140); s.track("lead", -19, echo=.1, hp=250)
    home, away, chant = (0, 1, 2, 5), (3, 6), (4,)
    every = span(*range(7)); two = span(*range(7), step=2)

    # The hook rhythm, and its answer
    s.beat("kick", "boom", "X.xx..X...x..... X.xx..X.X.X.....", two)
    s.beat("snare", "crack", "....X.......X... ....X...........", two)
    s.beat("claps", "clap", "................ ............X.XX", two); s.beat("claps", "clap", "....x.......x... ....x...........", span(1, 2, 3, 4, 5, 6, step=2), .6)
    s.beat("snare", "crack", "........x.xxX.XX", last(1, 2, 3, 4, 5), .7)
    # The bed under it: off-beat hats, light percussion, a scratch before each repeat
    s.beat("hats", "open", "..x...x...x...x.", every, .8); s.beat("hats", "hat", "xo.oxo.oxo.oxo.o", every)
    s.beat("perc", "cowbell", "x...x...x...x...", span(3, 6), .7); s.beat("perc", "conga", ".......xx....x.. .......x........", span(1, 2, 3, 5, 6, step=2))
    s.beat("perc", "scrup", "................ .............x..", span(0, 2, 4, 5, step=2)); s.beat("perc", "scrdn", "................ ...........x....", span(2, 5, step=2))

    riff = "0/2 0/1 3/1 _/2 0/2 _/2 10/1 12/1 _/2 7/2 | 0/2 0/1 3/1 _/2 5/2 4/2 0/2 _/4"
    s.play("bass", grit, figure("G1 G1", riff), span(*home, *chant, step=2), gate=.85); s.play("bass", grit, figure("C2 C2", riff), span(*away, step=2), gate=.85)
    stab = "{0}/1 -/1 {0}/1 {1}/1 -/2 {0}/2 -/2 {0}/1 {1}/1 -/2 {0}/2 | {0}/1 -/1 {0}/1 {1}/1 -/2 {1}/1 -/1 {1}/1 -/1 {0}/2 -/4"
    s.play("organ", organ, stab.format("F4+B4+D5", "G4+C5+E5"), span(*home, step=2)); s.play("organ", organ, stab.format("E4+A#4+C5", "F4+A4+D5"), span(*away, step=2))
    s.play("wah", chank, "-/1 F4+B4+D5/1 -/2 F4+B4+D5/1 F4+B4+D5/1 -/2 F4+B4+D5/1 F4+B4+D5/1 -/2 F4+B4+D5/1 F4+B4+D5/1 -/2", span(1, 2, 5)); s.play("wah", chank, "-/1 E4+A#4+C5/1 -/2 E4+A#4+C5/1 E4+A#4+C5/1 -/2 E4+A#4+C5/1 E4+A#4+C5/1 -/2 E4+A#4+C5/1 E4+A#4+C5/1 -/2", span(*away))

    # 'Rat-tle the block', shouted on the first four hits
    s.play("voice", talk, "G3/2 G3/1 A#3/2 -/1 G3/3 -/7 | -/16", span(0, 2, 4, 5, step=2), extra=("ao",)); s.play("voice", talk, "-/16 | C4/2 C4/1 A#3/2 -/1 C4/2 B3/2 G3/2 -/4", span(4, step=2), extra=("ea",))
    s.play("voice", talk, "C4/2 C4/1 D#4/2 -/1 C4/3 -/7 | -/16", span(*away, step=4), extra=("ao",))
    s.play("lead", solo, "G4/2 G4/1 A#4/2 -/1 C5/3 -/1 A#4/1 B4/2 -/1 G4/2 | C5/2 C5/1 A#4/2 -/1 G4/2 F4/2 G4/2 -/4", span(2, 5, step=2)); s.play("lead", solo, "-/16 | -/16 | C5/2 C5/1 D#5/2 -/1 E5/3 -/1 D#5/1 E5/2 -/1 C5/2 | G5/2 G5/1 E5/2 -/1 D#5/2 C5/2 A#4/2 -/4", span(*away, step=4))
    return s


def steel_overpass():
    """Race. Brief: electronic metal: one relentless palm-muted riff, pounding drums, short lead licks. D minor."""
    s = Song(156, 80, **SOUND["steel_overpass"])
    s.track("kick", -17); s.track("snare", -18, verb=.1); s.track("hats", -22, pan=.15); s.track("tom", -21, verb=.1)
    s.track("bass", -18, duck=.2); s.track("chug", -17.5, hp=70); s.track("guitar", -17.5, hp=80); s.track("lick", -20, echo=.15, verb=.12, hp=250); s.track("synth", -22, duck=.2, hp=200)
    every = span(*range(10)); two = span(*range(10), step=2)
    s.beat("kick", "rock", "X..xx.x.X.x..x.. X..xx.x.X.x.xx.x", two); s.beat("snare", "crack", "....X.......X...", every); s.beat("snare", "crack", "..........xxXXXX", last(1, 3, 5, 7, 9)); s.beat("snare", "crack", ".............xXx", last(0, 2, 4, 6, 8), .8)
    s.beat("tom", "tom", "x.xxx.xx........", last(1, 3, 5, 7, 9)); s.beat("hats", "hat", "X.o.X.o.X.o.X.o.", every); s.beat("hats", "open", "..............x.", every, .7); s.beat("hats", "ride", "x...x...x...x...", span(2, 3, 6, 7), .8)
    c, h = power("""D2/1c D2/1c -/1 D2/2h D2/1c -/1 D2/1c D2/1c -/1 F2/2h D2/1c D2/1c G2/2h | D2/1c D2/1c -/1 D2/2h D2/1c -/1 D2/1c D2/1c -/1 G#2/1h G2/1h F2/2h C2/2h""")
    c2, h2 = power("""D2/2h -/1 D2/1c D2/1c D2/1c A2/2h G#2/2h D2/1c D2/1c G2/2h F2/2h | D2/2h -/1 D2/1c D2/1c D2/1c A2/2h C3/2h D2/1c D2/1c G#2/2h G2/2h""")
    for (cc, hh), secs in (((c, h), (0, 1, 3, 4, 6, 7, 9)), ((c2, h2), (2, 5, 8))):
        s.play("chug", chug, cc, span(*secs, step=2)); s.play("guitar", crunch, hh, span(*secs, step=2))
    s.play("bass", grit, figure("D1 D1", "0/1 0/1 _/1 0/2 0/1 _/1 0/1 0/1 _/1 3/2 0/1 0/1 5/2 | 0/1 0/1 _/1 0/2 0/1 _/1 0/1 0/1 _/1 6/1 5/1 3/2 -2/2"), span(0, 1, 3, 4, 6, 7, 9, step=2)); s.play("bass", grit, figure("D1 D1", "0/2 0/1 0/1 0/1 0/1 7/2 6/2 0/1 0/1 5/2 3/2 | 0/2 0/1 0/1 0/1 0/1 7/2 10/2 0/1 0/1 6/2 5/2"), span(2, 5, 8, step=2))
    s.play("synth", acid, "D4/1 D4/1 F4/1 D4/1 G4/1 D4/1 G#4/1 G4/1 D4/1 D4/1 C5/1 D4/1 G#4/1 G4/1 F4/1 D4/1", span(1, 2, 4, 6, 7, 9)); s.play("synth", hit, "D4+F4+A4/1 -/5 D4+F4+A4/1 -/9 | -/16", span(0, 3, 5, 8, step=2))
    s.play("lick", solo, "-/16 | -/16 | -/16 | D5/1 F5/1 G5/1 G#5/3 G5/2 F5/2 D5/6", span(0, 1, 4, 6, 9, step=4)); s.play("lick", solo, "A5/6 G5/2 F5/2 G5/6 | F5/4 D5/12", span(3, 7, step=4)); s.play("lick", solo, "D5/1 F5/1 D5/1 G5/1 D5/1 G#5/1 D5/1 G5/1 A5/8 | -/16", span(2, 5, 8, step=4))
    return s


def scrapyard_carnival():
    """Race. Brief: tribal drums and chants on scrap metal, one drone, one mallet loop. C# minor pentatonic."""
    s = Song(168, 80, **SOUND["scrapyard_carnival"])
    s.track("kick", -17); s.track("snare", -19, verb=.1); s.track("hats", -22.5, pan=-.1); s.track("toms", -17.5, verb=.12); s.track("metal", -20, pan=.3, verb=.12); s.track("conga", -20, pan=-.35, verb=.1)
    s.track("bass", -17, duck=.35); s.track("mallet", -19, pan=.08, echo=.12, verb=.12); s.track("chant", -18.5, verb=.3, hp=130); s.track("drone", -21, verb=.35, duck=.25, hp=140); s.track("stab", -21.5, pan=-.15, verb=.15, hp=200)
    every = span(*range(10)); on = span(*range(1, 10)); two = span(*range(1, 10), step=2)
    s.beat("kick", "kick", "X.........x..... X.x.......x.....", two); s.beat("snare", "snare", "....X..o.o..X..o", on); s.beat("snare", "snare", "x.xxx.xxx.xxXXXX", last(0, 4, 9), .8)
    s.beat("toms", "floor", "X..x..X...x..x.. X..x..X..x.x.x..", two); s.beat("toms", "tom", "..x..x...x..x.xx", span(2, 4, 5, 7, 9), .8); s.beat("toms", "tom", "xx.xx.xxxx.xx.xx", last(1, 3, 6, 8), .8)
    s.beat("metal", "bin", "......X......... ...x......X..x..", span(*range(10), step=2)); s.beat("metal", "bin", "..x..x....x..x..", span(3, 5, 6, 8), .7); s.beat("metal", "rim", "x.xx.xx.x.xx.xx.", every, .8)
    s.beat("conga", "conga", "x.xx.x.xx.xx.x.x", every); s.beat("conga", "slap", "....x.....x...x.", every); s.beat("hats", "hat", "X.x.X.x.X.x.X.x.", on); s.beat("hats", "shaker", "xoxoxoxoxoxoxoxo", every, 1.2)
    s.play("bass", bass, figure("C#2 C#2", "0/3 _/3 0/1 _/3 12/1 10/1 _/2 7/2 | 0/3 _/3 0/1 _/1 3/2 _/2 -2/2 _/2"), span(1, 2, 3, 5, 6, 7, 9, step=2)); s.play("bass", grit, figure("C#2 C#2", "0/2 _/1 0/2 _/1 0/2 _/2 10/2 12/2 _/2 | 0/2 _/1 0/2 _/1 0/2 _/2 3/2 -2/2 _/2"), span(4, 8, step=2))
    loop = "C#4/1 G#4/1 C#5/1 G#4/1 B4/1 G#4/1 E4/1 G#4/1 C#4/1 E4/1 B4/1 G#4/1 E5/1 B4/1 G#4/1 F#4/1"
    s.play("mallet", marimba, loop, span(0, 1, 2, 4, 5, 6, 8, 9)); s.play("mallet", marimba, "E5/1 -/1 E5/1 C#5/1 -/1 B4/1 C#5/2 -/1 G#4/1 B4/1 -/1 C#5/2 -/2", span(3, 7)); s.play("mallet", marimba, "-/8 E5/1 F#5/1 G#5/2 -/4 | -/16", span(2, 5, 6, 9, step=2))
    s.play("chant", talk, "C#3+G#3/3 -/1 C#3+G#3/1 -/1 E3+B3/2 C#3+G#3/2 -/6 | -/16", span(0, 1, 2, 4, 5, 6, 8, 9, step=2), extra=("ea",)); s.play("chant", talk, "-/8 G#3+C#4/2 F#3+B3/2 E3+B3/4 | C#3+G#3/6 -/10", span(3, 7, step=2), extra=("oa",))
    s.play("drone", pad, "C#3+G#3+C#4/16 | C#3+G#3+C#4/16", span(*range(10), step=2)); s.play("stab", hit, "C#4+E4+B4/1 -/2 C#4+E4+B4/1 -/12 | -/6 C#4+F#4+B4/2 -/8", span(2, 3, 4, 6, 7, 8, step=2))
    return s


def neon_claws():
    """Race. Brief: prowling electro: sixteenth-note bass and acid loops, chopped rave stabs. F# mixolydian, chromatic."""
    s = Song(142, 72, **SOUND["neon_claws"])
    s.track("kick", -16); s.track("snare", -18.5, verb=.1); s.track("hats", -22, pan=.1); s.track("perc", -23, pan=-.3)
    s.track("bass", -15.5, duck=.35); s.track("acid", -18.5, pan=-.1, duck=.2, hp=160); s.track("chop", -19, pan=.15, verb=.1, hp=200); s.track("lead", -20, echo=.15, hp=250); s.track("voice", -21, echo=.2, hp=140)
    every = span(*range(9)); two = span(*range(9), step=2)
    s.beat("kick", "kick", "X.....x...X..x.. X..x..x...X.....", two); s.beat("snare", "clap", "....X.......X...", every); s.beat("snare", "snare", "....x..o....x.oo", every, .8); s.beat("snare", "snare", "........x.xxX.XX", last(*range(9)), .8)
    s.beat("hats", "hat", "XoxoXoxoXoxoXoxo", every); s.beat("hats", "open", "......x.......x.", span(1, 3, 5, 7), .7); s.beat("perc", "rim", "x..x..x..x..x.x.", every); s.beat("perc", "tom", "..........x..x..", span(1, 2, 4, 6, 8), .9)
    s.play("bass", grit, figure("F#1 F#1", "0/1 0/1 _/1 0/1 0/1 12/1 0/1 _/1 0/1 4/1 _/1 0/1 10/1 0/1 1/1 _/1 | 0/1 0/1 _/1 0/1 0/1 12/1 0/1 _/1 0/1 7/1 _/1 6/1 4/1 0/1 -2/1 _/1"), span(0, 1, 2, 4, 5, 7, 8, step=2)); s.play("bass", grit, figure("B1 B1", "0/1 0/1 _/1 0/1 0/1 12/1 0/1 _/1 0/1 4/1 _/1 0/1 10/1 0/1 1/1 _/1"), span(3, 6, step=2))
    prowl = "0/1 12/1 0/1 4/1 _/1 0/1 10/1 0/1 13/1 12/1 _/1 0/1 7/1 4/1 0/1 1/1 | 0/1 12/1 0/1 4/1 _/1 0/1 10/1 0/1 16/1 12/1 _/1 10/1 7/1 6/1 4/1 1/1"
    s.play("acid", acid, figure("F#3 F#3", prowl), span(0, 1, 2, 4, 5, 7, 8, step=2)); s.play("acid", acid, figure("B2 B2", prowl), span(3, 6, step=2))
    s.play("chop", hit, "A#3+C#4+E4/1 -/2 A#3+C#4+E4/1 -/2 A#3+C#4+E4/2 -/2 B3+D4+F4/1 -/2 A#3+C#4+E4/1 -/2", span(1, 2, 5, 7, 8)); s.play("chop", hit, "A#3+C#4+E4/1 -/5 A#3+C#4+E4/1 -/3 A#3+C#4+E4/1 -/5", span(0, 4)); s.play("chop", hit, "B3+D#4+A4/1 -/2 B3+D#4+A4/1 -/2 B3+D#4+A4/2 -/2 C4+E4+A#4/1 -/2 B3+D#4+A4/1 -/2", span(3, 6))
    s.play("lead", chip, "F#5/1 -/1 F#5/1 A#5/1 -/2 G5/1 F#5/1 -/8 | -/16", span(2, 5, 8, step=2)); s.play("lead", chip, "-/8 B5/1 A5/1 F#5/1 D#5/1 F#5/1 -/3", span(3, 6)); s.play("lead", chip, "-/16 | -/8 C#6/1 -/1 A#5/1 G5/1 F#5/1 -/3", span(1, 4, 7, step=2))
    s.play("voice", talk, "-/4 F#3/1 -/1 F#3/1 A#3/3 -/6 | -/16", span(1, 2, 4, 7, 8, step=2), extra=("ai",))
    return s


# File name (also the title shown in the pause menu) -> how to build it.
SONGS = {
    "Four on the Grid": four_on_the_grid,
    "Hot Tarmac": hot_tarmac,
    "Mango Boulevard": mango_boulevard,
    "Kick the Kerb": kick_the_kerb,
    "Rattle the Block": rattle_the_block,
    "Steel Overpass": steel_overpass,
    "Scrapyard Carnival": scrapyard_carnival,
    "Neon Claws": neon_claws,
}
