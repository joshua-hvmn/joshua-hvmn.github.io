#!/usr/bin/env python3
"""Records a demo: runs the commands in a .demo file in a real shell, typed at a readable pace, and
writes an asciinema recording of what happened.

    SRC=~/projects demos/record.py demos/git-workflow.demo git-workflow.cast

demos/record.sh runs this for every demo. A .demo file has three parts, separated by lines of ---:

    title: Cut a release       settings: title, size as columns x rows, and "isolated: yes" to run in
    size: 92x26                a network and mounts of its own, which needs sudo
    ---
    cd "$(mktemp -d)"          shell that sets the stage, which isn't recorded
    ---
    $ git status               a command to type
    > y                        an answer to type
    . jjj                      keys to press without Enter (\\e is Escape, \\r is Enter)
    @ 2                        an extra pause, in seconds
    # note                     a comment to type, to say what's going on
    = 100% packet loss         text that the last command has to have shown, or there's no recording
    *                          the moment to show before it plays (default: the end)

After a command, it waits longer before typing the next one the more lines there are to read.

$SRC, for the stage too, is the folder that the projects are cloned in. The demo has to be named like
the project, and `exit` in the stage stops it. It needs nothing but Python.
"""
import codecs, fcntl, json, os, pathlib, pty, random, re, select, struct, subprocess, sys, termios, time

KEY, PAUSE = 0.05, 0.8  # seconds between two keys, and before Enter: the same as in trim.py
LINE, LONGEST = 0.2, 2.8  # seconds to read a line of output, and the most to wait for reading

source, target = map(pathlib.Path, sys.argv[1:3])
settings, stage, script = source.read_text().split("\n---\n")
settings = dict(line.split(": ", 1) for line in settings.strip().splitlines())
cols, rows = map(int, settings.get("size", "92x26").split("x"))

src = pathlib.Path(os.environ["SRC"])
if not (src / source.stem).is_dir():
    sys.exit(f"record.py: {source.stem} isn't in {src}")
if settings.get("isolated") == "yes":
    try:
        os.unshare(os.CLONE_NEWNET | os.CLONE_NEWNS)
    except PermissionError:
        sys.exit(f"record.py: {source} needs a network and mounts of its own. Run it with sudo.")
    # What's mounted from here on stays in here
    subprocess.run(["mount", "--make-rprivate", "/"], check=True)

env = {
    "PATH": os.environ["PATH"], "HOME": os.environ["HOME"], "TERM": "xterm-256color", "LANG": "C.UTF-8",
    "SRC": str(src),
    "PS1": "$ ", "BASH_SILENCE_DEPRECATION_WARNING": "1",
}
child, terminal = pty.fork()
if child == 0:
    os.execvpe("bash", ["bash", "--norc", "--noprofile"], env)
fcntl.ioctl(terminal, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))

rhythm = random.Random(source.stem)  # a little uneven, like someone typing, but the same every time
entered, still = 0, None  # the event of the last Enter, and the moment to show before it plays
events, clock, decode = [], 0.0, codecs.getincrementaldecoder("utf-8")("replace").decode


def shown(since):
    """The output from that event on, without its colors and cursor movements."""
    return re.sub(r"\x1b(\[[0-9;?]*[ -/]*[@-~]|\][^\x07\x1b]*(\x07|\x1b\\)|[()].|[=>78])|\r", "",
                  "".join(event[2] for event in events[since:]))


def fail(message):
    sys.exit(f"record.py: {source}: {message}. This is what it showed:\n{shown(entered)}")


def watch(quiet, prompt=False, limit=30.0, keep=True):
    """Takes output until there's been none for `quiet` seconds and, if asked to, the shell's prompt is
    back. Waiting longer than 1.2 s isn't recorded."""
    global clock
    began = last = time.monotonic()
    while True:
        if time.monotonic() - began > limit:
            fail(f"nothing more happened for {limit:.0f} s")
        ready = not prompt or "".join(e[2] for e in events[-3:]).endswith("$ ")
        if ready and time.monotonic() - last > quiet:
            return
        if select.select([terminal], [], [], 0.02)[0]:
            try:
                data = decode(os.read(terminal, 65536))
            except OSError:
                return
            now = time.monotonic()
            if keep and data:
                clock += min(now - last, 1.2)
                events.append([round(clock, 3), "o", data])
            last = now


def press(text, pace):
    global clock
    for key in text:
        clock += pace * rhythm.uniform(0.6, 1.4)
        os.write(terminal, key.encode())
        watch(pace)


marker = "stage-is-set"
os.write(terminal, (stage.strip() + f"\nclear; echo {marker[:5]}'{marker[5:]}'\n").encode())
seen = ""
while marker not in seen:
    try:
        seen += os.read(terminal, 65536).decode(errors="replace")
    except OSError:
        sys.exit(f"record.py: the stage stopped early:\n{seen}")
watch(0.5, keep=False)
events.append([0.0, "o", "\x1b[H\x1b[2J$ "])

steps = [line for line in script.splitlines() if line]
for number, line in enumerate(steps):
    kind, text = line[0], line[2:]
    after = next((step[0] for step in steps[number + 1:] if step[0] not in "@=*"), "$")
    if kind == "@":
        clock += float(text)
        continue
    if kind == "=":
        if text not in shown(entered):
            fail(f"it never said {text!r}")
        continue
    if kind == "*":
        still = clock + PAUSE / 2  # in the pause that follows, not on its edge
        continue
    if kind == ".":
        clock += PAUSE
        press(text.replace("\\e", "\x1b").replace("\\r", "\r"), KEY * 3)
    else:
        clock += min(PAUSE + LINE * sum(e[2].count("\n") for e in events[entered:]), LONGEST)
        press(("# " if kind == "#" else "") + text, KEY)
        clock += PAUSE if kind == "$" else PAUSE / 2
        entered = len(events)
        os.write(terminal, b"\r")
    watch(0.9, prompt=kind in "$#>" and after in "$#")
still = clock + PAUSE / 2 if still is None else still
clock += 2
events.append([round(clock, 3), "o", ""])
os.close(terminal)

target.parent.mkdir(parents=True, exist_ok=True)
with target.open("w") as file:
    header = {"version": 2, "width": cols, "height": rows, "title": settings["title"], "still": round(still, 2)}
    for entry in [header, *events]:
        file.write(json.dumps(entry, ensure_ascii=False) + "\n")
print(f"{source.stem}: recorded, {clock:.0f} s")
