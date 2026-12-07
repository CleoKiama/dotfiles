#!/usr/bin/env bash
set -u

site=${1:-gemini}
case "$site" in
    gemini) url=https://gemini.google.com ;;
    claude) url=https://claude.ai/new ;;
    chatgpt) url=https://chatgpt.com ;;
    *) echo "unknown site: $site" >&2; exit 2 ;;
esac

zen=/opt/zen-browser-bin/zen-bin
state_dir=${XDG_CACHE_HOME:-$HOME/.cache}/little-zen
state_file=$state_dir/$site
mkdir -p "$state_dir"

little_zen_ids() {
    mmsg get all-clients 2>/dev/null |
        jq -r '.clients[] | select(.appid=="zen") | select(.title|test("Little Zen$")) | .id'
}

title_of() {
    mmsg get client "$1" 2>/dev/null | jq -r '.title // empty'
}

named_of() {
    mmsg get client "$1" 2>/dev/null | jq -r '.is_namedscratchpad // false'
}

is_little_zen() {
    [[ -n "${1:-}" ]] && title_of "$1" | grep -q 'Little Zen$'
}

target=
spawned=0
if [[ -f "$state_file" ]]; then
    id=$(cat "$state_file")
    is_little_zen "$id" && target=$id
fi

if [[ -z "$target" ]]; then
    target=$(mmsg get all-clients 2>/dev/null |
        jq -r --arg s "$site" '.clients[] | select(.appid=="zen") | select(.title|test("Little Zen$")) | select(.title|test($s;"i")) | .id' |
        tail -1)
fi

if [[ -z "$target" ]]; then
    spawned=1
    before=" $(little_zen_ids | tr '\n' ' ') "
    "$zen" "$url" >/dev/null 2>&1 &
    for _ in $(seq 1 60); do
        sleep 0.25
        for id in $(little_zen_ids); do
            [[ "$before" == *" $id "* ]] || { target=$id; break; }
        done
        [[ -n "$target" ]] && break
    done
fi

[[ -z "$target" ]] && exit 0
echo "$target" >"$state_file"

title=$(title_of "$target")
[[ -z "$title" ]] && exit 0
title=${title# }
title=${title% }
match=$(printf '%s' "$title" | sed 's/[][(){}.^$*+?|\\]/\\&/g; s/,/./g')
regex="^$match$"

if [[ "$spawned" == 1 && "$(named_of "$target")" == "true" ]]; then
    exit 0
fi

mmsg dispatch "toggle_named_scratchpad,zen,$regex" >/dev/null 2>&1
