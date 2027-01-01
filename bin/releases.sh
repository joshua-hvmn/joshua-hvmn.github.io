#!/usr/bin/env bash
#
# Writes data/releases.json: each project's first and last commit, and its stable releases, from
# its git history. The projects are the folders in content/projects. Needs bash, git and awk.

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

owner=$(awk -F'"' '/^ *owner *=/ { print $2; exit }' hugo.toml)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

{
    echo '{'
    separator=''
    for project in content/projects/*/; do
        name=$(basename "$project")
        # Commits and tags only: no trees, no files
        if ! GIT_TERMINAL_PROMPT=0 git clone --quiet --bare --filter=tree:0 \
            "https://github.com/$owner/$name" "$work/$name"; then
            echo "releases.sh: can't get github.com/$owner/$name. Is it public, and named like its folder?" >&2
            exit 1
        fi
        git -C "$work/$name" log --all --format=%as | sort |
            awk -v name="$name" -v separator="$separator" '
                NR == 1 { first = $1 }
                END { printf "%s  \"%s\": { \"first\": \"%s\", \"last\": \"%s\", \"releases\": [",
                    separator, name, first, $1 }'
        git -C "$work/$name" for-each-ref --sort=v:refname \
            --format='%(refname:short) %(creatordate:short)' refs/tags |
            awk '$1 ~ /^v?[0-9]+\.[0-9]+\.[0-9]+$/ {
                printf "%s{ \"tag\": \"%s\", \"date\": \"%s\" }", n++ ? ", " : "", $1, $2 }'
        printf '] }'
        separator=',\n'
    done
    printf '\n}\n'
} >"$work/releases.json"
mv "$work/releases.json" data/releases.json
