#!/usr/bin/env python3
"""Post-fix local verification capture. Renders the CHANGED routes against a local
wrangler dev server, light + dark, so the fixes can be eyeballed before deploy.
Usage: .venv/bin/python .work/desktop-audit/verify.py [--url http://localhost:8787]"""
import os, sys, time
from playwright.sync_api import sync_playwright

BASE = "http://localhost:8787"
if "--url" in sys.argv:
    BASE = sys.argv[sys.argv.index("--url") + 1].rstrip("/")
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "verify")
os.makedirs(OUT, exist_ok=True)

# (route, widths, also_dark)
JOBS = [
    ("/", [1366, 1920], True),               # nav (More + ⌘K), stats compaction n/a (graph), welcome
    ("/live", [1920], True),                 # narrative line-cap
    ("/sorrys", [1920], True),               # widened grid, meta font, stats compaction
    ("/axiom-simulator", [1366], True),      # dependent default-select + sort control
    ("/falsifiers", [1366], False),          # shared status pill, no stranding
    ("/awareness/live", [1366], False),      # shared status pill
    ("/honest-history", [1366], False),      # gridlines/ticks
    ("/lessons", [1366], False),
    ("/glossary", [1366, 1920], True),       # THEME fix (light should now be light!)
    ("/awareness", [1366], False),           # masthead spec
    ("/yang-mills", [1366], False),          # dateline
    ("/chiang-reply", [1366], False),        # disclaimer/abstract
    ("/the-field-that-wants-me", [1366], False),  # TOC contrast
]

def slug(r): return r.strip("/").replace("/", "_") or "home"

def cap(ctx, route, w, tag):
    pg = ctx.new_page()
    cerr = []
    pg.on("console", lambda m: cerr.append(m.text[:140]) if m.type == "error" else None)
    try:
        pg.set_viewport_size({"width": w, "height": 900})
        pg.goto(BASE + route, wait_until="load", timeout=40000)
        try: pg.wait_for_load_state("networkidle", timeout=12000)
        except Exception: pass
        time.sleep(2.0)
        pg.screenshot(path=os.path.join(OUT, f"{slug(route)}__{w}_{tag}_fold.png"), full_page=False)
        print(f"  {route}@{w} {tag}  consoleErr={len(cerr)}" + (f" {cerr[:2]}" if cerr else ""), flush=True)
    except Exception as e:
        print(f"  {route}@{w} {tag} FAIL: {str(e)[:120]}", flush=True)
    finally:
        pg.close()

def main():
    print(f"VERIFY capture from {BASE}", flush=True)
    with sync_playwright() as p:
        br = p.chromium.launch(args=["--force-color-profile=srgb"])
        light = br.new_context(device_scale_factor=1)
        light.add_init_script("try{localStorage.setItem('physproof.welcome.dismissed.v1','1');}catch(e){}")
        dark = br.new_context(device_scale_factor=1, color_scheme="dark")
        dark.add_init_script("try{localStorage.setItem('physproof.welcome.dismissed.v1','1');}catch(e){}")
        for route, widths, also_dark in JOBS:
            for w in widths:
                cap(light, route, w, "light")
                if also_dark:
                    cap(dark, route, w, "dark")
        # welcome card (fresh, not dismissed) on home
        wc = br.new_context(device_scale_factor=1)
        cap(wc, "/", 1440, "welcomefresh") if False else None
        pg = wc.new_page(); pg.set_viewport_size({"width":1440,"height":900})
        try:
            pg.goto(BASE + "/", wait_until="networkidle", timeout=40000); time.sleep(2.0)
            pg.screenshot(path=os.path.join(OUT, "home__1440_welcomecard.png"), full_page=False)
            print("  welcome card captured", flush=True)
        except Exception as e: print("  welcome FAIL", str(e)[:100], flush=True)
        br.close()
    print(f"DONE -> {OUT}", flush=True)

if __name__ == "__main__":
    main()
