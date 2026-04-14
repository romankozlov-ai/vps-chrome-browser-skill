#!/bin/bash
# Start Chrome with CDP for VPS browser automation

CHROME_PID=$(pgrep -f "remote-debugging-port=9222" | head -1)

if [ -n "$CHROME_PID" ]; then
    echo "Chrome already running (PID: $CHROME_PID)"
    echo "Checking connection..."
    if curl -s http://127.0.0.1:9222/json/version > /dev/null; then
        echo "Chrome CDP is active on port 9222"
        curl -s http://127.0.0.1:9222/json/version | head -3
        exit 0
    else
        echo "Chrome not responding, restarting..."
        kill $CHROME_PID 2>/dev/null
        sleep 2
    fi
fi

# Auto-detect available browser
CHROME_BIN=""
for cmd in chromium-browser google-chrome-stable google-chrome chrome chromium; do
    if command -v $cmd &> /dev/null; then
        CHROME_BIN=$cmd
        echo "Found browser: $CHROME_BIN"
        break
    fi
done

if [ -z "$CHROME_BIN" ]; then
    echo "Error: No Chrome/Chromium found!"
    echo "Install with: sudo apt-get install chromium-browser"
    exit 1
fi

echo "Starting Chrome with CDP..."

$CHROME_BIN \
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

CHROME_PID=$!
echo "Chrome started with PID: $CHROME_PID"

# Wait for Chrome to be ready
echo "Waiting for Chrome to be ready..."
for i in {1..10}; do
    if curl -s http://127.0.0.1:9222/json/version > /dev/null 2>&1; then
        echo "Chrome CDP is ready on port 9222!"
        curl -s http://127.0.0.1:9222/json/version | head -3
        exit 0
    fi
    sleep 1
done

echo "Timeout waiting for Chrome to start. Check /tmp/chrome.log"
cat /tmp/chrome.log | tail -20
