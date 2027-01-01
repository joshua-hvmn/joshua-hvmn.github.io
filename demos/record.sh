#!/usr/bin/env bash
#
# Records the demos into output/, from the scripts next to this one.
#
#   demos/record.sh               the ones whose script or project changed since they were recorded
#   demos/record.sh wg-vpn ...    these, even if nothing changed
#
# They show what's on each project's default branch on GitHub. To show what's in your own clones
# instead, say where those are:
#
#   SRC=~/projects demos/record.sh git-workflow

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

owner=$(awk -F'"' '/^ *owner *=/ { print $2; exit }' hugo.toml)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export GIT_TERMINAL_PROMPT=0

fail() {
    echo "record.sh: $*" >&2
    exit 1
}

record() { # record name
    local name=$1 script=demos/$1.demo url=https://github.com/$owner/$1 src=${SRC:-} made_from commit
    [[ -f $script ]] || fail "there's no $script"

    # What the recording was made from goes in its first line, to tell if it's still up to date
    made_from=local
    if [[ -z $src ]]; then
        commit=$(git ls-remote "$url" HEAD | cut -f 1)
        [[ -n $commit ]] || fail "can't get $url"
        made_from=$(cat "$script" demos/record.py demos/trim.py - <<<"$commit" | git hash-object --stdin)
        if [[ $all == yes && -f output/$name.cast && $(head -n 1 "output/$name.cast") == *"$made_from"* ]]; then
            echo "$name: nothing changed"
            return
        fi
        src=$work/src
        git clone --quiet --depth 1 "$url" "$src/$name"
    fi

    local run=(env SRC="$src" python3 demos/record.py "$script" "$work/$name.cast")
    grep -q '^cut: ' "$script" && run[3]=demos/trim.py
    grep -q '^isolated: yes' "$script" && run=(sudo "${run[@]}") # for a network of its own
    "${run[@]}"
    sed "1s/^{/{\"made_from\": \"$made_from\", /" "$work/$name.cast" >"output/$name.cast"
}

mkdir -p output
all=no
if (($# == 0)); then
    all=yes
    for cast in output/*.cast; do # of demos that are gone
        [[ -f demos/$(basename "$cast" .cast).demo ]] || rm -f "$cast"
    done
    for script in demos/*.demo; do
        set -- "$@" "$(basename "$script" .demo)"
    done
fi
for name; do
    record "$name"
done
