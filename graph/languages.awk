# Adds up `git ls-tree -r -l` by language: code|n|language|bytes. Reads languages.conf first, which
# says which files are in which language.

FNR == NR {
    colon = index($0, ":")
    if (/^#/ || !colon) next
    count = split(substr($0, colon + 1), kinds, " ")
    for (i = 1; i <= count; i++) language[kinds[i]] = substr($0, 1, colon - 1)
    next
}

# What runs an executable, from its first line: #!bash for #!/usr/bin/env bash
function interpreter(object,    command, line, words, count, i) {
    command = "git -C '" repository "' cat-file blob " object
    command | getline line
    close(command)
    if (line ~ /^.ELF/) return ""       # a compiled program
    if (line !~ /^#!/) return "#!sh"    # what runs a script that doesn't say
    count = split(substr(line, 3), words, " ")
    i = 1
    if (words[1] ~ /\/env$/) for (i = 2; i < count && words[i] ~ /^-|=/; i++);
    sub(/.*\//, "", words[i])
    sub(/[0-9.]+$/, "", words[i])       # python3.12
    return "#!" words[i]
}

# <mode> <type> <object> <size>\t<path>
{
    file = substr($0, index($0, "\t") + 1)
    if (file ~ /(^|\/)(vendor|node_modules)\/|\.min\.[a-z]+$/) next     # someone else's code
    sub(/.*\//, "", file)
    kind = file
    if (!(kind in language)) {
        if (file ~ /\./) sub(/.*\./, ".", kind)
        else if ($1 == "100755") kind = interpreter($3)
    }
    if (kind in language) bytes[language[kind]] += $4
}

END { for (l in bytes) print "code|" n "|" l "|" bytes[l] }
