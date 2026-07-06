#!/usr/bin/env python3
"""
PhysProof Dashboard — DESKTOP UI/UX audit capture harness.

For each (route, width) it captures:
  - a full-page PNG  (route__WxFULL.png)
  - an above-the-fold viewport PNG (route__Wxfold.png)
  - a metrics JSON (route__W.json) with the things that break DESKTOP UX:
      * horizontal overflow (scrollWidth > innerWidth) + offending elements
      * content-width utilisation (widest main container vs viewport -> big gutters)
      * tiny click targets (visible a/button/[role=button] < 24px)
      * tiny fonts (visible text computed font-size < 12px)
      * long text lines (paragraph used width in ch > 95)
      * low-contrast text (WCAG ratio < 4.5 for normal, < 3 for large)  [best effort]
      * console errors / page errors
      * document height, element count

Plus best-effort INTERACTION-STATE shots on the home route (command palette,
More menu, proof-kind modal).

Usage: .venv/bin/python .work/desktop-audit/capture.py [--url BASE]
"""
import json, os, sys, time
from playwright.sync_api import sync_playwright

BASE = "https://physproof.thisness.us"
if "--url" in sys.argv:
    BASE = sys.argv[sys.argv.index("--url") + 1].rstrip("/")

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "shots")
os.makedirs(OUT, exist_ok=True)

# Desktop widths: 1366 = most common desktop res; 1920 = second most common.
WIDTHS = [1366, 1920]
# A handful get an ultrawide stress shot too.
WIDE = [2560]
WIDE_ROUTES = {"/", "/sorrys", "/awareness", "/cyclic-universe"}

SPA_ROUTES = [
    "/", "/live", "/sorrys", "/awareness/live", "/falsifiers",
    "/lessons", "/honest-history", "/axiom-simulator", "/glossary",
]
PAPER_ROUTES = [
    "/awareness", "/in-verse", "/chiang-reply", "/compression-intelligence",
    "/yang-mills", "/bootstrap", "/gup", "/riemann", "/signed-riesz",
    "/cyclic-universe", "/validation-as-proof",
    "/the-field-that-wants-me", "/wheeler-universe",
]
ROUTES = SPA_ROUTES + PAPER_ROUTES

