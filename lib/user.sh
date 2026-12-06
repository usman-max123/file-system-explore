#!/usr/bin/env bash
# ============================================================
# File    : lib/user.sh
# Author  : Muhammad Usman Ghani <mu2355382usman.com>
# Version : 1.0
# Date    : 2026-12-06
# Purpose : List every indexed path owned by a given user
# ============================================================

list_all_of_user() {
    local user="${1:-$USER}"
    local user_home="/home/$user"
    
    if [[ "$user" == "$USER" ]]; then
        user_home="$HOME"
    fi

    echo -e "${CYAN}How do you want to view the files for user '$user'?${NC}"
    echo -e "  ${GREEN}1)${NC} Tree format (like a folder structure)"
    echo -e "  ${GREEN}2)${NC} Flat list (line by line)"
    read -rp "> " format_choice

    local tmp
    tmp="$(mktemp)"

    if [[ "$format_choice" == "1" ]]; then
        if [[ ! -d "$user_home" ]]; then
            echo -e "${RED}Home directory for user '$user' not found.${NC}"
            return
        fi

        {
            echo "Tree of paths owned by user '$user'"
            echo "Generated: $(date)"
            echo "----------------------------------------"
        } > "$tmp"

        echo -e "${CYAN}Structure for $user:${NC}" | tee -a "$tmp"
        
        # Draw the tree
        print_tree "$user_home" "$MAX_DEPTH" >> "$tmp"
        print_tree "$user_home" "$MAX_DEPTH"

        offer_save_report "$tmp" "user_${user}_tree"

    else
        {
            echo "Paths owned by user '$user'"
            echo "Generated: $(date)"
            echo "----------------------------------------"
        } > "$tmp"

        echo -e "${CYAN}All paths owned by user '$user':${NC}"
        local count=0
        while IFS=$'\t' read -r type path size mtime owner group; do
            if [[ "$owner" == "$user" ]]; then
                local line
                case "$type" in
                    D) line="[DIR ] $path  (group: $group)" ;;
                    F) line="[FILE] $path  (size: $(human_size "$size"), modified: $mtime, group: $group)" ;;
                    L) line="[LINK] $path  (group: $group)" ;;
                    *) line="[????] $path" ;;
                esac
                echo "$line" >> "$tmp"

                case "$type" in
                    D) echo -e "${BLUE}[DIR ]${NC} $path  ${YELLOW}(group: $group)${NC}" ;;
                    F) echo -e "${GREEN}[FILE]${NC} $path  ${YELLOW}(size: $(human_size "$size"), modified: $mtime, group: $group)${NC}" ;;
                    L) echo -e "${MAGENTA}[LINK]${NC} $path  ${YELLOW}(group: $group)${NC}" ;;
                esac

                count=$((count + 1))
                if (( count >= MAX_RESULTS )); then
                    echo "... (limit $MAX_RESULTS reached)" | tee -a "$tmp"
                    break
                fi
            fi
        done < "$CACHE_FILE"

        if (( count == 0 )); then
            echo -e "${RED}No entries owned by '$user'.${NC}"
            echo "No entries." >> "$tmp"
        else
            echo -e "${GREEN}Total: $count${NC}"
            echo "----------------------------------------" >> "$tmp"
            echo "Total: $count" >> "$tmp"
        fi

        offer_save_report "$tmp" "user_${user}_listing"
    fi
}
