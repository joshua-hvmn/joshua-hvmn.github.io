# The git graph: a branch per project, with how many days a week I committed to it, and its releases.
# Bars are days out of 7, so their scale never changes. As time goes by, each covers more weeks.

# Days since 1970-01-01 (civil calendar), so no awk date extensions are needed.
function days(date,    p, y, m, era, yoe, doy) {
    split(date, p, "-"); y = p[1] + 0; m = p[2] + 0
    if (m <= 2) y--
    era = int(y / 400); yoe = y - era * 400
    doy = int((153 * (m + (m > 2 ? -3 : 9)) + 2) / 5) + p[3] - 1
    return era * 146097 + yoe * 365 + int(yoe / 4) - int(yoe / 100) + doy - 719468
}
function written(d,    era, doe, yoe, doy, mp, m) {          # and back, as Dec 29, 2026
    d += 719468; era = int(d / 146097); doe = d - era * 146097
    yoe = int((doe - int(doe / 1460) + int(doe / 36524) - int(doe / 146096)) / 365)
    doy = doe - (365 * yoe + int(yoe / 4) - int(yoe / 100))
    mp = int((5 * doy + 2) / 153); m = mp < 10 ? mp + 3 : mp - 9
    return months[m] " " doy - int((153 * mp + 2) / 5) + 1 ", " yoe + era * 400 + (m <= 2)
}
function x(d) { return left + (d - start) / (end - start) * (right - left) }
function bar(d) { return int((d - start) / size) }
function delay(px) { return sprintf("animation-delay:%.2fs", 0.2 + 1.6 * px / right) }
function month(date,    p) { split(date, p, "-"); return months[p[2] + 0] " " p[1] }

BEGIN {
    split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", months, " ")
    left = 62; right = 488; pitch = 52; tall = 38; r = 8
}

$1 == "event" { events++; when[events] = $2; label[events] = $3 }
$1 == "repo" && $3 == "project" { count = $2 + 1; name[$2] = $4; first[$2] = 1e9 }
$1 == "commit" && $2 in name {
    d = days($3); commits++; who[commits] = $2; on[commits] = d
    if (d < first[$2]) first[$2] = d
    if (d > last[$2]) last[$2] = d
}
$1 == "release" && $2 in name { releases++; whose[releases] = $2; out[releases] = days($3); tag[releases] = $4; latest[$2] = $4 }

# Is anything in this row between these two points?
function taken(row, from, to,    i) {
    for (i = 1; i <= spans[row]; i++) if (from < upto[row, i] && to > since[row, i]) return 1
    return 0
}
function take(row, from, to) { spans[row]++; since[row, spans[row]] = from; upto[row, spans[row]] = to }

