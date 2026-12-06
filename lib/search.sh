#!/usr/bin/env bash
# ============================================================
# File    : lib/search.sh
# Author  : Muhammad Usman Ghani <mu2355382usman.com>
# Version : 1.0
# Date    : 2026-12-06
# Purpose : search.sh module
# ============================================================

resolve_path() {
    local input="$1"

    if [[ "$input" == "~" ]]; then
        input="$HOME"
    elif [[ "$input" == "~/"* ]]; then
        input="${input/#\~/$HOME}"
    fi

    if [[ -e "$input" ]]; then
        realpath "$input" 2>/dev/null || echo "$input"
        return 0
    fi

    local matches
    matches=$(awk -F'\t' -v q="${input,,}" 'tolower($2) ~ "/" q "$" {print $2}' "$CACHE_FILE" | head -n 20)

    if [[ -z "$matches" ]]; then
        return 1
    fi

    local count=$(echo "$matches" | wc -l)
    if (( count == 1 )); then
        echo "$matches"
        return 0
    fi

    echo -e "${YELLOW}Multiple matches for '$input':${NC}" >&2
    local i=1
    local paths=()
    while IFS= read -r path; do
        paths+=("$path")
        echo -e "  ${GREEN}$i)${NC} $path" >&2
        i=$((i + 1))
    done <<< "$matches"

    echo -e "${YELLOW}Pick one [1-$count]:${NC}" >&2
    local pick
    read -r pick
    if [[ "$pick" =~ ^[0-9]+$ ]] && (( pick >= 1 && pick <= count )); then
        echo "${paths[$((pick - 1))]}"
        return 0
    fi
    return 1
}

search_by_name() {
    local query="$1"
    local count=0
    local tmp
    tmp="$(mktemp)"

    {
        echo "Search results for '$query'"
        echo "Generated: $(date)"
        echo "----------------------------------------"
    } > "$tmp"

    while IFS=$'\t' read -r type path size mtime owner group; do
        local base
        base="$(basename "$path")"
        if [[ "${base,,}" == *"${query,,}"* ]]; then
            count=$((count + 1))
            local line
            case "$type" in
                D) line="[DIR ] $path  (author: $owner, group: $group)" ;;
                F) line="[FILE] $path  (size: $(human_size "$size"), modified: $mtime, author: $owner, group: $group)" ;;
                L) line="[LINK] $path  (author: $owner, group: $group)" ;;
                *) line="[????] $path" ;;
            esac
            echo "$line" >> "$tmp"

            case "$type" in
                D) echo -e "${BLUE}[DIR ]${NC} $path  ${YELLOW}(author: $owner, group: $group)${NC}" ;;
                F) echo -e "${GREEN}[FILE]${NC} $path  ${YELLOW}(size: $(human_size "$size"), modified: $mtime, author: $owner, group: $group)${NC}" ;;
                L) echo -e "${MAGENTA}[LINK]${NC} $path  ${YELLOW}(author: $owner, group: $group)${NC}" ;;
            esac

            if (( count >= MAX_RESULTS )); then
                echo "Result limit ($MAX_RESULTS) reached." >> "$tmp"
                echo -e "${YELLOW}Result limit ($MAX_RESULTS) reached.${NC}"
                break
            fi
        fi
    done < "$CACHE_FILE"

    if (( count == 0 )); then
        echo -e "${RED}No matches found.${NC}"
        echo "No matches found." >> "$tmp"
    else
        echo -e "${GREEN}Total matches: $count${NC}"
        echo "----------------------------------------" >> "$tmp"
        echo "Total matches: $count" >> "$tmp"
    fi

    offer_save_report "$tmp" "name_search"
}

search_by_path() {
    local input="$1"
    local resolved
    resolved="$(resolve_path "$input")"
    if [[ -z "$resolved" ]]; then
        echo -e "${RED}Nothing found for: $input${NC}"
        return
    fi
    local target="$resolved"

    echo -e "${CYAN}Resolved: $target${NC}"
    echo

    local tmp
    tmp="$(mktemp)"

    {
        echo "Path report: $target"
        echo "Generated: $(date)"
        echo "----------------------------------------"
        echo "Metadata:"
    } > "$tmp"

    echo -e "${BOLD}Metadata:${NC}" | tee -a "$tmp"
    get_metadata "$target" | tee -a "$tmp"
    echo | tee -a "$tmp"

    if [[ -d "$target" ]]; then
        local depth="$MAX_DEPTH"
        echo -e "${YELLOW}Show FULL recursive tree (unlimited depth)? [y/N]:${NC}"
        read -r ans
        if [[ "$ans" =~ ^[Yy]$ ]]; then
            depth="$DEEP_MAX_DEPTH"
            echo -e "${CYAN}Using unlimited depth (this may take a while)...${NC}"
        fi
        echo -e "${CYAN}Structure of $target:${NC}" | tee -a "$tmp"
        print_tree "$target" "$depth" >> "$tmp"
        print_tree "$target" "$depth"
    else
        local parent
        parent="$(dirname "$target")"
        echo -e "${CYAN}Containing folder structure:${NC}" | tee -a "$tmp"
        print_tree "$parent" 2 >> "$tmp"
        print_tree "$parent" 2
    fi

    offer_save_report "$tmp" "path_report"
}
