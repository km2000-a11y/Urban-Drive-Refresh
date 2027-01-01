"""Engine sounds worked out from how each engine is built; there are no recordings.

One loop is a whole number of engine cycles at one speed. Every cylinder fires at its own
crank angle and sends a pressure pulse down its own length of header into its bank's pipe,
through the silencer and out. On top come the intake, the valve gear, diesel knock and a
supercharger geared to the crank. Everything is filtered in the frequency domain over the
whole loop, so the end runs into the start without a click.
"""
import zlib

import numpy as np
from scipy.fft import next_fast_len
from scipy.signal import resample_poly

SR = 64000            # worked out at this rate ...
OUT = 32000           # ... and saved at this one
SOUND = 520.0         # m/s in hot exhaust gas

# Crank angle of each firing over the 720 degree cycle, by bank.
SLOT8 = ([0, 270, 450, 540], [90, 180, 360, 630])        # cross-plane V8: 1-8-4-3-6-5-7-2
LAYOUTS = {
    "I4": ([0, 180, 360, 540],),
    "B4": ([0, 180 * 2], [180, 180 * 3]),                # boxer four, 1-3-2-4
    "I5": ([144 * k for k in range(5)],),
    "I6": ([120 * k for k in range(6)],),
    "VR6": ([0, 240, 480], [120, 360, 600]),
    "V6": ([0, 240, 480], [120, 360, 600]),
    "V8": SLOT8,
    "V10": ([144 * k for k in range(5)], [72 + 144 * k for k in range(5)]),
    "V10odd": ([144 * k for k in range(5)], [90 + 144 * k for k in range(5)]),   # 90 and 54 degrees apart
    "V12": ([120 * k for k in range(6)], [60 + 120 * k for k in range(6)]),
}

DEFAULT = dict(
    litres=3.0,
    headers=0.10,     # m: how unequal the cylinders' exhaust runs are
    split=0.3,        # 0 = the banks meet early and even out, 1 = two separate exhausts (burble)
    pipe=3.2,         # m from the manifold to the tailpipe
    ring=0.45,        # how much the pipe rings
    bright=1800.0,    # Hz where the silencer starts to take over on full throttle
    slope=1.6,        # how steeply it does
    rasp=0.3,         # 0..1: hard edge of a loud, thin-walled exhaust (and how loud the car is)
    intake=0.3,       # induction level ...
    plenum=260.0,     # ... and the note of its box, Hz
    trumpet=900.0,    # the note of its runners, Hz
    valves=0.06,      # tappets, chains, injectors
    lump=0.03,        # uneven idle: 0.03 sewing machine, 0.3 racing cam
    hiss=0.12,        # gas noise
    blower=(),        # (turns per crank turn x lobes, level): supercharger whine
    diesel=0.0,       # knock
    body=90.0,        # Hz: the boom that gives the engine its size
    cam=0.0,          # rpm where a second, wilder cam takes over
)


def rng(*key):
    return np.random.default_rng(zlib.crc32(repr(key).encode()))


def _bell(f, centre, width, gain):
    return 1.0 + gain * np.exp(-0.5 * (np.log2(np.maximum(f, 1.0) / centre) / width) ** 2)


def _impulses(n, times, levels):
    out = np.zeros(n)
    t = np.mod(np.asarray(times), n)
    i = np.floor(t).astype(int)
    part = t - i
    np.add.at(out, i % n, levels * (1 - part))
    np.add.at(out, (i + 1) % n, levels * part)
    return out


