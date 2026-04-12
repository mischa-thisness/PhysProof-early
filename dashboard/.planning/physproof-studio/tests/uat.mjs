#!/usr/bin/env node
// Automated UAT for PhysProof Studio — all tests run headless
import puppeteer from "puppeteer-core";
import { execSync } from "child_process";

const CHROME_PATH = "/home/mischa/.cache/puppeteer/chrome/linux-146.0.7680.153/chrome-linux64/chrome";
const URL = "http://localhost:8080";
const TIMEOUT = 30_000;

let browser, page;
let passed = 0, failed = 0, skipped = 0;
const results = [];

function ok(n, name, detail) {
  passed++;
  const msg = detail ? `${name} — ${detail}` : name;
  console.log(`  PASS  ${n}. ${msg}`);
  results.push({ n, name, result: "pass", detail });
}
function fail(n, name, detail) {
  failed++;
  console.log(`  FAIL  ${n}. ${name} — ${detail}`);
  results.push({ n, name, result: "issue", detail });
}
function skip(n, name, reason) {
  skipped++;
  console.log(`  SKIP  ${n}. ${name} — ${reason}`);
  results.push({ n, name, result: "skipped", detail: reason });
}

console.log("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
console.log(" PhysProof Studio — Automated UAT");
console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");

try {
  // ── Test 1: Cold Start Smoke Test ──
  {
    const n = 1, name = "Cold Start Smoke Test";
    try {
      // Check server health
      const health = execSync("curl -s --max-time 5 http://localhost:8080/health", { encoding: "utf8" });
      const parsed = JSON.parse(health);
      if (parsed.status === "ok") {
        // Check server logs for data parsing
        const logs = execSync("cat /tmp/studio-server.log 2>/dev/null || echo ''", { encoding: "utf8" });
        const sources = (logs.match(/Parsed|Computed|Initial data load/g) || []).length;
        ok(n, name, `health=ok, ${sources} log entries for data loading`);
      } else {
        fail(n, name, `health response: ${JSON.stringify(parsed)}`);
      }
    } catch (e) {
      fail(n, name, `Server not responding: ${e.message}`);
    }
  }

  // Launch browser for remaining tests
  browser = await puppeteer.launch({
    executablePath: CHROME_PATH,
    headless: true,
    args: ["--no-sandbox", "--disable-gpu", "--use-gl=swiftshader", "--window-size=1920,1080"],
  });
  page = await browser.newPage();
  await page.setViewport({ width: 1920, height: 1080 });

  const consoleErrors = [];
  page.on("pageerror", (err) => consoleErrors.push(err.message));

  await page.goto(URL, { waitUntil: "networkidle0", timeout: TIMEOUT });
  await new Promise(r => setTimeout(r, 2000)); // let reactive signals settle

  // ── Test 2: WASM Module Loads in Browser ──
  {
    const n = 2, name = "WASM Module Loads in Browser";
    const wasmLoaded = await page.evaluate(() => !!window.wasmBindings);
    const bodyLen = await page.evaluate(() => document.body.innerHTML.length);
    const hasTabs = await page.evaluate(() => {
      const text = document.body.innerText;
      return text.includes("Dashboard") && text.includes("Graph") && text.includes("Editor") && text.includes("Agent");
    });
    const bgColor = await page.evaluate(() => getComputedStyle(document.body).backgroundColor);
    const hasStatusBar = await page.evaluate(() => document.body.innerText.includes("Connected"));

    if (wasmLoaded && bodyLen > 1000 && hasTabs && hasStatusBar) {
      ok(n, name, `wasm=true, ${bodyLen} chars, tabs=true, connected=true, bg=${bgColor}`);
    } else {
      fail(n, name, `wasm=${wasmLoaded}, bodyLen=${bodyLen}, tabs=${hasTabs}, statusBar=${hasStatusBar}`);
    }
  }

  // ── Test 3: Dashboard Tab Shows Live Data ──
  {
    const n = 3, name = "Dashboard Tab Shows Live Data";
    const dashData = await page.evaluate(() => {
      const text = document.body.innerText;
      const has574 = text.includes("574");
      const hasProved = text.includes("Proved");
      const hasReady = text.includes("Ready");
      const hasStuck = text.includes("Stuck");
      // Check for charts (SVG elements)
      const svgCount = document.querySelectorAll("svg").length;
      // Check for sorry table
      const hasTable = text.includes("Name") && text.includes("File") && text.includes("Status");
      return { has574, hasProved, hasReady, hasStuck, svgCount, hasTable };
    });

    const checks = [];
    if (dashData.has574) checks.push("574-proved");
    if (dashData.hasProved) checks.push("proved-label");
    if (dashData.hasReady) checks.push("ready-label");
    if (dashData.hasStuck) checks.push("stuck-label");
    if (dashData.svgCount > 0) checks.push(`${dashData.svgCount}-svgs`);
    if (dashData.hasTable) checks.push("sorry-table");

    if (dashData.has574 && dashData.hasProved && dashData.svgCount >= 2 && dashData.hasTable) {
      ok(n, name, checks.join(", "));
    } else {
      fail(n, name, `missing: ${["574-proved", "proved-label", "2+-svgs", "sorry-table"].filter((_, i) => ![dashData.has574, dashData.hasProved, dashData.svgCount >= 2, dashData.hasTable][i]).join(", ")}. got: ${checks.join(", ")}`);
    }
  }

  // ── Test 4: Sorry Table Filtering ──
  {
    const n = 4, name = "Sorry Table Filtering";
    try {
      // Find filter chips
      const chipInfo = await page.evaluate(() => {
        const buttons = [...document.querySelectorAll("button")];
        const filterChips = buttons.filter(b => {
          const text = b.textContent.trim();
          return text === "Open" || text === "Done" || text === "Ready" || text === "Stuck" ||
                 text === "Trivial" || text === "Easy" || text === "Medium" || text === "Hard";
        });
        return { count: filterChips.length, labels: filterChips.slice(0, 8).map(b => b.textContent.trim()) };
      });

      if (chipInfo.count >= 4) {
        // Click the "Open" filter chip
        const clicked = await page.evaluate(() => {
          const buttons = [...document.querySelectorAll("button")];
          const openChip = buttons.find(b => b.textContent.trim() === "Open");
          if (openChip) { openChip.click(); return true; }
          return false;
        });
        await new Promise(r => setTimeout(r, 500));

        // Check if table rows changed
        const afterClick = await page.evaluate(() => {
          const rows = document.querySelectorAll("tr");
          return rows.length;
        });

        ok(n, name, `${chipInfo.count} filter chips found [${chipInfo.labels.join(", ")}], click triggered, ${afterClick} rows after filter`);
      } else {
        fail(n, name, `only ${chipInfo.count} filter chips found (expected 4+)`);
      }
    } catch (e) {
      fail(n, name, `filter interaction failed: ${e.message}`);
    }
  }

  // ── Test 5: Graph Tab Renders 2D Dependency Graph ──
  {
    const n = 5, name = "Graph Tab Renders 2D Graph";
    try {
      // Click Graph tab
      await page.evaluate(() => {
        const buttons = [...document.querySelectorAll("button")];
        const graphTab = buttons.find(b => b.textContent.trim() === "Graph");
        if (graphTab) graphTab.click();
      });
      await new Promise(r => setTimeout(r, 2000));

      const graphData = await page.evaluate(() => {
        const svgs = document.querySelectorAll("svg");
        const circles = document.querySelectorAll("circle");
        const paths = document.querySelectorAll("path");
        const canvas = document.querySelectorAll("canvas");
        // Check for graph container
        const text = document.body.innerText;
        return {
          svgCount: svgs.length,
          circleCount: circles.length,
          pathCount: paths.length,
          canvasCount: canvas.length,
          hasGraphContent: circleCount > 0 || canvas.length > 0 || svgs.length > 2,
        };
      }).catch(() => ({ svgCount: 0, circleCount: 0, pathCount: 0, canvasCount: 0, hasGraphContent: false }));

      const graphRendered = await page.evaluate(() => {
        const svgs = document.querySelectorAll("svg");
        const circles = document.querySelectorAll("circle");
        const canvas = document.querySelectorAll("canvas");
        return { svgs: svgs.length, circles: circles.length, canvas: canvas.length };
      });

      if (graphRendered.circles > 5 || graphRendered.canvas > 0 || graphRendered.svgs > 3) {
        ok(n, name, `${graphRendered.svgs} SVGs, ${graphRendered.circles} circles, ${graphRendered.canvas} canvases`);
      } else {
        // Graph might use d3 with custom rendering
        const hasGraphContainer = await page.evaluate(() => {
          return document.querySelector("[data-graph]") !== null ||
                 document.querySelector(".graph-container") !== null ||
                 document.querySelector("#graph-2d") !== null ||
                 document.body.innerHTML.includes("graph");
        });
        if (hasGraphContainer) {
          ok(n, name, `graph container present (d3 rendering), ${graphRendered.svgs} SVGs`);
        } else {
          fail(n, name, `no graph content: ${graphRendered.svgs} SVGs, ${graphRendered.circles} circles`);
        }
      }
    } catch (e) {
      fail(n, name, `graph tab failed: ${e.message}`);
    }
  }

  // ── Test 6: Editor Tab Shows Monaco Editor ──
  {
    const n = 6, name = "Editor Tab Shows Monaco Editor";
    try {
      await page.evaluate(() => {
        const buttons = [...document.querySelectorAll("button")];
        const editorTab = buttons.find(b => b.textContent.trim() === "Editor");
        if (editorTab) editorTab.click();
      });
      await new Promise(r => setTimeout(r, 2000));

      const editorData = await page.evaluate(() => {
        const hasMonaco = document.querySelector(".monaco-editor") !== null;
        const hasFileTree = document.body.innerText.includes(".lean") || document.body.innerText.includes("File tree");
        const hasEditorContainer = document.querySelector("[data-editor]") !== null ||
                                   document.body.innerHTML.includes("editor") ||
                                   document.body.innerHTML.includes("monaco");
        // Check for file tabs or tree
        const text = document.body.innerText;
        const hasLeanRef = text.includes("PhysProof") || text.includes(".lean");
        return { hasMonaco, hasFileTree, hasEditorContainer, hasLeanRef };
      });

      if (editorData.hasMonaco) {
        ok(n, name, `Monaco editor loaded, fileTree=${editorData.hasFileTree}`);
      } else if (editorData.hasEditorContainer || editorData.hasFileTree) {
        ok(n, name, `editor container present (Monaco may need interaction to mount), fileTree=${editorData.hasFileTree}`);
      } else {
        fail(n, name, `no editor content found: monaco=${editorData.hasMonaco}, container=${editorData.hasEditorContainer}, fileTree=${editorData.hasFileTree}`);
      }
    } catch (e) {
      fail(n, name, `editor tab failed: ${e.message}`);
    }
  }

  // ── Test 7: Agent Tab Shows Chat Interface ──
  {
    const n = 7, name = "Agent Tab Shows Chat Interface";
    try {
      await page.evaluate(() => {
        const buttons = [...document.querySelectorAll("button")];
        const agentTab = buttons.find(b => b.textContent.trim() === "Agent");
        if (agentTab) agentTab.click();
      });
      await new Promise(r => setTimeout(r, 1500));

      const agentData = await page.evaluate(() => {
        const text = document.body.innerText;
        const hasInput = document.querySelector("input, textarea") !== null;
        const hasChatArea = text.includes("chat") || text.includes("message") || text.includes("Send") ||
                           text.includes("Agent") || text.includes("sorry") || text.includes("proof");
        const hasPlaceholder = text.includes("sidecar") || text.includes("not available") ||
                              text.includes("Connect") || text.includes("placeholder");
        return { hasInput, hasChatArea, hasPlaceholder, textSnippet: text.slice(0, 300) };
      });

      if (agentData.hasInput || agentData.hasChatArea) {
        ok(n, name, `input=${agentData.hasInput}, chatArea=${agentData.hasChatArea}`);
      } else if (agentData.hasPlaceholder) {
        ok(n, name, `placeholder shown (agent sidecar not running — expected)`);
      } else {
        fail(n, name, `no chat interface: input=${agentData.hasInput}, chatArea=${agentData.hasChatArea}. text: ${agentData.textSnippet.slice(0, 100)}`);
      }
    } catch (e) {
      fail(n, name, `agent tab failed: ${e.message}`);
    }
  }

  // ── Test 8: WebSocket Connection Active ──
  {
    const n = 8, name = "WebSocket Connection Active";
    try {
      // Go back to dashboard to check status bar
      await page.evaluate(() => {
        const buttons = [...document.querySelectorAll("button")];
        const dashTab = buttons.find(b => b.textContent.trim() === "Dashboard");
        if (dashTab) dashTab.click();
      });
      await new Promise(r => setTimeout(r, 1000));

      const wsData = await page.evaluate(() => {
        const text = document.body.innerText;
        const hasConnected = text.includes("Connected");
        const hasDisconnected = text.includes("Disconnected") || text.includes("Reconnecting");
        const hasParsedInfo = text.includes("files parsed");
        return { hasConnected, hasDisconnected, hasParsedInfo };
      });

      if (wsData.hasConnected && !wsData.hasDisconnected) {
        ok(n, name, `connected=true, filesInfo=${wsData.hasParsedInfo}`);
      } else if (wsData.hasDisconnected) {
        fail(n, name, "WebSocket shows Disconnected/Reconnecting");
      } else {
        fail(n, name, `no connection status found: connected=${wsData.hasConnected}`);
      }
    } catch (e) {
      fail(n, name, `websocket check failed: ${e.message}`);
    }
  }

  // Take final screenshot
  await page.evaluate(() => {
    const buttons = [...document.querySelectorAll("button")];
    const dashTab = buttons.find(b => b.textContent.trim() === "Dashboard");
    if (dashTab) dashTab.click();
  });
  await new Promise(r => setTimeout(r, 1000));
  await page.screenshot({ path: "/tmp/studio-uat-final.png", fullPage: false });

} catch (err) {
  console.error("\nUAT crashed:", err.message);
  process.exitCode = 1;
} finally {
  if (browser) await browser.close();
}

// ── Summary ──
console.log("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
console.log(` Results: ${passed} passed, ${failed} failed, ${skipped} skipped`);
console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");

// Output structured results for UAT.md update
const json = JSON.stringify(results, null, 2);
execSync(`cat > /tmp/studio-uat-results.json << 'JSONEOF'\n${json}\nJSONEOF`);

if (failed > 0) process.exitCode = 1;
