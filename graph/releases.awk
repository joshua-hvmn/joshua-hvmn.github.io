# When each project started, when it last changed, and its releases, as JSON for the site's lines.

$1 == "repo" && $3 == "project" { count = $2 + 1; name[$2] = $4 }
$1 == "commit" {
    if (!($2 in first) || $3 < first[$2]) first[$2] = $3
    if ($3 > last[$2]) last[$2] = $3
}
$1 == "release" {
    list[$2] = list[$2] (count_of[$2]++ ? ", " : "") sprintf("{ \"tag\": \"%s\", \"date\": \"%s\" }", $4, $3)
}

END {
    print "{"
    for (n = 0; n < count; n++)
        printf "  \"%s\": { \"first\": \"%s\", \"last\": \"%s\", \"releases\": [%s] }%s\n", \
            name[n], first[n], last[n], list[n], (n < count - 1 ? "," : "")
    print "}"
}
