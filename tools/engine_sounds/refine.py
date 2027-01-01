"""Builds each car's engine sound out of the recordings in recordings/:
    py refine.py <work folder> <project folder> [part parts]
build.gd then packs the result into Audio/Engines. Needs numpy, scipy and soundfile.

Played as they are, the recordings sound like a hair dryer: nearly all of them is rushing air,
with hardly any beat. So only their tone is used. It is turned into the sharp hit of a single
firing, and the air is let through only while a cylinder is blowing. Those hits are laid out the
way this car's engine fires (engines.py): in its firing order, as far apart as its crank sets
them, each bank down its own exhaust and each cylinder through its own length of pipe. So a
cross-plane V8 gallops, a boxer thuds in pairs and a V12 sings."""
import json
import pathlib
import re
import sys
import zlib

import numpy as np
import soundfile as sf
from scipy.fft import next_fast_len, prev_fast_len
from scipy.ndimage import gaussian_filter1d
from scipy.signal import resample_poly

from engines import ENGINES, HALF, LAYOUTS, ODD

HERE = pathlib.Path(__file__).parent
SR = 24000
SECONDS = {"on": (3.0, 2.6, 2.4), "off": (2.4, 2.0, 1.8)}    # loops at idle, half way and near the red line
PLAYED = (0.78, 0.95, 1.15)                                  # a hotter, faster exhaust sounds higher


def recording(name):
    y, sr = sf.read(HERE / "recordings" / f"{name}.mp3")
    return (y if y.ndim == 1 else y.mean(1)), sr


def rms(x):
    return np.sqrt(np.mean(x ** 2)) + 1e-12


