"""Small software synth for the Urban Drive soundtrack: instruments, drums, mixer, mastering.

Everything is calculated from sine waves and noise; there are no samples. A Song is one exact
loop: notes, echoes and reverb that run past the end wrap round to the start, so the file
repeats without a gap or a cut-off tail."""
import re
import zlib
from functools import lru_cache

import numpy as np
from scipy.ndimage import maximum_filter1d, uniform_filter1d
from scipy.signal import butter, firwin2, oaconvolve, sosfilt

from measure import lufs, tone_balance, true_peak_db, width_db

SR = 44100
NAMES = dict(C=0, D=2, E=4, F=5, G=7, A=9, B=11)


def midi(name):
    m = re.fullmatch(r"([A-G])([#b]?)(-?\d)", name)
    return NAMES[m[1]] + {"#": 1, "b": -1, "": 0}[m[2]] + 12 * (int(m[3]) + 1)


def hz(m):
    return 440 * 2 ** ((m - 69) / 12)


def rng(*key):
    return np.random.default_rng(zlib.crc32(repr(key).encode()))


def noise(n, *key):
    return rng(*key).standard_normal(n).astype(np.float32)


def filt(x, kind, fc, order=2):
    return sosfilt(butter(order, fc, kind, fs=SR, output="sos"), x, axis=0).astype(np.float32)


def env(n, attack, release, decay=None, sustain=1.0):
    """Attack / exponential decay to sustain / release, inside n samples."""
    t = np.arange(n, dtype=np.float32) / SR
    e = np.ones(n, np.float32) if decay is None else sustain + (1 - sustain) * np.exp(-t / decay)
    a, r = max(1, int(attack * SR)), max(1, int(release * SR))
    e[:a] *= np.linspace(0, 1, a, dtype=np.float32)[:n]
    e[-r:] *= np.linspace(1, 0, r, dtype=np.float32)[-n:]
    return e


def additive(f, n, amps, cut=None, res=.7, vib=0, bend=None, key=0):
    """Band-limited oscillator. amps(k) gives harmonic levels; cut is a filter cutoff curve in Hz."""
    t = np.arange(n, dtype=np.float32) / SR
    ph = f * t
    if vib:
        ph = ph + f * vib * np.sin(2 * np.pi * 5.5 * t) * np.minimum(1, t / .25) / 35
    if bend is not None:
        ph = np.cumsum(f * bend, dtype=np.float64) / SR
    ph = (2 * np.pi * (ph % 4096)).astype(np.float32)
    out = np.zeros(n, np.float32)
    start = rng("phase", key).random(256) * 6.283 * (key != 0)
    top = 12000 if cut is None else min(12000, float(np.max(cut)) * 5)
    for k in range(1, max(2, min(110, int(top / f)))):
        a = amps(k)
        if a == 0:
            continue
        w = np.sin(ph * k + np.float32(start[k]))
        if cut is not None:
            r2 = (k * f / cut) ** 2
            a = a / np.sqrt((1 - r2) ** 2 + r2 / res ** 2)
        out += a * w
    return out


saw = lambda k: 1 / k
square = lambda k: (k % 2) / k
hollow = lambda k: np.sin(k * np.pi * .25) / k


def sweep(n, hi, lo, decay):
    return lo + (hi - lo) * np.exp(-np.arange(n, dtype=np.float32) / SR / decay)


def wide(make, cents, n, level=1.0):
    """Two detuned takes, one per side, plus a centre one."""
    c = make(1.0, 1)
    d = 2 ** (cents / 1200)
    return np.stack([c * .6 + make(d, 2) * .6, c * .6 + make(1 / d, 3) * .6], 1) * level


# ---------------------------------------------------------------- pitched instruments
# Each takes (note number, seconds) and returns mono or stereo samples.
def bass(m, d):
    n = int((d + .03) * SR); f = hz(m)
    x = additive(f, n, saw, sweep(n, 1500, 260, .09), 1.6) * .5 + additive(f, n, lambda k: k == 1) * .5
    return np.tanh(x * 1.6) * env(n, .003, .03, .5, .65)


