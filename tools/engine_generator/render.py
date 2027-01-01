"""Renders every engine's loops to a work folder: py render.py <work folder> <project> [part parts]
build.gd then packs them into Audio/Engines, one file per car."""
import json
import pathlib
import re
import sys

import numpy as np
import soundfile as sf

from engines import ENGINES
from synth import OUT, loop, rng, speeds

LENGTH_ON = [2.4, 1.8, 1.4, 1.2, 1.1, 1.1]      # s; slow ones longer, so the unevenness doesn't repeat audibly
LENGTH_OFF = [1.8, 1.2, 1.0]
FAR = (1, 4)                                     # the loops other cars use; police have no others


def number(text, key, other):
    m = re.search(r"\b" + key + r"\s*=\s*([\d.]+)", text)
    return float(m[1]) if m else other


def save(path, y):
    peak = float(np.abs(y).max())
    sf.write(path, y / peak * 0.92, OUT, subtype="PCM_16")
    return round(20 * np.log10(peak / 0.92), 2)


def extras(work):
    """Things that don't belong to one engine: turbo whistle, its dump valve and exhaust pops."""
    info = {}
    n = OUT * 2
    t = np.arange(n) / OUT
    f = np.fft.rfftfreq(n, 1 / OUT)
    r = rng("extras")
    air = np.fft.irfft(np.fft.rfft(r.standard_normal(n)) * (np.exp(-0.5 * ((f - 5200) / 900) ** 2) + 0.25 * np.exp(-0.5 * ((f - 2600) / 900) ** 2)), n)
    wob = np.sin(2 * np.pi * 3 * t) * 0.6
    tone = np.sin(2 * np.pi * 5200 * t + wob) + 0.4 * np.sin(2 * np.pi * 7800 * t + 1.3 * wob)
    save(work / "spool.wav", tone * 0.5 + air / air.std() * 0.45)
    n = int(OUT * 0.55)
    t = np.arange(n) / OUT
    hiss = r.standard_normal(n)
    out = np.zeros(n)
    low = band = 0.0
    for i in range(n):                                    # a band-pass falling in pitch as the pressure goes
        fc = 1100 + 3600 * np.exp(-t[i] * 7)
        g = 2 * np.sin(np.pi * fc / OUT)
        low += g * band
        band += g * (hiss[i] - low - 0.7 * band)
        out[i] = band
    save(work / "dump.wav", out * np.minimum(t / 0.006, 1) * np.exp(-t * 8.5) * np.minimum((t[-1] - t) / 0.03, 1))
    for k in range(3):
        n = int(OUT * 0.22)
        t = np.arange(n) / OUT
        bang = np.exp(-t / 0.0035) * r.standard_normal(n) * 0.8 + np.exp(-t / 0.018) * np.sin(2 * np.pi * (105 + 30 * k) * t) + 0.35 * np.exp(-t / 0.03) * np.sin(2 * np.pi * (320 + 70 * k) * t + 1)
        bang = np.tanh(2.2 * bang) * np.minimum(t / 0.0006, 1) * np.minimum((t[-1] - t) / 0.03, 1)
        save(work / f"pop{k}.wav", np.convolve(bang, np.hanning(7) / 3.0, "same"))


def main():
    work = pathlib.Path(sys.argv[1])
    cars = pathlib.Path(sys.argv[2]) / "Cars"
    part, parts = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (0, 1)
    work.mkdir(parents=True, exist_ok=True)
    if part == 0:
        extras(work)
    for name, spec in list(ENGINES.items())[part::parts]:
        scene = (cars / f"{name}.tscn").read_text(encoding="utf-8")
        script = re.search(r'type="Script"[^\n]*path="res://Cars/([^"]+\.gd)"', scene)[1]
        text = (cars / script).read_text(encoding="utf-8")
        idle, top = number(text, "idle_rpm", 900.0), number(text, "max_rpm", 6500.0)
        if spec.get("diesel"):
            idle = min(idle, 850.0)
        sets = {}
        police = name.startswith("police_")
        for load, lengths in ((1, LENGTH_ON), (0, LENGTH_OFF)):
            row = []
            if police and not load:
                continue
            for k, rpm in enumerate(speeds(idle, top, len(lengths))):
                if police and k not in FAR:
                    continue
                y, rpm = loop(name, spec, rpm, load, lengths[k], top, idle)
                file = f"{name}_{'on' if load else 'off'}{k}.wav"
                row.append([file, rpm, save(work / file, y)])
            sets["on" if load else "off"] = row
        sets.update(turbo=spec.get("turbo", 0.0), dump=spec.get("blow", 0.0), pops=spec.get("pops", 0.0), diesel=bool(spec.get("diesel")))
        (work / f"{name}.json").write_text(json.dumps(sets))


main()
