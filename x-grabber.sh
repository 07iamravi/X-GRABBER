#!/bin/bash

# Banner
echo -e "\033[1;31m"
cat <<"EOF"
____  ___           __________________    _____ _________________________________________ 
\   \/  /          /  _____/\______   \  /  _  \\______   \______   \_   _____/\______   \
 \     /   ______ /   \  ___ |       _/ /  /_\  \|    |  _/|    |  _/|    __)_  |       _/
 /     \  /_____/ \    \_\  \|    |   \/    |    \    |   \|    |   \|        \ |    |   \
/___/\  \          \______  /|____|_  /\____|__  /______  /|______  /_______  / |____|_  /
      \_/                 \/        \/         \/       \/        \/        \/         \/ 
                                                                    Built by MAXX, V: 1.0
EOF
echo -e "\033[0m"
echo -e "                                           Developed by MAXX | GitHub: 07iamravi"


# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; BLUE='\033[0;34m'; NC='\033[0m'

# Config
CONFIG_DIR="$HOME/.otx_scraper"
CONFIG_FILE="$CONFIG_DIR/config"

# Ensure dependencies
check_dependencies() {
    local deps=(curl jq)
    local missing=()
    for d in "${deps[@]}"; do
        if ! command -v "$d" &>/dev/null; then
            missing+=("$d")
        fi
    done
    if (( ${#missing[@]} > 0 )); then
        echo -e "${RED}[ERROR]${NC} Missing: ${missing[*]}"
        exit 1
    fi
}

# Validate domain
is_valid_domain() {
    [[ "$1" =~ ^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]
}

# Save API key
save_api_key() {
    mkdir -p "$CONFIG_DIR"
    echo "$1" > "$CONFIG_FILE"
    chmod 600 "$CONFIG_FILE"
}

# Load API key
load_api_key() {
    [[ -f "$CONFIG_FILE" ]] && cat "$CONFIG_FILE" || echo ""
}

# API Scraper
process_domain_api() {
    local domain=$1
    local api_key=$2
    local outfile=$3
    local base_url="https://otx.alienvault.com/api/v1/indicator/hostname/$domain/url_list?limit=100&page="
    local page=1; local found=0

    echo -e "${BLUE}[INFO]${NC} Scraping via API for: $domain"

    while true; do
        response=$(curl -s -H "X-OTX-API-KEY: $api_key" "$base_url$page")
        urls=$(echo "$response" | jq -r '.url_list[].url' 2>/dev/null)
        [[ -z "$urls" || "$urls" == "null" ]] && break
        echo "$urls" >> "$outfile"
        found=$((found + $(echo "$urls" | wc -l)))
        page=$((page + 1))
    done

    if (( found > 0 )); then
        sort -u "$outfile" -o "$outfile"
        echo -e "${GREEN}[INFO]${NC} Found $found URLs (API). Saved to $outfile"
    else
        echo -e "${RED}[INFO]${NC} No URLs via API for $domain"
    fi
}

# No-API Scraper
process_domain_noapi() {
    local domain=$1
    local outfile=$2

    echo -e "${BLUE}[INFO]${NC} Scraping without API (public OTX) for: $domain"
    response=$(curl -s "https://otx.alienvault.com/api/v1/indicators/domain/$domain/general")
    urls=$(echo "$response" | jq -r '.passive_dns[].hostname, .passive_dns[].address' 2>/dev/null | sort -u)

    if [[ -z "$urls" || "$urls" == "null" ]]; then
        echo -e "${RED}[INFO]${NC} No public URLs found for $domain"
        return
    fi

    echo "$urls" >> "$outfile"
    sort -u "$outfile" -o "$outfile"
    echo -e "${GREEN}[INFO]${NC} Public OTX results saved to $outfile"
}

# Unified
process_domain() {
    local domain=$1
    local api_key=$2
    local outfile=$3

    if is_valid_domain "$domain"; then
        [[ -n "$api_key" ]] && process_domain_api "$domain" "$api_key" "$outfile"
        process_domain_noapi "$domain" "$outfile"
    else
        echo -e "${RED}[ERROR]${NC} Invalid domain: $domain"
    fi
}

# Help
show_help() {
    echo -e "Usage: $0 [options]\n"
    echo "Options:"
    echo "  -d <domain>       Process single domain"
    echo "  -f <file>         Process domains from file"
    echo "  -o <outfile>      Save output to specific file"
    echo "  -k <apikey>       Use API key (overrides stored key)"
    echo "  -h                Show help"
    echo -e "\nIf no options are given, interactive mode starts."
}

# ========================= MAIN =========================
check_dependencies

API_KEY=$(load_api_key)

# Parse flags
while getopts "d:f:o:k:h" opt; do
    case $opt in
        d) DOMAIN=$OPTARG ;;
        f) FILE=$OPTARG ;;
        o) OUTFILE=$OPTARG ;;
        k) API_KEY=$OPTARG; save_api_key "$API_KEY" ;;
        h) show_help; exit 0 ;;
        *) show_help; exit 1 ;;
    esac
done

# Default output if not given
if [[ -z "$OUTFILE" ]]; then
    OUTDIR="logs_otx"
    mkdir -p "$OUTDIR"
    OUTFILE="$OUTDIR/output.txt"
fi

# Flag mode
if [[ -n "$DOMAIN" ]]; then
    process_domain "$DOMAIN" "$API_KEY" "$OUTFILE"
    exit 0
elif [[ -n "$FILE" ]]; then
    if [[ ! -f "$FILE" ]]; then
        echo -e "${RED}[ERROR]${NC} File not found: $FILE"
        exit 1
    fi
    while IFS= read -r d; do
        [[ -n "$d" ]] && process_domain "$d" "$API_KEY" "$OUTFILE"
    done < "$FILE"
    exit 0
fi

# Interactive fallback
while true; do
    echo -e "\n${BLUE}Choose an option:${NC}"
    echo -e "${GREEN}1.${NC} Process single domain"
    echo -e "${GREEN}2.${NC} Process domains from file"
    echo -e "${GREEN}q.${NC} Quit"
    echo -n -e "${BLUE}Choice: ${NC}"
    read -r choice
    case "${choice,,}" in
        1) echo -n "Enter domain: "; read -r d; process_domain "$d" "$API_KEY" "$OUTFILE" ;;
        2) echo -n "Enter file path: "; read -r f; [[ -f "$f" ]] || { echo "File not found"; continue; }
           while IFS= read -r d; do [[ -n "$d" ]] && process_domain "$d" "$API_KEY" "$OUTFILE"; done < "$f" ;;
        q) exit 0 ;;
        *) echo "Invalid choice" ;;
    esac
done
