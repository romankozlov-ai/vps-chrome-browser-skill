#!/usr/bin/env python3
"""
Basic browser automation script for VPS Chrome.
Usage: python open_page.py <url> [screenshot_path]
"""

from playwright.sync_api import sync_playwright
import sys

def main():
    url = sys.argv[1] if len(sys.argv) > 1 else "https://example.com"
    screenshot = sys.argv[2] if len(sys.argv) > 2 else "/tmp/screenshot.png"
    
    with sync_playwright() as p:
        browser = p.chromium.connect_over_cdp("http://127.0.0.1:9222")
        context = browser.contexts[0] if browser.contexts else browser.new_context()
        page = context.pages[0] if context.pages else context.new_page()
        
        print(f"Opening {url}...")
        page.goto(url, wait_until="domcontentloaded", timeout=60000)
        page.wait_for_load_state("networkidle")
        
        page.screenshot(path=screenshot, full_page=True)
        print(f"Screenshot saved: {screenshot}")
        print(f"Title: {page.title()}")
        
        browser.close()

if __name__ == "__main__":
    main()
