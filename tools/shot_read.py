"""Reads the log lines /tp live hides in the game's screenshots (the pattern: Live.lua).

    python3 tools/shot_read.py [folder] [--from N] [--all] [--delete]

Prints the newest run's lines. What is missing or broken goes to stderr, with exit code 1.
The folder defaults to the game's Screenshots folder, found through the AddOns link beside this repo
(TP_SCREENSHOTS names another).
    --from N    only from the run's picture N on
    --all       every run, not only the newest
    --delete    delete the pictures that were read without an error, never any other screenshot
    --selftest  check this script with pictures of tools/live_check.lua
"""
import argparse
import os
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
CELL, COLS, ROWS, HEADER = 8, 120, 100, 15


def packet(path):
    """The picture's (run, number, payload); None: no pattern in it; payload None: a broken one"""
    with Image.open(path) as image:
        area = np.asarray(image.convert("RGB").crop((0, 0, COLS * CELL, ROWS * CELL)))
    # The middle of each cell: JPG blurs the edges
    middle = area.reshape(ROWS, CELL, COLS, CELL, 3)[:, 2:6, :, 2:6].mean(axis=(1, 3))
    data = np.packbits(middle.reshape(-1) > 127).tobytes()
    if data[:3] != b"TPL":
        return None
    run, number, length = (int.from_bytes(data[a:b], "big") for a, b in ((3, 7), (7, 9), (9, 11)))
    payload = data[HEADER:HEADER + length]
    if zlib.adler32(data[:11] + payload) != int.from_bytes(data[11:HEADER], "big"):
        return run, number, None
    return run, number, payload


def read(folder):
    """{ run: { number: payload } }, the files read without an error, the broken ones"""
    runs, good, broken = {}, [], []
    for path in sorted(p for p in Path(folder).iterdir() if p.suffix.lower() in (".jpg", ".png", ".tga", ".ppm")):
        try:
            found = packet(path)
        except OSError as error:  # still being written
            broken.append(f"{path.name}: {error}")
            continue
        if not found:
            continue
        run, number, payload = found
        if payload is None:
            broken.append(f"{path.name}: broken pattern, picture {number}")
            continue
        runs.setdefault(run, {})[number] = payload
        good.append(path)
    return runs, good, broken


def text(pictures, first=None):
    """The run's lines, and the numbers of the pictures missing in between. A line cut off by one is marked."""
    numbers = sorted(n for n in pictures if first is None or n >= first)
    out, missing, last = b"", [], (first or 1) - 1
    for n in numbers:
        if n != last + 1:
            missing += range(last + 1, n)
            out += b"\n[... lines missing ...]\n"
        out += pictures[n]
        last = n
    return out.decode("utf-8", "replace").replace("\r", "\n    "), missing


def selftest():
    with tempfile.TemporaryDirectory() as folder:
        folder = Path(folder)
        subprocess.run(["luajit", "tools/live_check.lua", str(folder)], cwd=ROOT, check=True)
        for path in folder.glob("*.ppm"):
            Image.open(path).save(path.with_suffix(".jpg"), quality=75)
            path.unlink()
        Image.new("RGB", (1000, 840), (30, 60, 90)).save(folder / "other.jpg")
        want = (folder / "expected.txt").read_bytes()
        runs, good, broken = read(folder)
        assert len(runs) == 1 and not broken, broken
        pictures = next(iter(runs.values()))
        lines, missing = text(pictures)
        assert not missing and lines == want.decode().replace("\r", "\n    "), "other lines than sent"
        assert folder / "other.jpg" not in good, "an ordinary screenshot taken for one of ours"

        # One cell changed: the picture is thrown away and said
        second = folder / "002.jpg"
        image = Image.open(second).convert("RGB")
        old = image.getpixel((30 * CELL + 4, 5 * CELL + 4))
        image.paste(tuple(0 if v > 127 else 255 for v in old), (30 * CELL, 5 * CELL, 31 * CELL, 6 * CELL))
        image.save(second, quality=95)
        runs, good, broken = read(folder)
        lines, missing = text(next(iter(runs.values())))
        assert len(broken) == 1 and "002.jpg" in broken[0] and second not in good, broken
        assert missing == [2] and "[... lines missing ...]" in lines, missing
    print("shot_read: ok")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("folder", nargs="?")
    parser.add_argument("--from", dest="first", type=int)
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--delete", action="store_true")
    parser.add_argument("--selftest", action="store_true")
    args = parser.parse_args()
    if args.selftest:
        return selftest()
    folder = args.folder or os.environ.get("TP_SCREENSHOTS") or (ROOT.parent / "wow_addons").resolve().parents[1] / "Screenshots"
    runs, good, broken = read(folder)
    bad = bool(broken)
    for line in broken:
        print(line, file=sys.stderr)
    if not runs:
        sys.exit("no pictures of /tp live in " + str(folder))
    for run in sorted(runs) if args.all else [max(runs)]:
        lines, missing = text(runs[run], args.first)
        print(f"run {run}, pictures up to {max(runs[run])}", file=sys.stderr)
        sys.stdout.write(lines)
        if missing:
            bad = True
            print(f"run {run}: missing pictures {missing}", file=sys.stderr)
    if args.delete:
        for path in good:
            path.unlink()
    sys.exit(bad)


if __name__ == "__main__":
    main()
