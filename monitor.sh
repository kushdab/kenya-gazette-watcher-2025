#!/bin/bash

# Kenya Gazette Watcher 2025
# A script to monitor Kenya Law Gazette portal for specific keywords

# --- Configuration ---
BASE_URL="http://kenyalaw.org/kenya_gazette/gazette/volume/"
DOWNLOAD_DIR="./downloads"
DATA_DIR="./data"
SEEN_LOG="$DATA_DIR/seen_gazettes.txt"
KEYWORDS=("Land Act" "Insolvency" "Public Auction" "Liquidation" "Trademark")
USER_AGENT="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/110.0.0.0 Safari/537.36"

# Create directories
mkdir -p "$DOWNLOAD_DIR" "$DATA_DIR"
touch "$SEEN_LOG"

# Check dependencies
for cmd in curl pdftotext grep; do
    if ! command -v $cmd &> /dev/null; then
        echo "Error: $cmd is not installed. Please install it first."
        exit 1
    fi
done

echo "[$(date)] Starting Kenya Gazette Watcher..."

# 1. Fetch the main Gazette listing page
echo "Fetching latest Gazette listings..."
listing_html=$(curl -s -L -A "$USER_AGENT" "$BASE_URL")

# 2. Extract PDF links (Scraping logic based on Kenya Law structure)
# This regex looks for typical link patterns in the table/list
pdf_links=$(echo "$listing_html" | grep -oP 'http://kenyalaw.org/kenya_gazette/gazette/download/[^"]+' | sort -u)

if [ -z "$pdf_links" ]; then
    echo "No PDF links found. Checking alternative selectors..."
    # Fallback for relative paths
    pdf_links=$(echo "$listing_html" | grep -oP '/kenya_gazette/gazette/download/[^"]+' | sed "s|^|http://kenyalaw.org|" | sort -u)
fi

# 3. Process each link
for url in $pdf_links; do
    filename=$(basename "$url").pdf
    filepath="$DOWNLOAD_DIR/$filename"

    # Check if we have already processed this ID
    if grep -q "$url" "$SEEN_LOG"; then
        continue
    fi

    echo "New Gazette found: $url"
    echo "Downloading..."
    
    # Download the PDF
    curl -s -L -A "$USER_AGENT" "$url" -o "$filepath"

    if [ $? -eq 0 ]; then
        echo "Processing $filename..."
        
        # Convert PDF to text (in memory or temp file)
        content=$(pdftotext "$filepath" -)
        
        # Check for keywords
        match_found=false
        for kw in "${KEYWORDS[@]}"; do
            if echo "$content" | grep -qi "$kw"; then
                echo "[MATCH] Found keyword '$kw' in $filename"
                match_found=true
            fi
        done

        if [ "$match_found" = true ]; then
            echo "$url" >> "$SEEN_LOG"
            echo "Notification: Match found in $filename. File kept in $DOWNLOAD_DIR."
        else
            echo "No keywords matched. Removing local copy."
            rm "$filepath"
            echo "$url" >> "$SEEN_LOG"
        fi
    else
        echo "Failed to download $url"
    fi
done

echo "[$(date)] Scan complete."