def steady(y, sr, start, end, guess, per_second, harmonics):
    """Cuts out start..end and evens its pitch and level out. guess: the firing note (Hz) along the way."""
    at = np.arange(start + 0.15, end - 0.15, 0.05)
    half = int(sr * 0.15)
    found, sure = [], []
    for t in at:
        i = int(t * sr)
        s = y[i - half:i + half] * np.hanning(2 * half)
        size = 1 << 17
        mag = np.log(np.abs(np.fft.rfft(s, size)) + 1e-6)
        here = np.interp(t, *guess)
        tries = here * np.linspace(0.95, 1.05, 161)
        pick = lambda h: mag[np.rint(np.outer(tries, h) * size / sr).astype(int)].mean(1)
        score = pick(harmonics) - pick(harmonics + 0.5)
        found.append(tries[score.argmax()])
        sure.append(max(score.max(), 0.05) ** 2)
    found, sure = np.array(found), np.array(sure)
    for _ in range(4):                                   # a smooth curve through it, leaving out the misses
        curve = np.polynomial.Polynomial.fit(at, found, 4, w=sure)
        sure = sure * (np.abs(found / curve(at) - 1) < 0.02) + 1e-4
    i0, i1 = int((start + 0.15) * sr), int((end - 0.15) * sr)
    note = curve(np.arange(i0, i1) / sr)
    phase = np.cumsum(note) / sr                         # firings so far
    flat = np.interp(np.arange(0, phase[-1], per_second / sr), phase, np.arange(i0, i1))
    part = np.interp(flat, np.arange(len(y)), y)
    level = np.sqrt(gaussian_filter1d(part ** 2, sr * 0.25))
    part = part / level
    good = np.mean(np.abs(found / curve(at) - 1) < 0.02)
    print(f"  note {note[0]:.1f} -> {note[-1]:.1f} Hz, {good:.0%} of it found on the curve, {len(part) / sr:.1f} s")
    part = resample_poly(part, SR // 100, sr // 100)
    return part[:prev_fast_len(len(part), True)]


class Tone:
    """What a recorded car sounds like, without its beat: its spectrum, and its rush of air."""

    def __init__(self, wave):
        self.air = wave
        self.size = 1 << 15
        pieces = [wave[i:i + self.size // 4] * np.hanning(self.size // 4) for i in range(0, len(wave) - self.size // 4, self.size // 8)]
        power = np.mean([np.abs(np.fft.rfft(p, self.size)) ** 2 for p in pieces], 0)
        f = np.fft.rfftfreq(self.size, 1 / SR)
        grid, db = octaves(power, f, 0.16)
        self.db = np.interp(np.log2(np.maximum(f, 30)), grid, db)
        self.f = f

    def hit(self, speed, tilt, n):
        """The shortest, sharpest sound with this tone: every frequency starts at once. n: length of the loop."""
        db = np.interp(self.f / speed, self.f, self.db) + tilt(np.maximum(self.f, 20.0))
        logs = np.fft.irfft(db / 20 * np.log(10))
        half = len(logs) // 2
        logs[1:half] *= 2
        logs[half + 1:] = 0
        wave = np.fft.irfft(np.exp(np.fft.rfft(logs)))[:min(half, n)]
        full = np.zeros(n)
        full[:len(wave)] = wave * np.exp(-np.arange(len(wave)) / (0.035 * SR))
        return np.fft.rfft(full / np.sqrt(np.sum(full ** 2)))


def whistle():
    """A turbo's thin whistle, filtered out of the recording of one."""
    y, sr = recording("turbo")
    part = resample_poly(y[int(0.9 * sr):int(2.3 * sr)], SR // 100, sr // 100)
    f = np.fft.rfftfreq(len(part), 1 / SR)
    thin = np.exp(-0.5 * (np.log2(np.maximum(f, 1) / 4300) / 0.015) ** 2)
    part = np.fft.irfft(np.fft.rfft(part) * thin, len(part))
    part = part / np.sqrt(gaussian_filter1d(part ** 2, SR * 0.03) + 1e-15)
    fade = int(0.3 * SR)
    out = part[:-fade].copy()
    w = np.sin(np.linspace(0, np.pi / 2, fade))
    out[:fade] = out[:fade] * w + part[-fade:] * np.sqrt(1 - w ** 2)
    return np.clip(out * 0.16, -1, 1)


def sources():
    y, sr = recording("petrol")
    petrol = steady(y, sr, 7.05, 13.65, ([7.4, 8.6, 9.7, 10.8, 12.0, 13.1], np.array([194, 206, 218.5, 230, 241, 250]) / 3), 73.0, np.arange(1, 9))
    y, sr = recording("diesel")
    diesel = steady(y, sr, 12.0, 18.0, ([0, 40], [28.45, 28.45]), 28.45, np.arange(4, 16))
    return Tone(petrol), Tone(diesel)


def tone(f, e):
    """The car's tone as a gain for each frequency."""
    hz = np.maximum(f, 1.0)
    db = e["bass"] / (1 + (hz / 130.0) ** 3) + e["bright"] * np.clip(np.log2(hz / 900.0), 0, 3)
    for centre, gain in e["voice"]:
        db = db + 1.3 * gain * np.exp(-0.5 * (np.log2(hz / centre) / 0.3) ** 2)
    return 10 ** (db / 20)


def octaves(power, f, width=0.45):
    """The broad shape of a spectrum, in dB."""
    grid = np.arange(np.log2(30), np.log2(SR / 2), 1 / 12)
    which = np.digitize(np.log2(np.maximum(f, 31)), grid) - 1
    have = np.bincount(which, power, len(grid)) / np.maximum(np.bincount(which, minlength=len(grid)), 1)
    ok = np.flatnonzero(have > 0)
    have = np.interp(np.arange(len(grid)), ok, have[ok])
    return grid, 10 * np.log10(gaussian_filter1d(have, 12 * width, mode="nearest") + 1e-15)


def impulses(n, times, levels):
    out = np.zeros(n)
    times = np.mod(times, n)
    i = np.floor(times).astype(int)
    np.add.at(out, i % n, levels * (1 - times + i))
    np.add.at(out, (i + 1) % n, levels * (times - i))
    return out


def engine(name, e, source, rpm, step, throttle, seconds, revs):
    r = np.random.default_rng(zlib.crc32(f"{name} {step} {throttle}".encode()))
    own = np.random.default_rng(zlib.crc32(name.encode()))               # the same at every speed
    order, gaps, sides = LAYOUTS[e["layout"]]
    order = [int(c) for c in order.split("-")]
    cylinders = len(order)
    gaps = [gaps[i % len(gaps)] for i in range(cylinders)]
    angles = np.cumsum([0] + gaps[:-1]).astype(float)
    if sides == ODD:
        bank = [(c + 1) % 2 for c in order]
    elif sides == HALF:
        bank = [int(c > cylinders / 2) for c in order]
    else:
        bank = [int(c in sides[1]) for c in order]
    # Cylinders sit one behind the other, so their pipes to the collector differ in length.
    row = np.array([(c - 1) // 2 if sides == ODD else (c - 1) % max(cylinders // 2, 1) for c in order], float)
    row /= max(row.max(), 1)

    cycles = max(6, round(seconds * rpm / 120.0))
    n = next_fast_len(round(cycles * 120.0 / rpm * SR), True)
    rpm = cycles * 120.0 * SR / n
    degree = n / (cycles * 720.0)
    f = np.fft.rfftfreq(n, 1 / SR)
    hz = np.maximum(f, 1.0)
    turn = 2j * np.pi * f / SR
    apart = 720.0 / cylinders * degree                   # samples from one firing to the next
    speed = e["size"] * PLAYED[step]
    split, headers = e["split"], e["headers"]
    idle = (1 - revs) ** 2
    surge = 1 + e["lump"] * idle * r.normal(0, 1.0, cycles)

    air = source.air
    at = r.integers(0, len(air) - 1)
    air = np.interp(np.mod(at + np.arange(n) * speed, len(air) - 1), np.arange(len(air)), air)
    air = air / rms(air)

    total = np.zeros(len(f), complex)
    for b in (0, 1):
        sign = 1 if b else -1                            # one bank boomy, the other hard: that is the gallop you hear
        hits, blow = np.zeros(len(f), complex), np.zeros(n)
        for i in range(cylinders):
            if bank[i] != b:
                continue
            low, high = own.normal(0, 0.6 + 2.0 * headers, 2)
            hit = source.hit(speed, lambda x: sign * split * 4.0 * np.exp(-0.5 * (np.log2(x / 650) / 0.7) ** 2)
                             - sign * split * 3.0 * np.exp(-0.5 * (np.log2(x / 190) / 0.6) ** 2)
                             + low * np.exp(-0.5 * (np.log2(x / 330) / 0.4) ** 2) + high * np.exp(-0.5 * (np.log2(x / 1100) / 0.5) ** 2), n)
            when = (np.arange(cycles) * 720 + angles[i] + r.normal(0, 0.7 + 4 * e["lump"] * idle, cycles)) * degree
            when = when + headers * (0.0011 * row[i] + 0.0013 * b) * SR
            strong = (1 - 0.3 * headers * row[i]) * (1 - 0.25 * split * b) * surge * (1 + r.normal(0, 0.07 + 0.5 * e["lump"] * idle, cycles))
            if not throttle:                             # with your foot off, many of them hardly burn
                strong = strong * np.where(r.random(cycles) < 0.25, 0.35, 1.0)
            train = impulses(n, when, np.maximum(strong, 0.08))
            hits += np.fft.rfft(train) * hit
            blow += train
        # Air only rushes while a cylinder is blowing.
        fast, slow = 0.0004 * SR, min(0.22 * apart, 0.006 * SR)
        puff = np.fft.irfft(np.fft.rfft(blow) * (1 / (1 + turn * slow) - 1 / (1 + turn * fast)), n)
        puff = np.maximum(puff, 0)
        rush = np.fft.rfft(air * puff)
        body = np.fft.irfft(hits, n)
        share = e["air"] * (1.0 if throttle else 0.7)
        one = hits / rms(body) + rush / rms(np.fft.irfft(rush, n)) * share
        # Down this bank's own pipe to its tailpipe, and back again, duller each time.
        metres = 1.9 + 0.15 * b * split + 0.6 / speed
        pipe = 1 / (1 + 0.32 / np.sqrt(1 + (f / 800) ** 2) * np.exp(-2j * np.pi * f * 2 * metres / 500.0))
        weight = np.sqrt(max(bank.count(b), 0) / cylinders) * (1 - 0.25 * split * b)
        total += one * pipe * weight * np.exp(-2j * np.pi * f * 0.0004 * split * b)

    gain = tone(f, e) * 10 ** ((2.0 * (revs - 0.5)) * np.clip(np.log2(hz / 900), 0, 3) / 20)
    if e["whine"]:                                       # rotors geared to the crank: a narrow peak that climbs with it
        for turns, share in ((7.0, 1.0), (14.0, 0.7)):
            gain = gain * 10 ** (1.3 * e["whine"] * share * (0.2 + 0.8 * revs) * np.exp(-0.5 * (np.log2(hz / (turns * rpm / 60.0)) / 0.02) ** 2) / 20)
    if not throttle:
        gain = gain * 10 ** (-4.0 * np.clip(np.log2(hz / 400.0), 0, 4) / 20)
    total = total * gain * (hz / 28) ** 2 / (1 + (hz / 28) ** 2)
    out = np.fft.irfft(total, n)
    out = np.tanh(out / rms(out) * 0.55)                 # a loud exhaust flattens its own peaks a little
    if e["diesel"]:                                      # the fuel goes off all at once and the block rings
        knock = np.zeros(n)
        for i in range(cylinders):
            loud = np.maximum(r.normal(1, 0.3, cycles), 0.15) * (1 + own.normal(0, 0.2))
            knock += impulses(n, (np.arange(cycles) * 720 + angles[i] + r.normal(0, 0.6, cycles)) * degree, loud)
        ring = sum(g / (1 + 1j * q * (hz / fc - fc / hz)) for fc, q, g in ((900, 3, .8), (1700, 4, 1), (2700, 5, .8), (4000, 5, .4)))
        knock = np.fft.irfft(np.fft.rfft(knock) * ring * np.exp(0.5j * np.sin(hz / 170)), n)
        out = out + knock / rms(knock) * rms(out) * (0.75 - 0.35 * revs) * (1 if throttle else 0.6)
    heard = np.fft.irfft(np.fft.rfft(out) * (hz / 160) / np.sqrt(1 + (hz / 160) ** 2), n)      # level by ear: count the bass less
    out = out / rms(heard) * 10 ** (-17 / 20)
    return 0.95 * np.tanh(out / 0.95), rpm


def number(text, key, other):
    m = re.search(r"\b" + key + r"\s*=\s*([\d.]+)", text)
    return float(m[1]) if m else other


def main():
    work, cars = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]) / "Cars"
    part, parts = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (0, 1)
    work.mkdir(parents=True, exist_ok=True)
    petrol, diesel = sources()
    if part == 0:
        sf.write(work / "turbo.wav", whistle(), SR, subtype="PCM_16")
    for name, e in list(ENGINES.items())[part::parts]:
        scene = (cars / f"{name}.tscn").read_text(encoding="utf-8")
        script = (cars / re.search(r'type="Script"[^\n]*path="res://Cars/([^"]+\.gd)"', scene)[1]).read_text(encoding="utf-8")
        idle, top = number(script, "idle_rpm", 900.0), number(script, "max_rpm", 6500.0)
        info = dict(loud=e["loud"], turbo=e["turbo"], diesel=e["diesel"], on=[], off=[])
        police = name.startswith("police_")
        for way, lengths in SECONDS.items():
            for step, seconds in enumerate(lengths):
                if police and (way == "off" or step == 0):
                    continue                             # other cars only ever use two of the loops
                revs = (0.0, 0.4, 0.95)[step]
                rpm = idle + (top - idle) * revs
                y, rpm = engine(name, e, diesel if e["diesel"] else petrol, rpm, step, way == "on", seconds, revs)
                sf.write(work / f"{name}_{way}{step}.wav", y, SR, subtype="PCM_16")
                info[way].append([f"{name}_{way}{step}.wav", rpm])
        (work / f"{name}.json").write_text(json.dumps(info))


if __name__ == "__main__":
    main()
