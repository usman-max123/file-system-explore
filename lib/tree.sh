#!/usr/bin/env bash
# ============================================================
# File    : lib/tree.sh
# Author  : Muhammad Usman Ghani <mu2355382usman.com>
# Version : 1.0
# Date    : 2026-12-06
# Purpose : Recursive ASCII tree renderer with clean alignment
# ============================================================

print_tree() {
    local root="$1"
    local max_depth="${2:-$MAX_DEPTH}"

    if [[ -z "$root" || ! -d "$root" ]]; then
        echo -e "${RED}Not a directory: $root${NC}"
        return
    fi

    echo -e "${BOLD}$(basename "$root")/${NC}"

    _walk_tree "$root" "" 0 "$max_depth"
}

_walk_tree() {
    local dir="$1"
    local prefix="$2"
    local depth="$3"
    local max_depth="$4"

    (( depth >= max_depth )) && return

    local entries
    mapfile -t entries < <(
        find "$dir" -mindepth 1 -maxdepth 1 \
            \( -path '/proc' -o -path '/sys' -o -path '/dev' -o -path '/run' -o -path '/tmp' \) -prune -o \
            -print 2>/dev/null | sort
    )

    local n=${#entries[@]}
    local i=0
    for entry in "${entries[@]}"; do
        i=$((i + 1))
        local base
        base="$(basename "$entry")"
        
        local connector="├── "
        local next_prefix="$prefix│   "
        if (( i == n )); then
            connector="└── "
            next_prefix="$prefix    "
        fi

        if [[ -L "$entry" ]]; then
            local target
            target="$(readlink "$entry")"
            printf "${prefix}${connector}${MAGENTA}%-30s${NC} ${YELLOW}# Link -> %s${NC}\n" "$base" "$target"
        elif [[ -d "$entry" ]]; then
            printf "${prefix}${connector}${BLUE}%-30s${NC} ${YELLOW}# Folder${NC}\n" "$base/"
            _walk_tree "$entry" "$next_prefix" $((depth + 1)) "$max_depth"
        else
            local sz
            sz=$(human_size "$(stat -c '%s' "$entry" 2>/dev/null || echo 0)")
            printf "${prefix}${connector}${GREEN}%-30s${NC} ${YELLOW}# Size: %s${NC}\n" "$base" "$sz"
        fi
    done
}