def rubber(m, d):
    """Rubbery funk bass: slides up into the note, resonant 'wow' filter."""
    n = int((d + .03) * SR); f = hz(m)
    t = np.arange(n, dtype=np.float32) / SR
    bend = 2 ** (-3 / 12 * np.exp(-t / .018))
    cut = 280 + 1900 * np.minimum(1, t / .035) * np.exp(-np.maximum(0, t - .035) / .075)
    x = additive(f, n, square, cut, 3.2, bend=bend) * .4 + additive(f, n, lambda k: k == 1, bend=bend) * .6
    return np.tanh(x * 1.5) * env(n, .003, .03, .4, .6)


def grit(m, d):
    """Overdriven electro bass."""
    n = int((d + .02) * SR); f = hz(m)
    x = additive(f, n, saw, sweep(n, 2600, 500, .12), 2.0) + additive(f * 1.006, n, saw, sweep(n, 2600, 500, .12), 2.0)
    return np.tanh(x * 1.4) * .7 * env(n, .002, .02, .6, .7) + additive(f, n, lambda k: k == 1) * .35 * env(n, .002, .02)


def acid(m, d):
    n = int((d + .02) * SR); f = hz(m)
    return np.tanh(additive(f, n, saw, sweep(n, 3000, 350, .07), 5.0) * 1.3) * .6 * env(n, .002, .02, .2, .4)


def lead(m, d):
    n = int((d + .12) * SR); f = hz(m)
    return wide(lambda r, k: additive(f * r, n, saw, sweep(n, 6500, 2600, .3), 1.0, vib=.25, key=k), 9, n, .55) \
        * env(n, .006, .12, .6, .75)[:, None]


def chip(m, d):
    """Handheld-console style pulse lead."""
    n = int((d + .05) * SR)
    return additive(hz(m), n, hollow, sweep(n, 7000, 3500, .2), .8, vib=.3) * .8 * env(n, .003, .05, .3, .6)


def pad(m, d):
    n = int((d + .5) * SR); f = hz(m)
    t = np.arange(n, dtype=np.float32) / SR
    cut = 900 + 500 * np.sin(2 * np.pi * .25 * t)
    return wide(lambda r, k: additive(f * r, n, saw, cut, .7, key=k), 13, n, .4) * env(n, .12, .5)[:, None]


def epiano(m, d):
    n = int((d + .3) * SR); t = np.arange(n, dtype=np.float32) / SR; w = 2 * np.pi * hz(m) * t
    x = np.sin(w + 1.6 * np.exp(-t / .25) * np.sin(w)) + .25 * np.exp(-t / .05) * np.sin(w * 7)
    trem = .16 * np.sin(2 * np.pi * 4.5 * t)
    return np.stack([x * (1 + trem), x * (1 - trem)], 1) * .6 * env(n, .003, .3, .7, .15)[:, None]


def piano(m, d):
    n = int((d + .12) * SR); f = hz(m); t = np.arange(n, dtype=np.float32) / SR
    out = np.zeros((n, 2), np.float32)
    for k in range(1, 15):
        fk = f * k * np.sqrt(1 + .0004 * k * k)
        if fk > 11000:
            break
        a = np.exp(-t * (1.6 + .55 * k)) * k ** -1.15
        for side, r in ((0, 1.0006), (1, .9994)):
            out[:, side] += a * np.sin(2 * np.pi * fk * r * t)
    out += (filt(noise(n, "hammer"), "low", 2500) * np.exp(-t / .006) * .4)[:, None]
    return out * .8 * env(n, .001, .12)[:, None]


def organ(m, d):
    n = int((d + .03) * SR); f = hz(m)
    x = additive(f, n, lambda k: {1: 1, 2: .7, 3: .5, 4: .3, 6: .2, 8: .12}.get(k, 0))
    return np.tanh(x * .9) * .6 * env(n, .002, .03, .15, .6)


def brass(m, d):
    n = int((d + .06) * SR); f = hz(m); t = np.arange(n, dtype=np.float32) / SR
    cut = 700 + 3600 * np.minimum(1, t / .045) * (.55 + .45 * np.exp(-t / .18))
    bend = 2 ** (-.6 / 12 * np.exp(-t / .03))
    return wide(lambda r, k: additive(f * r, n, saw, cut, .9, bend=bend, key=k), 7, n, .5) \
        * env(n, .018, .06, .5, .75)[:, None]


