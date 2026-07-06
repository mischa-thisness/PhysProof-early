#!/usr/bin/env python3
"""Dark-theme companion capture (prefers-color-scheme: dark -> light-dark() resolves dark).
Focused on theme-dependent routes for a contrast/legibility pass. Writes <slug>__<w>_dark_*.png."""
import json, os, sys, time
from playwright.sync_api import sync_playwright

BASE = "https://physproof.thisness.us"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "shots")
os.makedirs(OUT, exist_ok=True)

# theme matters most on the data-dense SPA chrome; sample papers too.
JOBS = [
    ("/", [1366, 1920]),
    ("/live", [1366, 1920]),
    ("/sorrys", [1366]),
    ("/awareness/live", [1366]),
    ("/falsifiers", [1366]),
    ("/lessons", [1366]),
    ("/honest-history", [1366]),
    ("/axiom-simulator", [1366]),
    ("/glossary", [1366]),
    ("/awareness", [1366]),
    ("/cyclic-universe", [1366]),
]

def slug(route):
    return route.strip("/").replace("/", "_") or "home"

def main():
    print(f"DARK capture from {BASE}", flush=True)
    with sync_playwright() as p:
        browser = p.chromium.launch(args=["--force-color-profile=srgb"])
        ctx = browser.new_context(device_scale_factor=1, color_scheme="dark",
            user_agent="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36")
        ctx.add_init_script("try{localStorage.setItem('physproof.welcome.dismissed.v1','1');}catch(e){}")
        page = ctx.new_page()
        cerr = []
        page.on("console", lambda m: cerr.append(m.text[:160]) if m.type=="error" else None)
        for route, widths in JOBS:
            for w in widths:
                cerr.clear()
                try:
                    page.set_viewport_size({"width": w, "height": 900})
                    page.goto(BASE + route, wait_until="load", timeout=45000)
                    try: page.wait_for_load_state("networkidle", timeout=12000)
                    except Exception: pass
                    time.sleep(2.0)
                    base = f"{slug(route)}__{w}_dark"
                    page.screenshot(path=os.path.join(OUT, base + "_fold.png"), full_page=False)
                    if w == 1366:
                        page.screenshot(path=os.path.join(OUT, base + "_FULL.png"), full_page=True)
                    print(f"  {route}@{w} dark  consoleErr={len(cerr)}", flush=True)
                except Exception as e:
                    print(f"  {route}@{w} dark FAILED: {str(e)[:120]}", flush=True)
        browser.close()
    print("DONE dark", flush=True)

if __name__ == "__main__":
    main()
