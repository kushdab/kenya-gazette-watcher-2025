# Kenya Gazette Watcher 2025

A lightweight Bash-based automation tool to monitor the official Kenya Gazette publications for specific legal keywords.

## Features
- Scrapes the Kenya Law Gazette portal for the latest PDF releases.
- Maintains a history of seen Gazettes to avoid redundant downloads.
- Converts PDF content to text locally to search for user-defined keywords.
- Automatically cleans up files that do not match the criteria.

## Prerequisites
- `curl`: For fetching web pages and downloading PDFs.
- `poppler-utils`: Specifically `pdftotext` for processing PDF content.
- `grep`: For pattern matching.

On Ubuntu/Debian:
```bash
sudo apt-get update
sudo apt-get install curl poppler-utils
```

## Configuration
Open `monitor.sh` and edit the following variables:
- `KEYWORDS`: Array of strings you are interested in (e.g., Company names, "Land Act", "Succession").
- `DOWNLOAD_DIR`: Where matching Gazettes will be stored.

## Usage
1. Give execution permissions:
   ```bash
   chmod +x monitor.sh
   ```
2. Run the script:
   ```bash
   ./monitor.sh
   ```

## Automation
You can schedule this via `crontab` to run daily:
```bash
0 9 * * * /path/to/kenya-gazette-watcher-2025/monitor.sh
```

## Disclaimer
This script is intended for research and personal automation. Please respect the Kenya Law portal's `robots.txt` and do not overwhelm their servers with excessive requests.