def marimba(m, d):
    n = int(.5 * SR); t = np.arange(n, dtype=np.float32) / SR; w = 2 * np.pi * hz(m) * t
    return (np.sin(w) * np.exp(-t / .13) + .4 * np.sin(3.93 * w) * np.exp(-t / .035)
            + .2 * np.sin(9.2 * w) * np.exp(-t / .012)) * env(n, .001, .05)


def pluck(m, d):
    n = int((d + .15) * SR); f = hz(m)
    return wide(lambda r, k: additive(f * r, n, saw, sweep(n, 5200, 350, .06), 1.4, key=k), 8, n, .6) \
        * env(n, .002, .15, .16, .12)[:, None]


VOWEL = dict(a=(730, 1150, 2500), o=(480, 850, 2400), i=(300, 2150, 2900), e=(540, 1800, 2500), u=(320, 760, 2300))


def talk(m, d, v="oa"):
    """Robot voice: a buzz through moving vowel resonances."""
    n = int((d + .06) * SR); f = hz(m); g = np.linspace(0, 1, n, dtype=np.float32) ** .7
    t = np.arange(n, dtype=np.float32) / SR
    ph = 2 * np.pi * f * (t + .0012 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t / .3))
    out = np.zeros(n, np.float32)
    for k in range(1, int(5000 / f)):
        a = 0
        for p, q, w, lv in zip(VOWEL[v[0]], VOWEL[v[-1]], (90, 130, 220), (1, .75, .4)):
            a = a + lv / (1 + ((k * f - (p + (q - p) * g)) / w) ** 2)
        out += (a + .03) * np.sin(ph * k) * k ** -.15
    return np.tanh(out * .9) * .8 * env(n, .012, .06)


def _guitar(notes, d, cutoff, decay, sustain, drive):
    n = int((d + .02) * SR); sides = []
    for side in (1, 2):
        x = np.zeros(n, np.float32)
        for i, m in enumerate(notes):
            r = 2 ** (((-1) ** (side + i)) * 4 / 1200)
            x += additive(hz(m) * r, n, saw, sweep(n, cutoff, cutoff * .45, decay), .9, key=side * 10 + i)
        x = filt(x * env(n, .002, .02, decay, sustain), "high", 90, 1)
        x = np.tanh(x * drive) + .25 * np.tanh(x * drive * 3)
        x = filt(filt(x, "low", 4300, 4), "high", 95)          # speaker cabinet
        sides.append(x + .45 * filt(x, "band", (1500, 3200), 1))
    return np.stack(sides, 1) * .5


def chug(notes, d):
    return _guitar(notes, min(d, .16), 1300, .06, .12, 3.5)


def crunch(notes, d):
    return _guitar(notes, d, 4200, .9, .6, 5)


def solo(m, d):
    n = int((d + .1) * SR); t = np.arange(n, dtype=np.float32) / SR
    bend = 2 ** (-1.0 / 12 * np.exp(-t / .035)) * (1 + .006 * np.sin(2 * np.pi * 5.8 * t) * np.minimum(1, t / .3))
    x = np.tanh(additive(hz(m), n, saw, sweep(n, 3800, 2200, .5), 1.0, bend=bend) * 4)
    return filt(x, "low", 4200, 3) * .55 * env(n, .005, .1)


def chank(notes, d):
    """Muted wah-guitar chop."""
    n = int(.09 * SR)
    x = sum(additive(hz(m), n, saw, key=i) for i, m in enumerate(notes)) + .5 * noise(n, "chank", notes)
    x = np.tanh(filt(filt(x.astype(np.float32), "band", (700, 2600), 1), "high", 300) * 1.5)
    return x * env(n, .001, .02, .03, .05)


