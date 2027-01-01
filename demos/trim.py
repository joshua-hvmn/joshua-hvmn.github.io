#!/usr/bin/env python3
"""Cuts a recording down to the parts worth watching, without changing what happened in them.

    SRC=~/projects demos/trim.py demos/gh-release-key.demo gh-release-key.cast

demos/record.sh runs this for the demos that are cut from a recording in the project itself:

    title: What it shows
    cut: docs/trial-run/step-3.cast 0-21.5 128.115-160

Each part is a range of seconds, as the player counts them with pauses cut to 2 s. The screen is
cleared between parts. Symbols that only exist in patched prompt fonts become spaces.

Typing is sped up, and nothing else is: shells print ESC[?2004h when they start reading a command
and ESC[?2004l when they stop, so what's between those is someone at the keyboard.
"""
import json, os, pathlib, re, sys

KEY, PAUSE = 0.05, 0.8  # the longest wait between two keys, and before the first key and Enter

script, target = map(pathlib.Path, sys.argv[1:])
settings = dict(line.split(": ", 1) for line in script.read_text().strip().splitlines())
recording, *parts = settings["cut"].split()
source = pathlib.Path(os.environ["SRC"]) / script.stem / recording
lines = [json.loads(line) for line in source.read_text().splitlines() if line.strip()]
header, events, clock, before = lines[0], [], 0.0, 0.0
saved, typing, first = 0.0, False, False
for when, kind, data in lines[1:]:
    gap = when if header["version"] == 3 else when - before
    before = when
    gap = min(gap, 2)
    clock += gap
    if typing:
        entered = re.search(r"\x1b\[\?(1|2004)l", data)  # zsh sends ?1l first
        saved += max(0, gap - (PAUSE if first or entered else KEY))
        first = False
    if "\x1b[?2004h" in data:
        typing = first = True
    if "\x1b[?2004l" in data:
        typing = False
    events.append((clock, kind, re.sub("[\ue000-\uf8ff]", " ", data), saved))
term = header.get("term", {"cols": header.get("width"), "rows": header.get("height")})
out, offset = [], 0.0
for part in parts:
    start, end = map(float, part.split("-"))
    kept = [e for e in events if start <= e[0] <= end and e[1] == "o"]
    if not kept:
        sys.exit(f"trim.py: {script}: nothing between {start} and {end} s in {source}")
    if out:
        out.append([round(offset, 3), "o", "\x1b[0m\x1b[H\x1b[2J"])
    cut = start - max([e[3] for e in events if e[0] < start], default=0)
    out += [[round(max(offset, offset + t - s - cut), 3), "o", d] for t, _, d, s in kept]
    offset += end - kept[-1][3] - cut + 1.5
still = round(out[-1][0] + PAUSE / 2, 3)  # the moment to show before it plays: in the pause at the end
out.append([round(offset, 3), "o", ""])
header = {"version": 2, "width": term["cols"], "height": term["rows"], "title": settings["title"], "still": still}
with target.open("w") as file:
    for entry in [header, *out]:
        file.write(json.dumps(entry, ensure_ascii=False) + "\n")
print(f"{script.stem}: cut, {offset:.0f} s")
