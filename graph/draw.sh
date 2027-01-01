#!/usr/bin/env bash
#
# Draws the graphs from the git history of my repositories, into the directory given (default:
# output):
#
#   graph-*.svg, stats-*.svg   dark and light for my profile's README, and site, which takes its
#                              colors from the site's theme
#   releases.json              each project's releases, for the site
#
# The projects are the folders in content/projects, and graph.conf says what else goes in. Needs
# bash, git and awk. No API and no token: it clones the repositories and counts.

set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
here=$root/graph
out=${1:-$root/output}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fail() {
    echo "draw.sh: $*" >&2
    exit 1
}

owner=$(awk -F'"' '/^ *owner *=/ { print $2; exit }' "$root/hugo.toml")
[[ -n $owner ]] || fail "hugo.toml: no owner"

# A project's lane picks its color, so each number goes to one project
projects=()
for page in "$root"/content/projects/*/index.md; do
    name=$(basename "$(dirname "$page")")
    lane=$(awk -F= '/^lane *=/ { print $2 + 0; exit }' "$page")
    ((lane >= 1 && lane <= 12)) || fail "$name: its index.md needs a lane from 1 to 12"
    [[ -z ${projects[lane]:-} ]] || fail "$name and ${projects[lane]} have the same lane, $lane"
    projects[lane]=$name
done
for ((lane = 1; lane <= ${#projects[@]}; lane++)); do
    [[ -n ${projects[lane]:-} ]] || fail "no project has lane $lane, and the numbers can't skip any"
done

others=() events=()
while read -r kind value label || [[ -n $kind ]]; do
    case $kind in
    '' | '#'*) ;;
    other) others+=("$value") ;;
    event)
        [[ $value =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || fail "graph.conf: not a YYYY-MM-DD date: $value"
        events+=("$value|$label")
        ;;
    *) fail "graph.conf: expected other or event, not: $kind" ;;
    esac
done <"$here/graph.conf"

# What the awk programs read, one record per line (n is the repository's number):
#   event|date|label    repo|n|project or other|name    commit|n|date
#   release|n|date|tag  code|n|language|bytes
collect() {
    local n=0 name kind=project
    if ((${#events[@]})); then
        printf 'event|%s\n' "${events[@]}" | sort # oldest first
    fi
    for name in "${projects[@]}" -- "${others[@]}"; do
        if [[ $name == -- ]]; then
            kind=other
            continue
        fi
        GIT_TERMINAL_PROMPT=0 git clone --quiet --bare "https://github.com/$owner/$name" "$work/$name.git" ||
            fail "can't get github.com/$owner/$name. Is it public, and named like its folder?"
        printf 'repo|%s|%s|%s\n' "$n" "$kind" "$name"
        count_history "$n" "$work/$name.git"
        count_code "$n" "$work/$name.git"
        n=$((n + 1))
    done
}

# Everyone's commits on every branch, except merges and bots, and the stable releases, lowest
# version first.
count_history() { # count_history n repository
    git -C "$2" log --all --no-merges --format='%as|%ae' |
        awk -F'|' -v n="$1" '$2 !~ /\[bot\]/ { print "commit|" n "|" $1 }'
    git -C "$2" for-each-ref --sort=v:refname \
        --format='%(creatordate:short)|%(refname:short)' refs/tags |
        awk -F'|' -v n="$1" '$2 ~ /^v?[0-9]+\.[0-9]+\.[0-9]+$/ { print "release|" n "|" $0 }'
}

# Bytes of each language on the default branch. languages.conf says what counts.
count_code() { # count_code n repository
    git -C "$2" ls-tree -r -l HEAD |
        awk -v n="$1" -v repository="$2" -f "$here/languages.awk" "$here/languages.conf" -
}

draw() { # draw graph|stats dark|light|site < records
    awk -F'|' -v theme="$2" -v today="$(date -u +%F)" -f "$here/common.awk" -f "$here/$1.awk"
}

collect >"$work/records"
for image in graph stats; do
    for theme in dark light site; do
        draw "$image" "$theme" <"$work/records" >"$work/$image-$theme.svg"
    done
done
awk -F'|' -f "$here/releases.awk" <"$work/records" >"$work/releases.json"
mkdir -p "$out"
mv "$work"/*.svg "$work/releases.json" "$out/"