def hit(notes, d):
    """Chopped chord sample: short, gritty, low sample rate."""
    n = int((min(d, .22) + .02) * SR)
    x = sum(additive(hz(m) * r, n, saw, sweep(n, 4200, 900, .07), 1.0, key=i * 3 + j)
            for i, m in enumerate(notes) for j, r in enumerate((.996, 1.004)))
    x = np.tanh(x * .8) * env(n, .001, .015, .1, .2)
    return np.repeat(x[::3], 3)[:n]


CHORDAL = {chug, crunch, chank, hit}


# ---------------------------------------------------------------- drums
def _t(sec):
    n = int(sec * SR)
    return n, np.arange(n, dtype=np.float32) / SR


def _tone(sec, hi, lo, drop, decay):
    n, t = _t(sec)
    return np.sin(2 * np.pi * np.cumsum(lo + (hi - lo) * np.exp(-t / drop)) / SR).astype(np.float32) * np.exp(-t / decay)


def _hiss(sec, kind, fc, decay, key, order=2):
    n, t = _t(sec)
    return filt(noise(n, key), kind, fc, order) * np.exp(-t / decay)


def _metal(sec, base, decay, key, hp):
    n, t = _t(sec)
    x = sum(np.sign(np.sin(2 * np.pi * base * r * t + i)) for i, r in enumerate((2, 3.01, 4.16, 5.43, 6.79, 8.21)))
    return filt((x / 6 + .6 * noise(n, key)).astype(np.float32), "high", hp, 3) * np.exp(-t / decay)


def _mix(*parts):
    out = np.zeros(max(len(p) for p in parts), np.float32)
    for p in parts:
        out[:len(p)] += p
    return out * env(len(out), .0003, .01)


def _clap():
    n, t = _t(.3); x = filt(noise(n, "clap"), "band", (900, 3800)); e = np.exp(-t / .07) * .6
    for s in (0, .011, .022):
        e = e + (t >= s) * np.exp(-np.maximum(0, t - s) / .005)
    return x * e * .9


def _scratch(up):
    n, t = _t(.17)
    shape = np.sin(np.pi * t / .17) ** .6; f = 350 + 1500 * (shape if up else shape[::-1] ** 2)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = np.tanh(3 * np.sin(ph) + 1.5 * np.sin(ph * 1.51)) * .5 + filt(noise(n, "scr"), "band", (1200, 5000)) * .5
    return (x * shape * (.4 + .6 * (np.sin(2 * np.pi * t * (18 if up else 24)) > -.3))).astype(np.float32) * env(n, .003, .01)


def _riser():
    n, t = _t(3.4); g = t / 3.4
    hiss = noise(n, "rise")
    x = filt(hiss, "band", (500, 1500)) * (1 - g) + filt(hiss, "band", (2500, 7000)) * g
    return x * g ** 2 * .8 * env(n, .01, .01)