def loop(name, spec, rpm, load, seconds, top_rpm, idle_rpm):
    """One seamless loop, as a float array at OUT, and the speed it ended up at."""
    p = {**DEFAULT, **spec}
    r = rng(name, int(rpm), load)
    fixed = rng(name)                                    # what belongs to this engine, whatever the speed
    cycles = max(4, round(seconds * rpm / 120.0))
    n_out = next_fast_len(round(cycles * 120.0 / rpm * OUT))
    rpm = cycles * 120.0 * OUT / n_out                   # a hair slower, and much quicker to work out
    n = n_out * SR // OUT
    per_deg = n / (cycles * 720.0)
    f = np.fft.rfftfreq(n, 1.0 / SR)
    w = 2j * np.pi * f
    revs = min(max((rpm - idle_rpm) / max(top_rpm - idle_rpm, 1.0), 0.0), 1.0)
    banks = LAYOUTS[p["layout"]]
    wild = p["cam"] and rpm > p["cam"]

    # --- Exhaust ---
    # Cylinders never burn twice the same; least of all at idle with a big cam.
    uneven = p["lump"] * (1.0 - revs) ** 2 + 0.035 + (0.10 if load < 0.5 else 0.0)
    breath = 1.0 + p["lump"] * 0.9 * (1.0 - revs) ** 3 * np.sin(2 * np.pi * np.arange(cycles) * max(1, round(cycles / 6)) / cycles)
    pulses = []
    gas = np.zeros(n)
    runs = [fixed.uniform(-1, 1, len(b)) for b in banks]
    own = [fixed.normal(0, 0.05, len(b)) for b in banks]
    for b, angles in enumerate(banks):
        times, levels = [], []
        for c, angle in enumerate(angles):
            delay = (0.45 + p["headers"] * (1 + runs[b][c])) / SOUND * SR
            if p["layout"] == "B4" and b == 1:
                delay += p["headers"] * 2.4 / SOUND * SR    # one side's pipe crosses under the engine
            if p["layout"] == "VR6" and b == 1:
                delay += 0.16 / SOUND * SR
            at = (np.arange(cycles) * 720.0 + angle + r.normal(0, 2.5 * uneven * 4, cycles)) * per_deg + delay
            times.append(at)
            levels.append(np.maximum(breath * (1 + own[b][c] + r.normal(0, uneven, cycles)), 0.05))
        pulses.append(_impulses(n, np.concatenate(times), np.concatenate(levels)))

    size = (p["litres"] / sum(len(b) for b in banks) / 0.5) ** 0.5
    open_for = 62.0 / (6.0 * rpm)                         # s: the burst of an opening exhaust valve
    decay = open_for * 0.55 + 0.0009 * size
    attack = (0.00010 if load > 0.5 else 0.00035) * size + open_for * (0.04 if load > 0.5 else 0.14)
    shape = 1.0 / (1 + w * decay) - 1.0 / (1 + w * attack)
    shape *= 1.0 / np.abs(1.0 / (1 + 2j * np.pi * 100 * decay) - 1.0 / (1 + 2j * np.pi * 100 * attack)).max()
    # The pulse runs to the open end and comes back upside down, duller each time.
    back = p["ring"] / (1 + (f / 700.0) ** 2) ** 0.5
    pipes = []
    for b in range(len(banks)):
        length = p["pipe"] * (1 + 0.04 * b)
        res = 1.0 / (1 + back * np.exp(-w * 2 * length / SOUND))
        tail = 1.0 / (1 + 0.5 * back * np.exp(-w * 2 * 0.62 * (1 + 0.1 * b) / SOUND))
        pipes.append(np.fft.irfft(np.fft.rfft(pulses[b]) * shape * res * tail, n))
    if len(pipes) == 2:
        other = np.roll(pipes[1], int(p["split"] * 0.0022 * SR))
        flow = pipes[0] + (1 - 0.55 * p["split"]) * other
    else:
        flow = pipes[0]
    rms = np.sqrt(np.mean(flow ** 2)) + 1e-12
    drive = (0.35 + 2.4 * p["rasp"] * (0.35 + 0.65 * revs)) * (1.0 if load > 0.5 else 0.5) * (1.25 if wild else 1.0)
    x = flow / rms * drive
    steep = np.tanh(x + 0.25 * p["rasp"]) - np.tanh(0.25 * p["rasp"])
    exhaust = steep / (np.sqrt(np.mean(steep ** 2)) + 1e-12)
    # Gas rushing out behind each pulse.
    puff = np.abs(flow) / rms
    gas = np.fft.irfft(np.fft.rfft(r.standard_normal(n) * puff) * (f / 700.0) / (1 + (f / 700.0) ** 2) / (1 + (f / 4500.0) ** 2), n)
    exhaust = exhaust + gas / (np.sqrt(np.mean(gas ** 2)) + 1e-12) * p["hiss"] * (0.35 + 0.9 * revs) * (1.0 if load > 0.5 else 0.7)
    edge = p["bright"] * (0.75 + 0.5 * revs) * (1.0 if load > 0.5 else 0.55) * (1.3 if wild else 1.0)
    silencer = 1.0 / (1 + (f / edge) ** 2) ** (p["slope"] * 0.5)
    silencer = silencer * _bell(f, p["body"], 0.55, 0.9) * (f / 45.0) ** 2 / (1 + (f / 45.0) ** 2)
    silencer *= (1 + (f / 250.0) ** 2) ** 0.2              # a pipe's mouth throws the high notes further
    total = np.fft.rfft(exhaust) * silencer
    total = total / (np.sqrt(np.mean(np.fft.irfft(total, n) ** 2)) + 1e-12)

    def add(signal, level):
        nonlocal total
        spec_ = np.fft.rfft(signal) if np.isrealobj(signal) else signal
        size_ = np.sqrt(np.mean(np.fft.irfft(spec_, n) ** 2)) + 1e-12
        total = total + spec_ / size_ * level

    # --- Intake: every cylinder gulps once a cycle; the box and runners give it a voice ---
    angles = np.sort(np.concatenate([np.asarray(b) for b in banks]))
    gulps = _impulses(n, np.concatenate([(np.arange(cycles) * 720.0 + a + 400) * per_deg for a in angles]),
                      1 + r.normal(0, 0.05, cycles * len(angles)))
    wide = 110.0 / (6.0 * rpm)
    gulp = 1.0 / (1 + w * wide * 0.25) ** 2
    voice = _bell(f, p["plenum"], 0.35, 5.0) * _bell(f, p["trumpet"] * (1.12 if wild else 1.0), 0.30, 7.0) / (1 + (f / (p["trumpet"] * 2.2)) ** 2)
    level = p["intake"] * (0.25 + 1.0 * revs) * (1.0 if load > 0.5 else 0.18) * (1.6 if wild else 1.0)
    add(np.fft.rfft(gulps) * gulp * voice * f / (f + 120.0), level)

    # --- Valve gear: small dry ticks, twice per cylinder and cycle ---
    ticks = np.concatenate([(np.arange(cycles) * 720.0 + a + d) * per_deg + r.normal(0, 0.00012 * SR, cycles) for a in angles for d in (130, 350)])
    metal = _bell(f, 3100.0, 0.35, 6.0) * _bell(f, 5200.0, 0.3, 4.0) * (f / 1800.0) ** 2 / (1 + (f / 1800.0) ** 2) / (1 + (f / 7500.0) ** 4)
    add(np.fft.rfft(_impulses(n, ticks, r.uniform(0.4, 1.0, len(ticks)))) * metal, p["valves"] * (1.0 - 0.35 * revs) * (1.0 if load > 0.5 else 1.3))

    # --- Diesel: the fuel goes off all at once and the block rings like an anvil ---
    if p["diesel"]:
        knocks = _impulses(n, np.concatenate([(np.arange(cycles) * 720.0 + a) * per_deg for a in angles]),
                           np.maximum(r.normal(1.0, 0.28, cycles * len(angles)), 0.1))
        block = sum(g / (1 + 1j * q * (np.maximum(f, 1.0) / fc - fc / np.maximum(f, 1.0)))
                    for fc, q, g in ((820, 5, 1.0), (1450, 7, 1.0), (2250, 8, 0.8), (3300, 8, 0.55), (4700, 8, 0.3)))
        add(np.fft.rfft(knocks) * block, p["diesel"] * (1.0 - 0.55 * revs) * (1.0 if load > 0.5 else 0.75))

    # --- Supercharger: its rotors are geared to the crank, so the whine climbs with the revs ---
    for order, gain in p["blower"]:
        t = np.arange(n) / n
        k = round(order * 2 * cycles)
        wobble = 0.15 * np.sin(2 * np.pi * t * cycles * 2)
        whine = sum(a * np.sin(2 * np.pi * k * h * t + h * wobble + h) for h, a in ((1, 1.0), (2, 0.45), (3, 0.18)) if k * h < n // 2 * OUT / SR)
        whine = whine * (1 + 0.15 * np.sin(2 * np.pi * t * cycles))
        add(whine, gain * (0.12 + 0.88 * revs) * (1.0 if load > 0.5 else 0.25))

    # How loud: an engine opens up with revs and throttle (kept within what suits a game).
    db = (-13.0 + 13.0 * revs ** 0.7 if load > 0.5 else -15.0 + 7.5 * revs ** 0.8) + 5.0 * (p["rasp"] - 0.4)
    y = np.fft.irfft(total, n)
    y = resample_poly(np.concatenate([y[-SR // 8:], y, y[:SR // 8]]), OUT, SR)[OUT // 8:OUT // 8 + n_out]
    # Level by ear, not by meter: count the bass less.
    ff = np.fft.rfftfreq(n_out, 1.0 / OUT)
    heard = np.fft.irfft(np.fft.rfft(y) * (ff / 160.0) / np.sqrt(1 + (ff / 160.0) ** 2), n_out)
    y = y / np.sqrt(np.mean(heard ** 2))
    top = 5.0 * y.std()                                  # a diesel's knocks would tower over the rest
    return top * np.tanh(y / top) * 10 ** (db / 20), rpm


def speeds(idle_rpm, top_rpm, bands=6):
    return [idle_rpm * (top_rpm * 0.97 / idle_rpm) ** (k / (bands - 1)) for k in range(bands)]
