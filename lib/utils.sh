#!/usr/bin/env bash
# ============================================================
# File    : lib/utils.sh
# Author  : Muhammad Usman Ghani <mu2355382usman.com>
# Version : 1.0
# Date    : 2026-12-06
# Purpose : utils.sh module
# ============================================================

log_action() {
    local msg="$1"
    local ts
    ts="$(date '+%Y-%m-%d %H:%M:%S')"
    echo "[$ts] $msg" >> "$LOG_FILE"
}

is_excluded() {
    local p="$1"
    for ex in $EXCLUDE_PATHS; do
        [[ "$p" == "$ex" || "$p" == "$ex"/* ]] && return 0
    done
    return 1
}

human_size() {
    local bytes="$1"
    numfmt --to=iec --suffix=B "$bytes" 2>/dev/null || echo "${bytes}B"
}

get_metadata() {
    local target="$1"
    local fields=(
        "%n" "%s" "%F" "%A" "%a" "%U" "%G"
        "%u" "%g" "%y" "%x" "%w" "%i" "%h" "%d"
    )
    local labels=(
        "Path" "Size (bytes)" "Type" "Permissions" "Octal"
        "Author/Owner" "Group" "UID" "GID"
        "Modified" "Accessed" "Created/Changed"
        "Inode" "Hard links" "Device"
    )
    local i=0
    for f in "${fields[@]}"; do
        local val
        val=$(stat -c "$f" "$target" 2>/dev/null || echo "-")
        if [[ "${labels[$i]}" == "Size (bytes)" && "$val" =~ ^[0-9]+$ ]]; then
            val="$val ($(human_size "$val"))"
        fi
        printf "  %-18s : %s\n" "${labels[$i]}" "$val"
        i=$((i + 1))
    done
}

offer_save_report() {
    local report_file="$1"
    local label="${2:-report}"

    echo
    echo -e "${YELLOW}Save this $label to logs? [Y/N]:${NC}"
    read -r answer

    if [[ "$answer" =~ ^[Yy]$ ]]; then
        local ts
        ts="$(date '+%Y%m%d_%H%M%S')"
        local dest="$REPORTS_DIR/${label// /_}_${ts}.txt"
        cp "$report_file" "$dest"
        echo -e "${GREEN}Saved:${NC} $dest"
        log_action "saved $label report -> $dest"
    else
        echo -e "${CYAN}Not saved.${NC}"
    fi

    rm -f "$report_file"
}