DRUMS = {
    "kick": lambda: np.tanh(1.7 * _mix(_tone(.38, 220, 60, .028, .16), .25 * _hiss(.02, "high", 2000, .004, "k"))),
    "boom": lambda: np.tanh(1.8 * _mix(_tone(.7, 160, 53, .04, .3), .2 * _hiss(.02, "high", 1500, .004, "b"))),
    "rock": lambda: np.tanh(2.0 * _mix(_tone(.24, 190, 56, .018, .085), .5 * _hiss(.02, "high", 2600, .005, "r"))),
    "snare": lambda: np.tanh(1.5 * _mix(.8 * _tone(.2, 300, 185, .02, .07), .9 * _hiss(.28, "high", 1400, .075, "s"))),
    "crack": lambda: np.tanh(2.2 * _mix(.9 * _tone(.22, 380, 205, .02, .08), 1.0 * _hiss(.35, "high", 900, .1, "c"))),
    "rim": lambda: _mix(_tone(.06, 900, 780, .01, .012), .5 * _hiss(.03, "high", 3000, .006, "rim")),
    "clap": _clap,
    "hat": lambda: _metal(.08, 420, .022, "h", 7000),
    "open": lambda: _metal(.35, 420, .13, "h", 6500),
    "ride": lambda: _metal(.7, 510, .28, "ride", 5500) * .7,
    "crash": lambda: _mix(_metal(2.2, 370, .65, "cr", 3800), .5 * _hiss(2.2, "high", 3000, .5, "cr2")),
    "shaker": lambda: _hiss(.1, "high", 5500, .03, "sh") * env(int(.1 * SR), .018, .02),
    "conga": lambda: _mix(_tone(.3, 260, 205, .012, .1), .25 * _hiss(.03, "band", (800, 3000), .008, "cg")),
    "tumba": lambda: _mix(_tone(.4, 185, 138, .015, .14), .2 * _hiss(.03, "band", (600, 2200), .01, "tb")),
    "slap": lambda: _mix(.7 * _tone(.1, 420, 330, .01, .03), .8 * _hiss(.08, "band", (1200, 4500), .018, "sl")),
    "timbale": lambda: _mix(_tone(.35, 480, 415, .01, .1), .35 * _tone(.3, 1180, 1120, .01, .07), .2 * _hiss(.05, "high", 2500, .01, "ti")),
    "clave": lambda: _tone(.09, 2350, 2300, .01, .022),
    "cowbell": lambda: filt(np.tanh(2 * (_tone(.28, 562, 560, .01, .07) + _tone(.28, 846, 844, .01, .07))), "band", (500, 4000)),
    "tom": lambda: np.tanh(1.5 * _mix(_tone(.45, 210, 105, .05, .16), .2 * _hiss(.03, "band", (500, 2500), .01, "tm"))),
    "floor": lambda: np.tanh(1.6 * _mix(_tone(.6, 150, 68, .06, .22), .2 * _hiss(.03, "band", (400, 2000), .01, "fl"))),
    "bin": lambda: filt(np.tanh(1.5 * sum(a * _tone(.5, f, f, 1, d) for f, a, d in  # struck scrap metal
                    ((317, 1, .09), (743, .8, .12), (1129, .7, .07), (1871, .5, .1), (2657, .4, .05), (3691, .3, .04)))
                    + .6 * np.pad(_hiss(.06, "high", 1500, .015, "bin"), (0, int(.5 * SR) - int(.06 * SR)))), "high", 250),
    "scrup": lambda: _scratch(True),
    "scrdn": lambda: _scratch(False),
    "riser": _riser,
}


@lru_cache(None)
def drum(name):
    """Drums are played back like handheld-console samples: half sample rate, 8 bit."""
    x = np.asarray(DRUMS[name](), np.float32)
    x = filt(x / np.abs(x).max(), "low", 9500)
    x = np.repeat(x[::2], 2)[:len(x)]
    return (np.round(x * 127) / 127).astype(np.float32)


@lru_cache(None)
def tone(inst, note, ms, extra):
    x = inst(note, ms / 1000, *extra)
    x = x if x.ndim == 2 else np.stack([x, x], 1)
    return x.astype(np.float32)


# ---------------------------------------------------------------- phrase helpers
def note_name(m):
    return ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"][m % 12] + str(m // 12 - 1)


def figure(roots, pattern):
    """Bass figure: one root per bar, pattern in semitones above it ('0/2 _/2 12/4 ...').
    A pattern of several bars is cycled along the roots."""
    bars = pattern.split("|"); out = []
    for i, root in enumerate(roots.split()):
        out.append(" ".join("-/" + t.split("/")[1] if t[0] == "_" else
                            note_name(midi(root) + int(t.split("/")[0])) + "/" + t.split("/")[1]
                            for t in bars[i % len(bars)].split()))
    return " | ".join(out)


def comp(chords, pattern):
    """Chord figure: one chord per bar; x = whole chord, a b c d = its notes from low to high."""
    bars = pattern.split("|"); out = []
    for i, chord in enumerate(chords.split()):
        notes = chord.split("+"); toks = []
        for t in bars[i % len(bars)].split():
            p, length = t.split("/")
            p = "-" if p == "_" else chord if p == "x" else "+".join(notes["abcdef".index(q)] for q in p.split("+"))
            toks.append(p + "/" + length)
        out.append(" ".join(toks))
    return " | ".join(out)


