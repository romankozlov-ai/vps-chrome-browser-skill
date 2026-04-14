# VPS Chrome Browser

OpenClaw skill for browser automation on VPS using Playwright + Chrome/Chromium via CDP (Chrome DevTools Protocol).

## What It Does

- Automates **Chrome/Chromium** browser on VPS/server environments
- Works with both Google Chrome and Chromium (Chromium preferred on VPS)
- Scrapes websites and extracts data
- Fills forms and clicks buttons
- Takes screenshots
- Supports cookie persistence for logged-in sessions

## Installation

### 1. Install Chrome/Chromium (Chromium recommended for VPS)

```bash
# Option A: Install Chromium (recommended for VPS - lighter)
sudo apt-get update
sudo apt-get install -y chromium-browser

# Option B: Install Google Chrome
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list
sudo apt-get update
sudo apt-get install -y google-chrome-stable
```

### 2. Start Chrome with CDP

```bash
chmod +x scripts/start-chrome.sh
./scripts/start-chrome.sh
```

### 3. Install Playwright

```bash
pip3 install playwright
playwright install chromium
```

### 4. Add Skill to OpenClaw

```bash
# Copy skill to OpenClaw skills directory
cp -r vps-chrome-browser ~/.openclaw/skills/

# Or package and install
cd vps-chrome-browser
./scripts/package.sh
openclaw skill add vps-chrome-browser.skill
```

## Quick Start

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.connect_over_cdp("http://127.0.0.1:9222")
    page = browser.new_page()
    page.goto("https://example.com")
    page.screenshot(path="screenshot.png")
    browser.close()
```

## Included Scripts

| Script | Description |
|--------|-------------|
| `start-chrome.sh` | Start Chrome with CDP on port 9222 |
| `open_page.py` | Open URL and take screenshot |
| `search_extract.py` | Search on site and extract results |
| `package.sh` | Package skill for distribution |

## Usage Examples

### Open page and screenshot
```bash
python scripts/open_page.py https://prom.ua /tmp/screenshot.png
```

### Search and extract
```bash
python scripts/search_extract.py "laptop" https://example.com
```

## Structure

```
vps-chrome-browser/
├── SKILL.md              # Main skill file
├── scripts/
│   ├── start-chrome.sh   # Start Chrome daemon
│   ├── open_page.py      # Basic page automation
│   ├── search_extract.py # Search automation
│   └── package.sh        # Package skill
└── references/
    ├── setup.md          # Detailed setup guide
    └── docker.md         # Docker setup
```

## Docker Support

See [references/docker.md](references/docker.md) for running Chrome in Docker container.

## Troubleshooting

**Chrome not starting:**
```bash
# Check if port 9222 is available
netstat -tlnp | grep 9222

# Kill existing Chrome
pkill chromium

# Restart
./scripts/start-chrome.sh
```

**Connection refused:**
- Ensure Chrome started with `--remote-debugging-port=9222`
- Check firewall settings

## License

MIT
