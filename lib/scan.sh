#!/usr/bin/env bash
# ============================================================
# File    : lib/scan.sh
# Author  : Muhammad Usman Ghani <mu2355382usman.com>
# Version : 1.0
# Date    : 2026-12-06
# Purpose : scan.sh module
# ============================================================

build_index() {
    local out="$1"
    : > "$out"

    local prune_expr=()
    for ex in $EXCLUDE_PATHS; do
        prune_expr+=(-path "$ex" -prune -o)
    done

    for root in $SCAN_ROOTS; do
        [[ -d "$root" ]] || continue
        find "$root" \
            "${prune_expr[@]}" \
            -print 2>/dev/null | while IFS= read -r entry; do
                local type owner group size mtime
                owner=$(stat -c '%U' "$entry" 2>/dev/null || echo '?')
                group=$(stat -c '%G' "$entry" 2>/dev/null || echo '?')
                if [[ -L "$entry" ]]; then
                    type="L"; size=0; mtime="-"
                elif [[ -d "$entry" ]]; then
                    type="D"; size=0; mtime="-"
                elif [[ -f "$entry" ]]; then
                    type="F"
                    size=$(stat -c '%s' "$entry" 2>/dev/null || echo 0)
                    mtime=$(stat -c '%y' "$entry" 2>/dev/null || echo '-')
                else
                    continue
                fi
                printf "%s\t%s\t%s\t%s\t%s\t%s\n" \
                    "$type" "$entry" "$size" "$mtime" "$owner" "$group" >> "$out"
            done
    done
}

