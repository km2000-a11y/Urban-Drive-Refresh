"""Loudness (ITU-R BS.1770 integrated LUFS), peak, length and loop-seam measurements.
Run directly on audio files:  python measure.py song.ogg [more files]"""
import sys
import numpy as np
from scipy.signal import resample_poly, sosfilt


def _k_weight(x, sr):
    # High shelf then high pass, designed for any sample rate.
    g, q, fc = 3.999843853973347, 0.7071752369554196, 1681.974450955533
    k = np.tan(np.pi * fc / sr); vh = 10 ** (g / 20); vb = vh ** 0.4996667741545416
    a0 = 1 + k / q + k * k
    b = [(vh + vb * k / q + k * k) / a0, 2 * (k * k - vh) / a0, (vh - vb * k / q + k * k) / a0]
    shelf = b + [1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0]
    q, fc = 0.5003270373238773, 38.13547087602444
    k = np.tan(np.pi * fc / sr); a0 = 1 + k / q + k * k
    high = [1, -2, 1, 1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0]
    return sosfilt([shelf, high], x, axis=0)


def lufs(x, sr):
    y = _k_weight(x, sr) ** 2
    c = np.vstack([np.zeros((1, y.shape[1])), np.cumsum(y, axis=0)])
    size, hop = int(.4 * sr), int(.1 * sr)
    i = np.arange(0, len(x) - size, hop)
    p = ((c[i + size] - c[i]) / size).sum(axis=1)
    to_l = lambda v: -0.691 + 10 * np.log10(v + 1e-12)
    p = p[to_l(p) > -70]
    p = p[to_l(p) > to_l(p.mean()) - 10]
    return float(to_l(p.mean()))


def true_peak_db(x):
    return float(20 * np.log10(np.abs(resample_poly(x, 4, 1, axis=0)).max() + 1e-12))


def tone_balance(x, sr):
    """Share of the energy in 20 bands from 40 Hz to 16 kHz, in dB (the bands sum to 0 dB)."""
    m = x.mean(axis=1); hop = 4096
    frames = np.lib.stride_tricks.sliding_window_view(m, 4096)[::hop] * np.blackman(4096)
    p = (np.abs(np.fft.rfft(frames, axis=1)) ** 2).mean(axis=0)
    edge = 40 * 400 ** (np.arange(21) / 20) / sr * 4096
    b = np.array([p[int(edge[i]):max(int(np.ceil(edge[i + 1])), int(edge[i]) + 1)].sum() for i in range(20)])
    return 10 * np.log10(b / b.sum() + 1e-9)


def width_db(x):
    """Stereo width: side level against mid level. 0 = very wide, -30 = nearly mono."""
    mid, side = x.sum(axis=1) / 2, (x[:, 0] - x[:, 1]) / 2
    return float(10 * np.log10((side ** 2).mean() / (mid ** 2).mean() + 1e-9))


def report(x, sr):
    """The seam is the jump from the last sample to the first, against the song's own
    99.9th percentile sample-to-sample step: below 1 means no click can stand out."""
    step = np.abs(np.diff(x, axis=0)).max(axis=1)
    seam = np.abs(x[0] - x[-1]).max() / (np.percentile(step, 99.9) + 1e-9)
    n = int(.05 * sr)
    rms = lambda v: 20 * np.log10(np.sqrt((v ** 2).mean()) + 1e-9)
    return dict(seconds=round(len(x) / sr, 2), lufs=round(lufs(x, sr), 1),
                true_peak=round(true_peak_db(x), 2), clipped=int((np.abs(x) >= .999).sum()),
                seam=round(float(seam), 2), width=round(width_db(x), 1), end_db=round(float(rms(x[-n:])), 1), start_db=round(float(rms(x[:n])), 1))


if __name__ == "__main__":
    import soundfile as sf
    for path in sys.argv[1:]:
        data, rate = sf.read(path, dtype="float64", always_2d=True)
        print(path.replace("\\", "/").split("/")[-1], report(data, rate), flush=True)
