#!/usr/bin/env bash
# Copy the docs/ of a code repository into valkey-doc, which the website and
# the man pages still build from. docs/commands/ and docs/topics/ go to
# commands/ and topics/, docs/groups.json to groups.json and docs/nav.yml to
# the given menu path. The code repository wins: every run overwrites the
# copies here, and files deleted from its docs/ since the last sync are
# deleted here. Commits the result with a trailer naming the source commit.
#
# Usage, from the root of valkey-doc:
#   utils/sync-docs.sh <owner/repo> <ref> <nav path>
set -euo pipefail

repo=$1 ref=$2 nav=$3
url=https://github.com/$repo.git
trailer="Docs-sync-source: $repo@"

src=$(mktemp -d)
trap 'rm -rf "$src"' EXIT
git -C "$src" init -q
git -C "$src" fetch -q --depth=1 "$url" "$ref"
git -C "$src" checkout -q FETCH_HEAD
head=$(git -C "$src" rev-parse HEAD)

map() {
    case $1 in
        docs/commands/*|docs/topics/*) echo "${1#docs/}" ;;
        docs/groups.json) echo groups.json ;;
        docs/nav.yml) echo "$nav" ;;
    esac
}

last=$(git log -1 --format=%B --fixed-strings --grep="$trailer" | sed -n "s|^$trailer||p")
if [ -n "$last" ]; then
    if git -C "$src" fetch -q --depth=1 "$url" "$last"; then
        git -C "$src" diff -z --no-renames --name-only --diff-filter=D "$last" "$head" -- docs/ |
        while IFS= read -r -d '' f; do
            t=$(map "$f")
            if [ -n "$t" ]; then git rm -q --ignore-unmatch -- "$t"; fi
        done
    else
        echo "::warning::$repo@$last, the last synced commit, can't be fetched; deletions since then are not synced"
    fi
fi

git -C "$src" ls-files -z docs/ |
while IFS= read -r -d '' f; do
    t=$(map "$f")
    if [ -n "$t" ]; then
        mkdir -p "$(dirname "$t")"
        cp "$src/$f" "$t"
        git add -- "$t"
    fi
done

if git diff --cached --quiet; then
    echo "$repo@$head: no changes"
    exit 0
fi
msg="Sync docs from $repo@${head:0:12}"
if [ -n "$last" ]; then msg+=$'\n\n'"https://github.com/$repo/compare/$last...$head"; fi
git commit -q -m "$msg" -m "$trailer$head"
git show --stat --format=%B HEAD
