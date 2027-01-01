# The stats: code by language, each bar split by project in the graph's colors.

$1 == "repo" { repos++; name[$2] = $4; if ($3 == "project") projects = $2 + 1 }
$1 == "code" { bytes[$3, $2] = $4; total[$3] += $4; all += $4 }

END {
    right = 588; top = 58; pitch = 26; thick = 12; limit = 12

    # Largest first
    for (l in total) {
        at = ++languages
        while (at > 1 && (total[order[at - 1]] < total[l] || \
            (total[order[at - 1]] == total[l] && order[at - 1] > l))) { order[at] = order[at - 1]; at-- }
        order[at] = l
    }
    if (languages > limit) languages = limit

    # The bars start after the longest name
    left = 118
    for (i = 1; i <= languages; i++) left = clamp(20 + 9.8 * length(order[i]), left, 250)

    open_svg(top + (languages - 1) * pitch + 20, "My code by language")
    text(10, 30, "b", "start", "code by language, in each project's color (gray: other repos)")

    for (i = 1; i <= languages; i++) {
        l = order[i]; y = top + (i - 1) * pitch; px = left
        text(10, y, "a", "start", l)
        printf "<g class=\"across\" style=\"animation-delay:%.2fs\">", 0.4 + i * 0.08
        gray = 0
        for (n = 0; n < repos; n++) {
            if (!((l, n) in bytes)) continue
            if (n >= projects) gray += bytes[l, n]
            else px = segment(px, y, bytes[l, n], color[n + 1])
        }
        px = segment(px, y, gray, other)
        print "</g>"
        share = 100 * total[l] / all
        text(px + 6, y - 1, "b", "start", share < 0.05 ? "<0.1%" : sprintf((share < 9.95 ? "%.1f%%" : "%.0f%%"), share))
    }

    # Which repositories each language is in, when the pointer is on its row
    for (i = 1; i <= languages; i++) {
        l = order[i]; y = top + (i - 1) * pitch
        say(l ", " size(total[l]))
        for (shown = 0; shown < 12; shown++) {
            most = -1
            for (n = 0; n < repos; n++)
                if ((l, n) in bytes && !((l, n) in told) && (most < 0 || bytes[l, n] > bytes[l, most])) most = n
            if (most < 0) break
            told[l, most] = 1
            say(name[most] " " size(bytes[l, most]), most < projects ? color[most + 1] : other)
        }
        tooltip(4, y - 18, width - 8, pitch)
    }
    print "</svg>"
}

function size(b) { return b < 1000 ? b " bytes" : sprintf(b < 9950 ? "%.1f KB" : "%.0f KB", b / 1000) }

# Draws one part of a bar, and returns where the next one starts. The largest language fills the width.
function segment(px, y, part, fill,    w, gap) {
    if (!part) return px
    w = part / total[order[1]] * (right - left)
    gap = w > 3.5 ? 2 : 0
    printf "<rect x=\"%.1f\" y=\"%d\" width=\"%.1f\" height=\"%d\" rx=\"1.5\" fill=\"%s\"/>", \
        px, y - thick + 1, w - gap, thick, fill
    return px + w
}
