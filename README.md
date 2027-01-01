# joshua-hvmn.github.io

My portfolio: <https://joshua-hvmn.github.io>. A small [Hugo](https://gohugo.io) site with no theme, no framework and no trackers. The home page is about 70 KB.

The graphs are drawn from the git history of my repositories, and the demos are recorded by running the projects. [A workflow](.github/workflows/pages.yml) does both on every change and every Monday, so neither goes stale. My [profile](https://github.com/joshua-hvmn) shows the same graphs.

```sh
make serve    # a preview at http://localhost:1313 that follows your edits
make build    # the site, into public/
```

Both need Hugo, and start from the graphs and recordings that are live, which they download into `output/` the first time. To make those here instead:

```sh
make draw     # the graphs: needs bash, git and awk
make demos    # the demos that changed: needs Python 3.12, and whatever the demos use
make clean    # forget them, and download the live ones again next time
```

## Add a project

Make a folder in `content/projects/`, named like its repository on GitHub, with an `index.md`:

```toml
+++
title = "wg-vpn"
description = "One sentence, for the home page and search engines."
weight = 20                # order on the home page
lane = 4                   # its color, from 1 to 12: the next number that's free
next = "Rewrite in Go"     # optional: a dashed stop at the end of its line
demo_note = "How the demo was recorded."   # optional: the demo's caption
links = [{ name = "Docs", url = "https://..." }]   # optional
+++
Anything else you want to say, in Markdown.
```

That puts it on the graph too. Its commits and releases come from its git history, so there's nothing to update when you release. `graph/graph.conf` has what's on the graph besides the projects.

## Add a demo

Write what to type in `demos/`, in a file named like the project:

```
title: Nothing gets out around the tunnel
size: 92x28
---
cd "$SRC/wg-vpn"
---
$ wg-vpn on
= VPN + killswitch active
*
```

After the title and size comes shell that sets the stage, which isn't recorded, and then the demo: `$` types a command, `=` is text it has to show, and `*` marks the moment to show before it plays. [`demos/record.py`](demos/record.py) has the rest.

```sh
demos/record.sh wg-vpn                     # record it from the project's main branch
SRC=~/projects demos/record.sh wg-vpn      # or from your own clone in that folder
```

If a demo needs something that isn't on GitHub's runners, add it to the install step in the workflow. Always use `=`: nobody watches these recordings being made, so that's what notices when a project has changed and its demo no longer works. Then the workflow fails, and the site stays as it was until the script is fixed.

- wg-vpn's changes the firewall, so the recorder gives it a network and mounts of its own, with copies of `/etc/ufw`. That needs `sudo`.
- gh-release-key's makes real keys, so it isn't recorded here. It's cut from a recording in that repository by `demos/trim.py`.
- To use a recording of your own, put it next to `index.md` as `demo.cast`. Any [asciinema](https://asciinema.org) recording works, and `still = "0:13"` in `index.md` picks the moment to show.

## Add a theme

Copy a file in `data/themes/` and change its colors. It's in the theme menu on the next build, under its file name, and the graphs follow it. `light` and `dark` are also what visitors get by default, depending on their system.

## Publishing

Pushing to `next`, or opening a pull request, draws, records and builds everything without publishing it: download `output` from the run's page to look. From `main`, the site goes to GitHub Pages, and the graphs and recordings replace the ones on the `output` branch. Only the demos whose script or project changed are recorded again.

The fonts are [Overpass](https://overpassfont.org) (SIL Open Font License), and the demos play in [asciinema-player](https://github.com/asciinema/asciinema-player) (Apache License 2.0).
