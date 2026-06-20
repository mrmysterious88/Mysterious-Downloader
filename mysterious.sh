#!/bin/bash
# ============================================================
#   MYSTERIOUS DOWNLOADER
#   Social Media Video/Audio Downloader (powered by yt-dlp)
#   Supports: Instagram | YouTube | TikTok | Twitter/X | Facebook
# ============================================================

GREEN='\033[1;32m'
CYAN='\033[1;36m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
NC='\033[0m'

SAVE_DIR="$HOME/MysteriousDownloads"
LOG_FILE="$SAVE_DIR/history.log"

mkdir -p "$SAVE_DIR"

# ---------------- Banner ----------------
show_banner() {
    clear
    echo -e "${GREEN}"
    cat << "EOF"
#     # #     #  ##### ####### ####### ######  #######  #####  #     # #####
##   ##  #   #  #         #    #       #     #    #    #     # #     # #
# # # #   # #    ####     #    #####   ######     #    #     # #     #  ####
#  #  #    #         #    #    #       #   #      #    #     # #     #     #
#     #    #    #     #   #    #       #    #     #    #     # #     # #    #
#     #    #     #####    #    ####### #     #    #     #####   #####  #####
EOF
    echo -e "${NC}"
    echo -e "${CYAN}        Social Media Video & Audio Downloader${NC}"
    echo -e "${YELLOW}        Instagram | YouTube | TikTok | Twitter/X | Facebook${NC}"
    echo "----------------------------------------------------------------------"
}

# ---------------- Auto Setup (runs every time, installs only if missing) ----------------
setup_requirements() {
    if ! command -v python3 &> /dev/null; then
        echo -e "${YELLOW}[*] python3 nahi mila, install kar raha hoon...${NC}"
        if command -v pkg &> /dev/null; then pkg install -y python; else apt-get install -y python3; fi
    fi

    if ! command -v pip &> /dev/null && ! command -v pip3 &> /dev/null; then
        echo -e "${YELLOW}[*] pip nahi mila, install kar raha hoon...${NC}"
        if command -v pkg &> /dev/null; then pkg install -y python-pip; else apt-get install -y python3-pip; fi
    fi

    if ! command -v yt-dlp &> /dev/null; then
        echo -e "${YELLOW}[*] yt-dlp aur requirements install ho rahi hain (sirf pehli dafa)...${NC}"
        if [ -f "$(dirname "$0")/requirements.txt" ]; then
            pip install -r "$(dirname "$0")/requirements.txt" --break-system-packages -q 2>/dev/null \
                || pip install -r "$(dirname "$0")/requirements.txt" -q
        else
            pip install -U yt-dlp --break-system-packages -q 2>/dev/null || pip install -U yt-dlp -q
        fi
        echo -e "${GREEN}[+] Setup complete!${NC}"
        sleep 1
    fi
}

# ---------------- Download Function ----------------
download_video() {
    local link="$1"
    local mode="$2"   # 1 = video, 2 = audio only
    local outtmpl="$SAVE_DIR/MYSTERIOUS_%(title).60s_%(id)s.%(ext)s"

    echo -e "${CYAN}[*] Download shuru ho raha hai...${NC}"

    if [ "$mode" == "2" ]; then
        yt-dlp -x --audio-format mp3 -o "$outtmpl" "$link"
    else
        yt-dlp -f "bv*+ba/b" --merge-output-format mp4 -o "$outtmpl" "$link"
    fi

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}[+] Download mukammal!${NC}"
        echo "$(date '+%Y-%m-%d %H:%M') | $link" >> "$LOG_FILE"
        return 0
    else
        echo -e "${RED}[!] Download fail ho gayi. Link check karein.${NC}"
        return 1
    fi
}

# ---------------- Gallery Copy (Termux) ----------------
offer_gallery_copy() {
    if [ -d "/sdcard/Download" ]; then
        read -p "Gallery (/sdcard/Download) me copy kar doon? (y/n): " choice
        if [ "$choice" == "y" ] || [ "$choice" == "Y" ]; then
            cp "$SAVE_DIR"/*.mp4 "$SAVE_DIR"/*.mp3 /sdcard/Download/ 2>/dev/null
            echo -e "${GREEN}[+] Gallery me copy ho gaya.${NC}"
        fi
    fi
}

# ================= MAIN =================
setup_requirements
show_banner

while true; do
    echo ""
    read -p "Link paste karein (ya 'q' likh kar exit karein): " link

    if [ "$link" == "q" ] || [ "$link" == "Q" ]; then
        echo -e "${CYAN}Allah Hafiz! 👋${NC}"
        break
    fi

    if [ -z "$link" ]; then
        echo -e "${RED}Link khali hai, dobara try karein.${NC}"
        continue
    fi

    echo "1) Video"
    echo "2) Audio (MP3)"
    read -p "Format choose karein [1/2]: " mode

    download_video "$link" "$mode"
    offer_gallery_copy

    echo "----------------------------------------------------------------------"
done

echo -e "${YELLOW}Saari files yahan saved hain: $SAVE_DIR${NC}"
