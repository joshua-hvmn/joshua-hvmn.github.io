# joshua-hvmn.github.io

My portfolio: <https://joshua-hvmn.github.io>. A small [Hugo](https://gohugo.io) site with no theme, no framework and no trackers. The home page is about 70 KB.

```sh
make serve    # a preview at http://localhost:1313 that follows your edits
make build    # what CI runs, into public/
```

It needs Hugo, git and awk. The first run fetches every project's release dates into `data/releases.json`; `make clean` forgets them.

## Add a project

Make a folder in `content/projects/`, named like its repository on GitHub, with an `index.md`:

```toml
+++
title = "wg-vpn"
description = "One sentence, for the home page and search engines."
weight = 20                # order on the home page
lane = 4                   # its color, from 1 to 12: its place in the profile's profile.conf
next = "Rewrite in Go"     # optional: a dashed stop at the end of its line
links = [{ name = "Docs", url = "https://..." }]   # optional
+++
Anything else you want to say, in Markdown.
```

Its first commit and releases come from its git history, so there's nothing to update when you release.

## Add a demo

Put a terminal recording next to `index.md`, as `demo.cast`. Any [asciinema](https://asciinema.org) recording works:

```sh
asciinema rec --window-size 92x28 --title "What it shows" content/projects/wg-vpn/demo.cast
```

`demo_note` in `index.md` is the caption, and `still` is the moment shown before it plays (`still = "0:13"`).

The ones here are scripted, so they can be recorded again when a project changes. `demos/record.py` explains the format, and expects the projects to be cloned next to this repository:

```sh
demos/record.py demos/git-workflow.demo content/projects/git-workflow/demo.cast
```

wg-vpn's changes the firewall, so the recorder gives it a network and mounts of its own, with copies of `/etc/ufw`. That needs `sudo`.

## Add a theme

Copy a file in `data/themes/` and change its colors. It's in the theme menu on the next build, under its file name. `light` and `dark` are also what visitors get by default, depending on their system.

The graphs are [the profile's images](https://github.com/joshua-hvmn/joshua-hvmn), fetched when the site is built, with their colors swapped for the theme's.

## Publishing

`.github/workflows/pages.yml` builds every push and pull request, and publishes `main`. It also runs on Mondays, after the profile draws its graphs, to pick up new releases.

The fonts are [Overpass](https://overpassfont.org) (SIL Open Font License), and the demos play in [asciinema-player](https://github.com/asciinema/asciinema-player) (Apache License 2.0).