# JS run once after load to measure DESKTOP-relevant UX problems.
METRICS_JS = r"""
() => {
  const W = window.innerWidth, H = window.innerHeight;
  const out = { viewport: {w: W, h: H} };
  const de = document.documentElement;
  out.scrollWidth = de.scrollWidth;
  out.scrollHeight = de.scrollHeight;
  out.hOverflowPx = Math.max(0, de.scrollWidth - W);

  const vis = (el) => {
    const r = el.getBoundingClientRect();
    const s = getComputedStyle(el);
    if (s.display==='none'||s.visibility==='hidden'||parseFloat(s.opacity)===0) return null;
    if (r.width<=0||r.height<=0) return null;
    return r;
  };
  const sel = (el) => {
    let s = el.tagName.toLowerCase();
    if (el.id) s += '#'+el.id;
    if (el.className && typeof el.className==='string')
      s += '.'+el.className.trim().split(/\s+/).slice(0,3).join('.');
    return s;
  };

  // overflow offenders
  const off = [];
  document.querySelectorAll('*').forEach(el=>{
    const r = el.getBoundingClientRect();
    if (r.right > W + 2) off.push({sel: sel(el), right: Math.round(r.right), w: Math.round(r.width)});
  });
  off.sort((a,b)=>b.right-a.right);
  out.overflowOffenders = off.slice(0,12);

  // widest main containers (content-width utilisation / gutters)
  const mains = [];
  document.querySelectorAll('main, .graph-wrap, .content, .container, [class*="wrap"], [class*="panel"], section, article')
    .forEach(el=>{
      const r = vis(el); if(!r) return;
      mains.push({sel: sel(el), w: Math.round(r.width), left: Math.round(r.left)});
    });
  mains.sort((a,b)=>b.w-a.w);
  out.widestContainers = mains.slice(0,8);
  out.maxContentWidth = mains.length ? mains[0].w : 0;
  out.contentUtilisation = mains.length ? +(mains[0].w / W).toFixed(2) : null;

  // tiny click targets
  const small = [];
  document.querySelectorAll('a, button, [role="button"], input[type="checkbox"], select').forEach(el=>{
    const r = vis(el); if(!r) return;
    if ((r.width<24||r.height<24) && (el.offsetParent!==null))
      small.push({sel: sel(el), w: Math.round(r.width), h: Math.round(r.height), text:(el.textContent||'').trim().slice(0,30)});
  });
  out.tinyTargets = small.slice(0,25);
  out.tinyTargetCount = small.length;

  // tiny fonts on visible text
  const tiny = new Map();
  document.querySelectorAll('*').forEach(el=>{
    if (!el.childNodes) return;
    let hasText=false;
    el.childNodes.forEach(n=>{ if(n.nodeType===3 && n.textContent.trim().length>0) hasText=true; });
    if(!hasText) return;
    const r = vis(el); if(!r) return;
    const fs = parseFloat(getComputedStyle(el).fontSize);
    if (fs && fs < 12) {
      const k = sel(el)+'@'+fs;
      if(!tiny.has(k)) tiny.set(k,{sel:sel(el), fontSize:+fs.toFixed(1), text:(el.textContent||'').trim().slice(0,40)});
    }
  });
  out.tinyFonts = Array.from(tiny.values()).slice(0,25);
  out.tinyFontCount = tiny.size;

  // long lines (paragraphs whose used width / avg char width > 95ch)
  const longl = [];
  document.querySelectorAll('p, li, .mreport-prose p').forEach(el=>{
    const r = vis(el); if(!r) return;
    const fs = parseFloat(getComputedStyle(el).fontSize)||14;
    const approxCh = r.width / (fs*0.5);  // ~0.5em avg char advance
    if (approxCh > 95 && (el.textContent||'').trim().length > 120)
      longl.push({sel: sel(el), widthPx: Math.round(r.width), approxCh: Math.round(approxCh)});
  });
  out.longLines = longl.slice(0,12);
  out.longLineCount = longl.length;

  // contrast (best effort): sample visible text elements, compute fg vs effective bg
  const parseRGB = (s)=>{ const m=s.match(/rg.*?\(([^)]+)\)/); if(!m) return null;
    const p=m[1].split(',').map(x=>parseFloat(x)); return {r:p[0],g:p[1],b:p[2],a:p[3]===undefined?1:p[3]}; };
  const lum = (c)=>{ const f=(v)=>{v/=255; return v<=0.03928? v/12.92 : Math.pow((v+0.055)/1.055,2.4);};
    return 0.2126*f(c.r)+0.7152*f(c.g)+0.0722*f(c.b); };
  const effBg = (el)=>{ let n=el; while(n && n!==document.documentElement){ const b=parseRGB(getComputedStyle(n).backgroundColor);
    if(b && b.a>0.5) return b; n=n.parentElement; } return {r:13,g:13,b:13,a:1}; };  // assume near-black bg
  const ratio = (a,b)=>{ const L1=lum(a),L2=lum(b); const hi=Math.max(L1,L2),lo=Math.min(L1,L2); return (hi+0.05)/(lo+0.05); };
  const lowc = [];
  let sampled=0;
  const tels = document.querySelectorAll('p, span, a, li, td, th, label, .stat, [class*="stat"], h1,h2,h3,h4,small');
  for (const el of tels){
    if (sampled>1200) break;
    let hasText=false; el.childNodes && el.childNodes.forEach(n=>{ if(n.nodeType===3 && n.textContent.trim().length>1) hasText=true; });
    if(!hasText) continue;
    const r = vis(el); if(!r) continue;
    sampled++;
    const cs = getComputedStyle(el);
    const fg = parseRGB(cs.color); if(!fg||fg.a<0.5) continue;
    const bg = effBg(el);
    const fs = parseFloat(cs.fontSize)||14; const bold = (parseInt(cs.fontWeight)||400)>=700;
    const large = fs>=24 || (fs>=18.66 && bold);
    const cr = ratio(fg,bg);
    const need = large?3.0:4.5;
    if (cr < need) lowc.push({sel:sel(el), ratio:+cr.toFixed(2), need, fontSize:+fs.toFixed(1),
      fg:`${Math.round(fg.r)},${Math.round(fg.g)},${Math.round(fg.b)}`, bg:`${Math.round(bg.r)},${Math.round(bg.g)},${Math.round(bg.b)}`,
      text:(el.textContent||'').trim().slice(0,40)});
  }
  lowc.sort((a,b)=>a.ratio-b.ratio);
  out.lowContrast = lowc.slice(0,25);
  out.lowContrastCount = lowc.length;
  out.contrastSampled = sampled;

  out.elementCount = document.querySelectorAll('*').length;
  return out;
}
"""

def slug(route):
    s = route.strip("/").replace("/", "_") or "home"
    return s

