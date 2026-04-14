# Docker Chrome Setup

## Quick Start with Docker

```bash
# Run Chrome in Docker with CDP
docker run -d \
  --name chrome-cdp \
  -p 9222:9222 \
  -p 5900:5900 \
  -p 6080:6080 \
  --cap-add=SYS_ADMIN \
  -v /tmp/chrome-data:/data \
  browserless/chrome:latest

# Or use selenium/standalone-chrome
docker run -d \
  --name chrome-cdp \
  -p 9222:9222 \
  -p 7900:7900 \
  --shm-size="2g" \
  selenium/standalone-chrome:latest
```

## Connect from Playwright

```python
from playwright.sync_api import sync_playwright

# If Chrome in Docker on same host
with sync_playwright() as p:
    browser = p.chromium.connect_over_cdp("http://localhost:9222")
    # ... use browser

# If Docker on different IP
with sync_playwright() as p:
    browser = p.chromium.connect_over_cdp("http://172.17.0.2:9222")
    # ... use browser
```

## Docker Compose Example

```yaml
version: '3.8'

services:
  chrome:
    image: browserless/chrome:latest
    ports:
      - "9222:9222"
      - "5900:5900"
    environment:
      - DEBUG=browserless:*
      - MAX_CONCURRENT_SESSIONS=10
      - CONNECTION_TIMEOUT=60000
    shm_size: "2gb"
    cap_add:
      - SYS_ADMIN
```

## VNC Access (for debugging)

```bash
# Connect via VNC viewer to localhost:5900
# Default password: secret

# Or use noVNC web interface
open http://localhost:6080
```