def power(riff):
    """Guitar riff 'D2/1c F2/3h -/2': root/length, c = palm-muted, h = held. Returns both layers."""
    layers = {"c": [], "h": []}
    for t in riff.split():
        if t == "|":
            layers["c"].append(t); layers["h"].append(t); continue
        root, length = t.rstrip("ch").split("/")
        for kind, layer in layers.items():
            if t.endswith(kind):
                m = midi(root); layer.append(f"{root}+{note_name(m + 7)}+{note_name(m + 12)}/{length}")
            else:
                layer.append("-/" + length)
    return " ".join(layers["c"]), " ".join(layers["h"])


# ---------------------------------------------------------------- song
class Song:
    def __init__(self, bpm, bars, swing=0.0, tone=None, width=-28):
        """swing: how late the off 16ths are, as a share of a 16th (.33 = triplet shuffle).
        tone: target balance of the 20 bands of measure.tone_balance; width: target width in dB."""
        self.tone, self.width = tone, width
        self.bars, self.step, self.swing = bars, 60 / bpm / 4 * SR, swing
        self.n = round(bars * 16 * self.step)
        self.tracks, self.fx, self.kicks = {}, {}, []

    def track(self, name, level, pan=0.0, echo=0.0, verb=0.0, duck=0.0, hp=None):
        """Declare a mixer channel. level is the loudness (LUFS) the channel is set to while it
        plays; pan -1..1; echo/verb are send levels; duck = dip under the kick; hp = high pass."""
        self.fx[name] = (level, pan, echo, verb, duck, hp)

    def _put(self, name, step, x, vel):
        whole = int(np.floor(step))
        pos = round((step + (self.swing if whole % 2 else 0)) * self.step) % self.n
        buf = self.tracks.setdefault(name, np.zeros((self.n, 2), np.float32))
        x = x * vel if x.ndim == 2 else np.stack([x, x], 1) * vel
        while len(x):                                      # wrap tails to the start of the loop
            k = min(len(x), self.n - pos)
            buf[pos:pos + k] += x[:k]
            x, pos = x[k:], 0

    def play(self, name, inst, notes, bars, vel=1.0, shift=0, gate=.92, extra=()):
        """notes: 'E4/2 -/2 A3+C4/4' (names, '+' for chords, '/length in 16ths', '-' rest, '!' accent).
        The phrase starts at every bar in bars."""
        for i, bar in enumerate(notes.split("|")):
            total = sum(float(tok.split("/")[1]) for tok in bar.split())
            assert total == 16, f"{name}: bar {i + 1} of a phrase has {total} sixteenths: {bar}"
        at = 0
        for token in notes.replace("|", " ").split():
            pitch, length = token.split("/"); length = float(length)
            if pitch[0] != "-":
                v = vel * (1.2 if pitch[-1] == "!" else 1.0)
                ms = round(length * gate * self.step / SR * 1000)
                ms_notes = tuple(midi(p) + shift for p in pitch.rstrip("!").split("+"))
                sounds = [tone(inst, ms_notes, ms, extra)] if inst in CHORDAL else [tone(inst, m, ms, extra) for m in ms_notes]
                for b in bars:
                    for x in sounds:
                        self._put(name, b * 16 + at, x, v)
            at += length

    def beat(self, name, sound, pattern, bars, vel=1.0):
        """pattern: X accent, x hit, o ghost, . rest; spaces ignored; may be several bars long.
        It restarts at every bar in bars."""
        pattern = pattern.replace(" ", "")
        assert len(pattern) % 16 == 0, (name, pattern)
        r = rng(name, sound, pattern)
        for b in bars:
            for i, c in enumerate(pattern):
                if c != ".":
                    v = {"X": 1.15, "x": .9, "o": .4}[c] * r.uniform(.93, 1.05)
                    self._put(name, b * 16 + i, drum(sound), v * vel)
                    if sound in ("kick", "boom", "rock") and c != "o":
                        self.kicks.append(b * 16 + i)

    # --- mixdown, all circular
    def _around(self, x, fn, lead_in):
        lead_in = min(lead_in, self.n)
        return fn(np.concatenate([x[-lead_in:], x]))[lead_in:lead_in + self.n]

    def _duck(self):
        g = np.zeros(self.n, np.float32); m = int(.22 * SR)
        shape = np.minimum(1, np.arange(m) / 90) * np.linspace(1, 0, m) ** 1.5
        for s in set(self.kicks):
            i = (round(s * self.step) + np.arange(m)) % self.n
            g[i] = np.maximum(g[i], shape)
        return g[:, None]

    def render(self, target=-14.0, ceiling=-1.8, verb_seconds=1.5):
        dry = np.zeros((self.n, 2), np.float32); echo, verb = dry.copy(), dry.copy()
        duck = self._duck()
        for name, buf in self.tracks.items():
            level, pan, e, v, d, hp = self.fx[name]
            if hp:
                buf = self._around(buf, lambda x: filt(x, "high", hp), SR // 4)
            gain = 10 ** ((level - lufs(buf, SR)) / 20)
            buf = buf * np.array([min(1, 1 - pan), min(1, 1 + pan)], np.float32) * gain
            if d:
                buf = buf * (1 - d * duck)
            dry += buf
            if e: echo += buf * e
            if v: verb += buf * v
        # Ping-pong echo on dotted eighths.
        wet = np.zeros_like(echo); echo = self._around(echo, lambda x: filt(filt(x, "low", 3800), "high", 300), SR)
        for i in range(1, 6):
            tap = np.roll(echo, round(i * 3 * self.step), axis=0) * .5 ** i
            wet += tap[:, ::-1] if i % 2 else tap
        # Reverb: decaying filtered noise, different on each side.
        m = int(verb_seconds * SR); tail = np.exp(-np.arange(m) / SR / (verb_seconds / 5))
        ir = np.stack([filt(filt(noise(m, "verb", s), "low", 5500), "high", 250) * tail for s in (0, 1)], 1)
        ir[:int(.012 * SR)] = 0
        ir /= np.sqrt((ir ** 2).sum(axis=0))
        wet += self._around(verb + wet * .3, lambda x: oaconvolve(x, ir.astype(np.float32), axes=0), m)
        x = self._around(dry + wet, lambda y: filt(y, "high", 30), SR)
        return self.master(self.colour(x), target, ceiling)

    def colour(self, x):
        """Narrow the stereo image and steer the overall tone to the song's target balance."""
        mid, side = x.mean(axis=1, keepdims=True), (x[:, :1] - x[:, 1:]) / 2
        side = side * min(1, 10 ** ((self.width - width_db(x)) / 20))
        x = np.concatenate([mid + side, mid - side], 1)
        if self.tone is None:
            return x
        centre = 40 * 400 ** ((np.arange(20) + .5) / 20); total = np.zeros(20); y = x
        for _ in range(2):                                # second pass mops up what the filter smeared
            total = np.clip(total + np.array(self.tone) - tone_balance(y, SR), -14, 9)
            total -= total[:10].mean()
            gain = 10 ** (total / 20)
            eq = firwin2(8191, np.r_[0, 25, centre, SR / 2], np.r_[0, gain[0] * .5, gain, gain[-1] * .5], fs=SR)
            y = np.roll(self._around(x, lambda v: oaconvolve(np.pad(v, ((0, 8190), (0, 0))), eq[:, None], axes=0)[:len(v)], 8191), -4095, axis=0)
        return y

    def master(self, x, target, ceiling):
        """Gentle saturation, then a look-ahead limiter, repeated until loudness lands on target."""
        x = x * 10 ** ((target - lufs(x, SR)) / 20); push = 1.0; top = 10 ** (ceiling / 20)
        for _ in range(8):
            y = np.tanh(x * push * .8) / .8
            w = int(.004 * SR)
            need = maximum_filter1d(np.abs(y).max(axis=1), 2 * w + 1, mode="wrap")
            gain = uniform_filter1d(np.minimum(1, top / (need + 1e-9)), w, mode="wrap")
            y = y * gain[:, None]
            y = y * 10 ** (-max(0, true_peak_db(y) - ceiling) / 20)
            miss = target - lufs(y, SR)
            if abs(miss) < .1:
                break
            push *= 10 ** (miss * 1.3 / 20)
        return y
