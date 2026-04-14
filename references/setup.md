# VPS Chrome Setup Guide

## Installation

### Step 1: Install Chrome/Chromium

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y chromium-browser

# Or install Chrome
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list
sudo apt-get update
sudo apt-get install -y google-chrome-stable
```

### Step 2: Install Playwright

```bash
pip3 install playwright
playwright install chromium
```

### Step 3: Start Chrome with CDP

Create startup script `start-chrome.sh`:

```bash
#!/bin/bash
pkill chromium 2>/dev/null
sleep 1

chromium-browser \
  --remote-debugging-port=9222 \
  --no-sandbox \
  --disable-setuid-sandbox \
  --disable-dev-shm-usage \
  --disable-accelerated-2d-canvas \
  --disable-gpu \
  --headless=new \
  --hide-scrollbars \
  --mute-audio \
  --window-size=1920,1080 \
  --disable-background-networking \
  --disable-background-timer-throttling \
  --disable-backgrounding-occluded-windows \
  --disable-breakpad \
  --disable-component-update \
  --disable-default-apps \
  --disable-features=TranslateUI \
  --disable-hang-monitor \
  --disable-ipc-flooding-protection \
  --disable-popup-blocking \
  --disable-prompt-on-repost \
  --disable-renderer-backgrounding \
  --force-color-profile=srgb \
  --metrics-recording-only \
  --safebrowsing-disable-auto-update \
  --password-store=basic \
  --use-mock-keychain \
  > /tmp/chrome.log 2>&1 &

echo "Chrome started on port 9222"
sleep 2
curl -s http://127.0.0.1:9222/json/version
```

### Step 4: Verify

```bash
# Test connection
curl -s http://127.0.0.1:9222/json/version

# Expected output:
# {
#   "Browser": "Chrome/XX.X.XXXX.XX",
#   "Protocol-Version": "1.3",
#   "webSocketDebuggerUrl": "ws://localhost:9222/devtools/browser/..."
# }
```

## Environment Variables

```bash
# Add to ~/.bashrc or ~/.zshrc
export CHROME_CDP_URL="http://127.0.0.1:9222"
export PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH="/usr/bin/chromium-browser"
```

## Systemd Service (Optional)

Create `/etc/systemd/system/chrome-cdp.service`:

```ini
[Unit]
Description=Chrome CDP Service
After=network.target

[Service]
Type=simple
User=your-user
ExecStart=/usr/bin/chromium-browser --remote-debugging-port=9222 --no-sandbox --disable-gpu --headless=new
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Enable:
```bash
sudo systemctl enable chrome-cdp
sudo systemctl start chrome-cdp
```
