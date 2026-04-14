#!/usr/bin/env python3
"""
Search and extract data from websites.
Usage: python search_extract.py <search_query> <website_url>
"""

from playwright.sync_api import sync_playwright
import sys
import time

def search_and_extract(query, site_url):
    with sync_playwright() as p:
        browser = p.chromium.connect_over_cdp("http://127.0.0.1:9222")
        context = browser.new_context(viewport={'width': 1920, 'height': 1080})
        page = context.new_page()
        
        print(f"Opening {site_url}...")
        page.goto(site_url, wait_until="domcontentloaded", timeout=60000)
        time.sleep(3)
        
        # Try to find search input
        print(f"Searching for: {query}")
        search_selectors = [
            "input[type='search']",
            "input[name='search']",
            "input[placeholder*='search']",
            "input[placeholder*='пошук']",
            "input[data-qaid='search_input']",
            "input[name='q']"
        ]
        
        search_input = None
        for selector in search_selectors:
            try:
                elem = page.locator(selector).first
                if elem.count() > 0 and elem.is_visible():
                    search_input = elem
                    break
            except:
                continue
        
        if not search_input:
            print("Search input not found!")
            page.screenshot(path="/tmp/search_failed.png")
            browser.close()
            return
        
        # Search
        search_input.fill(query)
        search_input.press("Enter")
        time.sleep(5)
        
        page.wait_for_load_state("networkidle", timeout=30000)
        
        # Extract results
        result_selectors = [
            "[data-testid='product-card']",
            ".product-card",
            ".item",
            "[data-qaid='product_name']",
            ".result"
        ]
        
        results = []
        for selector in result_selectors:
            items = page.locator(selector).all()[:5]
            if items:
                for i, item in enumerate(items, 1):
                    try:
                        text = item.inner_text().strip()
                        if text and len(text) > 10:
                            results.append(f"{i}. {text[:200]}")
                    except:
                        continue
                break
        
        print("\n=== RESULTS ===")
        for r in results:
            print(r)
        
        page.screenshot(path="/tmp/search_results.png")
        print("\nScreenshot: /tmp/search_results.png")
        
        browser.close()

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python search_extract.py '<query>' <website_url>")
        print("Example: python search_extract.py 'laptop' https://example.com")
        sys.exit(1)
    
    search_and_extract(sys.argv[1], sys.argv[2])
