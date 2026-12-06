#!/usr/bin/env bash
# ============================================================
# File    : explore.sh
# Author  : Muhammad Usman Ghani <mu2355382usman@@gmail.com>
# Version : 1.0
# Date    : 2026-12-06
# Purpose : Main entry point - menu, user input, flow control
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/colors.sh"
source "$SCRIPT_DIR/lib/utils.sh"
source "$SCRIPT_DIR/lib/scan.sh"
source "$SCRIPT_DIR/lib/search.sh"
source "$SCRIPT_DIR/lib/tree.sh"
source "$SCRIPT_DIR/lib/user.sh"

source "$SCRIPT_DIR/config/settings.conf"

CACHE_FILE="$SCRIPT_DIR/logs/fs_index.cache"
LOG_FILE="$SCRIPT_DIR/logs/explorer.log"
REPORTS_DIR="$SCRIPT_DIR/logs/reports"

mkdir -p "$SCRIPT_DIR/logs" "$REPORTS_DIR"

print_banner() {
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}       FILE SYSTEM EXPLORER v1.0        ${NC}"
    echo -e "${CYAN}========================================${NC}"
}

print_menu() {
    echo -e "${YELLOW}Choose an option:${NC}"
    echo -e "  ${GREEN}1)${NC} Search by name (partial or full)"
    echo -e "  ${GREEN}2)${NC} Inspect a folder/file (recursive tree + full metadata)"
    echo -e "  ${GREEN}3)${NC} Rebuild filesystem index"
    echo -e "  ${GREEN}4)${NC} List everything owned by a user"
    echo -e "  ${GREEN}5)${NC} Exit"
}

handle_name_search() {
    echo -e "${YELLOW}Enter file or folder name (partial allowed):${NC}"
    read -r query
    [[ -z "$query" ]] && { echo -e "${RED}Empty query.${NC}"; return; }
    log_action "name search: $query"
    search_by_name "$query"
}

handle_path_search() {
    echo -e "${YELLOW}Enter folder/file (name, ~, .ssh, or full path):${NC}"
    read -r target
    [[ -z "$target" ]] && { echo -e "${RED}Empty input.${NC}"; return; }
    log_action "path search: $target"
    search_by_path "$target"
}

handle_rebuild() {
    echo -e "${YELLOW}Rebuilding index, this may take a moment...${NC}"
    build_index "$CACHE_FILE"
    echo -e "${GREEN}Index rebuilt at $CACHE_FILE${NC}"
}

handle_user_listing() {
    echo -e "${YELLOW}Username (blank = $USER):${NC}"
    read -r u
    [[ -z "$u" ]] && u="$USER"
    log_action "user listing: $u"
    list_all_of_user "$u"
}

main() {
    print_banner

    if [[ ! -f "$CACHE_FILE" ]]; then
        echo -e "${YELLOW}No index found, building one now...${NC}"
        build_index "$CACHE_FILE"
    fi

    while true; do
        echo
        print_menu
        read -rp "> " choice
        case "$choice" in
            1) handle_name_search ;;
            2) handle_path_search ;;
            3) handle_rebuild ;;
            4) handle_user_listing ;;
            5) echo -e "${GREEN}Goodbye.${NC}"; exit 0 ;;
            *) echo -e "${RED}Invalid option.${NC}" ;;
        esac
    done
}

main "$@"