END {
    start = 1e9
    for (n = 0; n < count; n++) if (first[n] < start) start = first[n]
    start -= (start + 3) % 7        # back to a Monday
    end = days(today) + 1

    # A week per bar while there's room, then 2, 4, ...
    for (size = 7; (right - left) * size / (end - start) < 7; size *= 2);
    wide = (right - left) * size / (end - start) - 2
    if (wide > 8) wide = 8
    for (i = 1; i <= commits; i++) {
        n = who[i]; b = bar(on[i])
        made[n, b]++; made[n]++
        if (!seen[n, on[i]]++) { worked[n, b]++; worked[n]++ }
    }
    for (i = 1; i <= releases; i++) {
        n = whose[i]; b = bar(out[i])
        released[n, b] = released[n, b] ((n, b) in released ? " " : "") tag[i]; released[n]++
    }

    # Label the events from the newest back. One that would run into another goes a row up, with a
    # line down to its dot.
    rows = 1
    for (e = events; e >= 1; e--) {
        d = days(when[e])
        dot[e] = d < start ? 10 : clamp(x(d), left, right)
        long = length(label[e]) * 9.7
        from[e] = clamp(dot[e] - 5, 10, width - 4 - long)
        for (row = 0; taken(row, from[e], from[e] + long); row++);
        line[e] = row > 0
        for (k = 0; k < row; k++) if (taken(k, dot[e] - 2, dot[e] + 2)) line[e] = 0
        for (k = 0; k < row; k++) if (line[e]) take(k, dot[e] - 8, dot[e] + 8)
        take(row, from[e] - 8, from[e] + long + 8)
        at[e] = row
        if (row + 1 > rows) rows = row + 1
    }
    trunk = 22 + 36 * rows

    # The newest project sits next to main, so no branch crosses another.
    for (n = 0; n < count; n++) {
        row = 1
        for (m = 0; m < count; m++)
            if (first[m] > first[n] || (first[m] == first[n] && m > n)) row++
        y[n] = trunk + 4 + row * pitch
        lane[row] = n
    }
    # A branch curves in just before the first bar it could have, and keeps clear of the next one.
    for (row = 1; row <= count; row++) {
        n = lane[row]
        stem[n] = x(start + bar(first[n]) * size) - r
        if (row > 1 && stem[n] > stem[lane[row - 1]] - 6) stem[n] = stem[lane[row - 1]] - 6
    }
    bottom = trunk + 4 + count * pitch
    open_svg(bottom + 66, "My projects as a git graph")

    # A line every 3 months while there's room, then every 6, then every year
    for (step = 3; step < 12 && (right - left) * step * 30.4 / (end - start) < 34; step *= 2);
    split(today, now, "-")
    for (yr = now[1] - 30; yr <= now[1]; yr++)
        for (m = 1; m <= 12; m += step) {
            d = days(yr "-" m "-1")
            if (d < start || x(d) < left + 8 || x(d) > right - 16) continue
            printf "<path d=\"M%.1f %dV%d\" stroke=\"%s\"/>\n", x(d), trunk, bottom + 10, grid
            text(x(d), bottom + 27, "b", "middle", m == 1 ? yr : months[m])
        }

    # main: dashed where it reaches back before the first repository.
    printf "<path d=\"M10 %dH%d\" stroke=\"%s\" stroke-width=\"2\" stroke-dasharray=\"4 5\"/>\n", trunk, left - 3 * r, muted
    printf "<path class=\"line\" pathLength=\"1\" d=\"M%d %dH%d\" stroke=\"%s\"/>\n", left - 3 * r, trunk, right, muted
    text(right + 14, trunk + 5, "b", "start", "main")

    for (n = 0; n < count; n++) {
        c = color[n + 1]; to = x(start + (bar(last[n]) + 1) * size)
        if (to > right) to = right
        printf "<path class=\"fade\" style=\"animation-delay:1.8s\" d=\"M%.1f %dH%d\" stroke=\"%s\" stroke-width=\"2\" opacity=\".3\"/>\n", to, y[n], right, c
        printf "<path class=\"line\" pathLength=\"1\" style=\"%s\" d=\"M%.1f %dQ%.1f %d %.1f %dV%dQ%.1f %d %.1f %dH%.1f\" stroke=\"%s\"/>\n", \
            delay(stem[n]), stem[n] - r, trunk, stem[n], trunk, stem[n], trunk + r, \
            y[n] - r, stem[n], y[n], stem[n] + r, y[n], to, c
        for (b = 0; b <= bar(end); b++) {
            px = clamp(x(start + (b + 0.5) * size), left, right - wide / 2)
            if ((n, b) in worked) {
                h = worked[n, b] / size * tall
                if (h < 1.5) h = 1.5
                printf "<rect class=\"up\" style=\"%s\" x=\"%.1f\" y=\"%.1f\" width=\"%.1f\" height=\"%.1f\" rx=\"%.1f\" fill=\"%s\"/>\n", \
                    delay(px), px - wide / 2, y[n] - 7 - h, wide, h, (h < 3 ? h / 2 : 1.5), c
            }
            if ((n, b) in released)
                printf "<circle class=\"dot\" style=\"%s\" cx=\"%.1f\" cy=\"%d\" r=\"4\" fill=\"%s\"/>\n", delay(px), px, y[n], c
        }
        text(right + 14, y[n] + (n in latest ? -1 : 5), "a", "start", name[n])
        if (n in latest) text(right + 14, y[n] + 15, "b", "start", latest[n])
    }

    for (e = 1; e <= events; e++) {
        base = trunk - 41 - 36 * at[e]
        if (line[e])
            printf "<path d=\"M%.1f %dV%d\" stroke=\"%s\" stroke-width=\"1.5\"/>\n", dot[e], base + 26, trunk, muted
        printf "<circle class=\"dot\" style=\"%s\" cx=\"%.1f\" cy=\"%d\" r=\"5.5\" fill=\"%s\"/>\n", delay(dot[e]), dot[e], trunk, ink
        text(from[e], base, "a", "start", label[e])
        text(from[e], base + 18, "b", "start", month(when[e]))
    }

    # Legend
    ly = bottom + 57
    printf "<g fill=\"%s\"><rect x=\"%d\" y=\"%d\" width=\"5\" height=\"5\" rx=\"1.5\"/>", muted, left, ly - 5
    printf "<rect x=\"%d\" y=\"%d\" width=\"5\" height=\"11\" rx=\"1.5\"/>", left + 7, ly - 11
    printf "<rect x=\"%d\" y=\"%d\" width=\"5\" height=\"8\" rx=\"1.5\"/>", left + 14, ly - 8
    printf "<circle cx=\"%d\" cy=\"%d\" r=\"4\"/></g>\n", left + 310, ly - 4
    text(left + 26, ly, "b", "start", "days a week with commits, out of 7")
    text(left + 321, ly, "b", "start", "releases")

    # What each part says when the pointer is on it
    for (n = 0; n < count; n++) {
        for (b = 0; b <= bar(end); b++) {
            if (!((n, b) in worked) && !((n, b) in released)) continue
            say(name[n] ", " (size == 7 ? "week of " : size / 7 " weeks from ") written(start + b * size))
            if ((n, b) in worked) say(many(made[n, b], "commit") (worked[n, b] == 1 ? " in 1 day" : " over " worked[n, b] " days")) 
            tags = split(released[n, b], list, " ")
            for (i = 1; i <= tags; i += 4) {
                row = i == 1 ? "released " : ""
                for (k = i; k < i + 4 && k <= tags; k++) row = row list[k] (k < tags ? ", " : "")
                say(row)
            }
            px = x(start + b * size); to = clamp(x(start + (b + 1) * size), left, right)
            tooltip(px, y[n] - 9 - tall, to - px, tall + 17)
        }
        say(name[n])
        say(many(made[n], "commit") " over " many(worked[n], "active day"))
        say(written(first[n]) " to " written(last[n]))
        say(n in released ? many(released[n], "release") ", latest " latest[n] : "no releases yet")
        tooltip(right + 8, y[n] - 18, width - right - 10, 38)
    }
    for (e = 1; e <= events; e++) {
        say(label[e]); say(written(days(when[e])))
        tooltip(dot[e] - 9, trunk - 9, 18, 18)
    }
    print "</svg>"
}
