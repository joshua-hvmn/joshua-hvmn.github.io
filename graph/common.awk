# What the images share: the theme, the animations and a few SVG helpers.

BEGIN {
    if (theme == "dark") {
        surface = "#0d1117"; raised = "#1c2128"; ink = "#f0f6fc"; muted = "#9198a1"; grid = "#21262d"; other = "#59636e"
        split("#338ced #e76624 #00a888 #d28e05 #e24d8b #0aac23 #9887ef #eb6263 " \
            "#0eb0d0 #9a5505 #a522d2 #87af16", color, " ")
    } else if (theme == "site") {
        # The names in data/themes, so the page's theme decides
        surface = "var(--bg)"; raised = "var(--raised)"; ink = "var(--ink)"; muted = "var(--muted)"; grid = "var(--grid)"; other = "var(--other)"
        for (i = 1; i <= 12; i++) color[i] = "var(--lane-" i ")"
    } else {
        surface = "#ffffff"; raised = "#f6f8fa"; ink = "#1f2328"; muted = "#59636e"; grid = "#e4e8ec"; other = "#a8b0b9"
        split("#257de0 #f47230 #00b894 #f2a600 #ee7fac #008a17 #6a4ce2 #ec4647 " \
            "#1696ad #7c410a #ce34d2 #989912", color, " ")
    }
    width = 640
}

function clamp(v, lo, hi) { return v < lo ? lo : v > hi ? hi : v }
function escape(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); return s }

function text(px, py, class, anchor, s) {
    printf "<text x=\"%.1f\" y=\"%.1f\" class=\"%s\" text-anchor=\"%s\">%s</text>\n", \
        px, py, class, anchor, escape(s)
}

function many(n, what) { return n " " what (n == 1 ? "" : "s") }

# A box that shows the lines given to say() when it's hovered, tapped or reached with Tab. That can't
# work in the README, where GitHub shows the images as plain pictures, so the README links to the
# site. There, Tab skips them: it would stop at every bar on the way to the links. Draw these last,
# so the text is on top.
function say(s, swatch) { lines[++said] = s; swatches[said] = swatch }
function tooltip(bx, by, bw, bh,    i, w, h, tx, ty, indent) {
    for (i = 1; i <= said; i++) {
        if (length(lines[i]) > w) w = length(lines[i])
        if (swatches[i]) indent = 16
    }
    w = w * 7.9 + 20 + indent; h = said * 18 + 12
    tx = clamp(bx + bw / 2 - w / 2, 4, width - w - 4)
    ty = by - h - 4
    if (ty < 4) ty = by + bh + 4
    ty = clamp(ty, 4, height - h - 4)
    printf "<g class=\"spot\" tabindex=\"%d\"><rect x=\"%.1f\" y=\"%.1f\" width=\"%.1f\" height=\"%.1f\" rx=\"3\" fill=\"%s\" fill-opacity=\"0\"/>", (theme == "site" ? -1 : 0), bx, by, bw, bh, ink
    printf "<g class=\"tip\" visibility=\"hidden\"><rect x=\"%.1f\" y=\"%.1f\" width=\"%.1f\" height=\"%d\" rx=\"6\" fill=\"%s\" stroke=\"%s\"/>\n", tx, ty, w, h, raised, other
    for (i = 1; i <= said; i++) {
        if (swatches[i]) printf "<rect x=\"%.1f\" y=\"%.1f\" width=\"9\" height=\"9\" rx=\"2\" fill=\"%s\"/>", tx + 10, ty + i * 18 - 8, swatches[i]
        text(tx + 10 + (i > 1 ? indent : 0), ty + i * 18, i == 1 ? "t" : "b", "start", lines[i])
    }
    print "</g></g>"
    said = 0
}

# Everything is in its final place without the animations, for viewers that don't run them.
# In a file of its own, #page adds the background that a page around it would have.
function open_svg(h, title) {
    height = h
    printf "<svg xmlns=\"http://www.w3.org/2000/svg\" %sviewBox=\"0 0 %d %d\">\n", (theme == "site" ? "" : "id=\"page\" "), width, height
    if (theme != "site") printf "<title>%s</title>\n", escape(title)
    print "<style>"
    print "text{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,\"Liberation Mono\",monospace}"
    printf ".a{font-size:16px;fill:%s}.b{font-size:13px;fill:%s}\n", ink, muted
    printf ".t{font-size:13px;font-weight:600;fill:%s}svg:target{background:%s}\n", ink, surface
    print ".tip{pointer-events:none}.spot{outline:none}"
    print ".spot:hover>.tip,.spot:focus-visible>.tip{visibility:visible}.spot:hover>rect,.spot:focus-visible>rect{fill-opacity:.1}"
    print "@media (hover:none){.spot:focus>.tip{visibility:visible}.spot:focus>rect{fill-opacity:.1}}"
    print ".line{fill:none;stroke-width:2;stroke-linecap:round}"
    printf ".dot{stroke:%s;stroke-width:1.5}\n", surface
    print "@media (prefers-reduced-motion:no-preference){"
    print ".line{animation:draw 1.4s ease-out backwards}"
    print ".fade{animation:fade .6s ease-out backwards}"
    print ".up{animation:up .5s ease-out backwards;transform-box:fill-box;transform-origin:bottom}"
    print ".across{animation:across .8s ease-out backwards;transform-box:fill-box;transform-origin:left}"
    print ".dot{animation:pop .35s ease-out backwards;transform-box:fill-box;transform-origin:center}"
    print "@keyframes draw{from{stroke-dasharray:1;stroke-dashoffset:1}to{stroke-dasharray:1;stroke-dashoffset:0}}"
    print "@keyframes fade{from{opacity:0}}"
    print "@keyframes up{from{transform:scaleY(0)}}"
    print "@keyframes across{from{transform:scaleX(0)}}"
    print "@keyframes pop{from{transform:scale(0)}}"
    print "}</style>"
}