def capture(page, route, width, console_errs, page_errs, suffix=""):
    url = BASE + route
    rec = {"route": route, "width": width, "url": url}
    console_errs.clear(); page_errs.clear()
    try:
        page.set_viewport_size({"width": width, "height": 900})
        page.goto(url, wait_until="load", timeout=45000)
    except Exception as e:
        rec["nav_error"] = str(e)[:200]
    # settle for SPA client render + data fetch + fonts/MathJax
    try:
        page.wait_for_load_state("networkidle", timeout=15000)
    except Exception:
        pass
    time.sleep(2.2)
    try:
        m = page.evaluate(METRICS_JS)
        rec.update(m)
    except Exception as e:
        rec["metrics_error"] = str(e)[:200]
    rec["consoleErrors"] = list(console_errs)[:30]
    rec["pageErrors"] = list(page_errs)[:30]
    base = f"{slug(route)}__{width}{suffix}"
    try:
        page.screenshot(path=os.path.join(OUT, base + "_fold.png"), full_page=False)
        page.screenshot(path=os.path.join(OUT, base + "_FULL.png"), full_page=True)
    except Exception as e:
        rec["shot_error"] = str(e)[:200]
    with open(os.path.join(OUT, base + ".json"), "w") as f:
        json.dump(rec, f, indent=2)
    print(f"  {route} @ {width}{suffix}: overflow={rec.get('hOverflowPx')} "
          f"lowContrast={rec.get('lowContrastCount')} tinyTargets={rec.get('tinyTargetCount')} "
          f"tinyFonts={rec.get('tinyFontCount')} util={rec.get('contentUtilisation')} "
          f"consoleErr={len(rec.get('consoleErrors',[]))}", flush=True)
    return rec

def main():
    print(f"Capturing DESKTOP audit from {BASE}", flush=True)
    summary = []
    with sync_playwright() as p:
        browser = p.chromium.launch(args=["--force-color-profile=srgb"])
        ctx = browser.new_context(device_scale_factor=1,
            user_agent="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36")
        # dismiss the first-visit welcome card so we see real content
        ctx.add_init_script("try{localStorage.setItem('physproof.welcome.dismissed.v1','1');}catch(e){}")
        page = ctx.new_page()
        console_errs, page_errs = [], []
        page.on("console", lambda msg: console_errs.append(msg.text[:200]) if msg.type=="error" else None)
        page.on("pageerror", lambda err: page_errs.append(str(err)[:200]))

        for route in ROUTES:
            for w in WIDTHS:
                summary.append(capture(page, route, w, console_errs, page_errs))
            if route in WIDE_ROUTES:
                for w in WIDE:
                    summary.append(capture(page, route, w, console_errs, page_errs))

        # --- interaction states on home @ 1440 (best effort) ---
        try:
            page.set_viewport_size({"width": 1440, "height": 900})
            page.goto(BASE + "/", wait_until="networkidle", timeout=45000)
            time.sleep(2.0)
            # welcome card (fresh, NOT dismissed) — separate context
        except Exception:
            pass
        def interact(name, fn):
            try:
                fn()
                time.sleep(1.0)
                page.screenshot(path=os.path.join(OUT, f"home__1440_state_{name}.png"), full_page=False)
                print(f"  state:{name} captured", flush=True)
            except Exception as e:
                print(f"  state:{name} FAILED: {str(e)[:120]}", flush=True)
        interact("cmdk", lambda: page.keyboard.press("Control+k"))
        try: page.keyboard.press("Escape"); time.sleep(0.4)
        except Exception: pass
        interact("more_menu", lambda: page.get_by_text("More", exact=True).first.click(timeout=4000))
        try: page.keyboard.press("Escape"); time.sleep(0.4)
        except Exception: pass

        # welcome card on a fresh context (not dismissed)
        try:
            ctx2 = browser.new_context(device_scale_factor=1)
            pg2 = ctx2.new_page()
            pg2.set_viewport_size({"width":1440,"height":900})
            pg2.goto(BASE + "/", wait_until="networkidle", timeout=45000)
            time.sleep(2.2)
            pg2.screenshot(path=os.path.join(OUT,"home__1440_state_welcome.png"), full_page=False)
            print("  state:welcome captured", flush=True)
            ctx2.close()
        except Exception as e:
            print(f"  state:welcome FAILED: {str(e)[:120]}", flush=True)

        # light theme on home (toggle via localStorage if supported)
        try:
            ctx3 = browser.new_context(device_scale_factor=1)
            ctx3.add_init_script("try{localStorage.setItem('physproof.welcome.dismissed.v1','1');localStorage.setItem('physproof.theme','light');localStorage.setItem('theme','light');}catch(e){}")
            pg3 = ctx3.new_page()
            pg3.set_viewport_size({"width":1440,"height":900})
            pg3.goto(BASE + "/", wait_until="networkidle", timeout=45000)
            time.sleep(2.2)
            pg3.screenshot(path=os.path.join(OUT,"home__1440_state_lighttheme.png"), full_page=False)
            print("  state:lighttheme captured", flush=True)
            ctx3.close()
        except Exception as e:
            print(f"  state:lighttheme FAILED: {str(e)[:120]}", flush=True)

        browser.close()
    with open(os.path.join(OUT, "_summary.json"), "w") as f:
        json.dump(summary, f, indent=2)
    print(f"\nDONE. {len(summary)} captures + states -> {OUT}", flush=True)

if __name__ == "__main__":
    main()
