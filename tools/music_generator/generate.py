"""Renders the Urban Drive soundtrack to OGG Vorbis.

    pip install numpy scipy soundfile
    python tools/music_generator/generate.py                 # all songs into Audio/Music
    python tools/music_generator/generate.py "Hot Tarmac"    # just one
    python tools/music_generator/generate.py --out some/folder

Change notes and mixes in songs.py, instruments in synth.py. The same code always gives the
same song. After rendering, open Godot so it imports the files. MusicManager turns looping on."""
import argparse
import os
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")


def render(title, out):
    import soundfile as sf
    from measure import report
    from songs import SONGS
    from synth import SR
    t = time.time()
    audio = SONGS[title]().render()
    path = out / f"{title}.ogg"
    with sf.SoundFile(path, "w", SR, 2, format="OGG", subtype="VORBIS", compression_level=.4) as f:
        for i in range(0, len(audio), SR):   # small blocks: libsndfile can crash on one huge Vorbis write
            f.write(audio[i:i + SR])
    data, rate = sf.read(path, always_2d=True)
    assert len(data) == len(audio), "encoder changed the length, the loop would not be seamless"
    return title, report(data, rate), round(path.stat().st_size / 1e6, 2), round(time.time() - t, 1)


if __name__ == "__main__":
    from songs import SONGS
    ap = argparse.ArgumentParser()
    ap.add_argument("titles", nargs="*", help="songs to render (default: all)")
    ap.add_argument("--out", type=Path, default=Path(__file__).resolve().parents[2] / "Audio" / "Music")
    ap.add_argument("--jobs", type=int, default=4)
    args = ap.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    todo = args.titles or list(SONGS)
    with ProcessPoolExecutor(args.jobs) as pool:
        for title, stats, mb, secs in pool.map(render, todo, [args.out] * len(todo)):
            print(f"{title}: {stats} {mb} MB, rendered in {secs} s", flush=True)
