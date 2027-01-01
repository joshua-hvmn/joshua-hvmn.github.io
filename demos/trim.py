#!/usr/bin/env python3
"""Cuts a recording down to the parts worth watching, without changing what happened in them.

    demos/trim.py in.cast out.cast "Title" 20 82-96 ...

Each part is a range of seconds, as the player counts them with pauses cut to 2 s. The screen is
cleared between parts. Symbols that only exist in patched prompt fonts become spaces.

Typing is sped up, and nothing else is: shells print ESC[?2004h when they start reading a command
and ESC[?2004l when they stop, so what's between those is someone at the keyboard.
"""
import json, re, sys

KEY, PAUSE = 0.05, 0.8  # the longest wait between two keys, and before the first key and Enter

source, target, title, *parts = sys.argv[1:]
lines = [json.loads(line) for line in open(source) if line.strip()]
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
    if out:
        out.append([round(offset, 3), "o", "\x1b[0m\x1b[H\x1b[2J"])
    cut = start - max([e[3] for e in events if e[0] < start], default=0)
    out += [[round(max(offset, offset + t - s - cut), 3), "o", d] for t, _, d, s in kept]
    offset += end - kept[-1][3] - cut + 1.5
out.append([round(offset, 3), "o", ""])
with open(target, "w") as file:
    for entry in [{"version": 2, "width": term["cols"], "height": term["rows"], "title": title}, *out]:
        file.write(json.dumps(entry, ensure_ascii=False) + "\n")
print(f"{target}: {offset:.0f} s")
