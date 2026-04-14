---
name: vps-chrome-browser
description: Browser automation on VPS using Playwright with Chrome/Chromium via CDP. Use when user asks to use browser on VPS, scrape websites, automate web tasks, fill forms, or interact with web pages remotely. Supports headless and headed modes, cookie persistence, and screenshot capture.
---

# VPS Chrome Browser

Browser automation skill for VPS environments using Playwright + Chrome/Chromium via Chrome DevTools Protocol (CDP).

## Prerequisites

Before using this skill, ensure Chrome/Chromium is installed and running with CDP:

```bash
# Install Chromium
sudo apt-get update && sudo apt-get install -y chromium-browser

# Start Chrome with CDP on port 9222
chromium-browser \
  --remote-debugging-port=9222 \
  --no-sandbox \
  --disable-gpu \
  --headless=new \
  --disable-dev-shm-usage \
  --window-size=1920,1080 \
  > /tmp/chrome.log 2>&1 &

# Verify it's running
curl -s http://127.0.0.1:9222/json/version
```

## Quick Start

### Basic Page Open

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.connect_over_cdp("http://127.0.0.1:9222")
    context = browser.contexts[0] if browser.contexts else browser.new_context()
    page = context.pages[0] if context.pages else context.new_page()
    
    page.goto("https://example.com", wait_until="domcontentloaded")
    page.screenshot(path="screenshot.png")
    
    browser.close()
```

### Search and Extract

```python
from playwright.sync_api import sync_playwright
import time

with sync_playwright() as p:
    browser = p.chromium.connect_over_cdp("http://127.0.0.1:9222")
    context = browser.new_context(viewport={'width': 1920, 'height': 1080})
    page = context.new_page()
    
    # Navigate
    page.goto("https://site.com", wait_until="domcontentloaded")
    time.sleep(3)
    
    # Find and fill search
    search = page.locator("input[type='search']").first
    search.fill("query")
    search.press("Enter")
    time.sleep(3)
    
    # Extract results
    items = page.locator(".product-card").all()[:5]
    for item in items:
        print(item.inner_text())
    
    browser.close()
```

## Common Patterns

### Click Element

```python
button = page.locator("button:has-text('Buy'), [data-testid='buy-button']").first
if button.count() > 0 and button.is_visible():
    button.click()
    time.sleep(3)
```

### Extract with Multiple Selectors

```python
selectors = [
    "[data-testid='product-card']",
    ".product-card",
    "[data-qaid='product_name']"
]

for selector in selectors:
    elements = page.locator(selector).all()
    if elements:
        break
```

### Cookie Persistence

```python
# Save cookies
context.storage_state(path="cookies.json")

# Load cookies
context = browser.new_context(storage_state="cookies.json")
```

### Docker Chrome Container

If using Docker container with Chrome:

```python
# Connect to Chrome in container
browser = p.chromium.connect_over_cdp("http://172.17.0.2:9222")
```

## Troubleshooting

### Chrome not running

```bash
# Check if Chrome is listening
netstat -tlnp | grep 9222

# Restart Chrome
pkill chromium
chromium-browser --remote-debugging-port=9222 --no-sandbox --disable-gpu --headless=new &
```

### Connection refused

- Check firewall rules
- Verify Chrome started with `--remote-debugging-port=9222`
- Check Docker port mapping if using container

### Site blocks automation

- Try different User-Agent
- Add delays between actions
- Use stealth plugins (see references/stealth.md)

## References

- **Setup Guide**: [references/setup.md](references/setup.md) - Detailed installation steps
- **Docker Setup**: [references/docker.md](references/docker.md) - Chrome in Docker container
- **Common Scripts**: [scripts/](scripts/) - Ready-to-use automation scripts
- **Stealth Mode**: [references/stealth.md](references/stealth.md) - Avoiding detection
