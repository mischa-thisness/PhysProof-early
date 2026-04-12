#!/usr/bin/env node
import puppeteer from "puppeteer-core";

const CHROME_PATH = "/home/mischa/.cache/puppeteer/chrome/linux-146.0.7680.153/chrome-linux64/chrome";

const browser = await puppeteer.launch({
  executablePath: CHROME_PATH,
  headless: true,
  args: ["--no-sandbox", "--disable-gpu", "--use-gl=swiftshader", "--window-size=1920,1080"],
});

const page = await browser.newPage();
await page.setViewport({ width: 1920, height: 1080 });

// Collect errors
const errors = [];
page.on("console", (msg) => {
  if (msg.type() === "error") errors.push(msg.text());
});
page.on("pageerror", (err) => errors.push(err.message));

await page.goto("http://localhost:8080", { waitUntil: "networkidle0", timeout: 30000 });

// Wait a moment for reactive updates
await new Promise(r => setTimeout(r, 3000));

await page.screenshot({ path: "/tmp/studio-full.png", fullPage: false });

// Get visible text content
const visibleText = await page.evaluate(() => {
  return document.body.innerText.slice(0, 2000);
});

// Get top-level DOM structure
const domStructure = await page.evaluate(() => {
  const describe = (el, depth = 0) => {
    if (depth > 3) return "";
    const tag = el.tagName?.toLowerCase() || "";
    const cls = el.className ? `.${String(el.className).split(" ").slice(0, 2).join(".")}` : "";
    const text = el.childNodes.length === 1 && el.childNodes[0].nodeType === 3
      ? ` "${el.textContent.slice(0, 50)}"` : "";
    const kids = [...el.children].map(c => describe(c, depth + 1)).filter(Boolean).join("\n");
    const indent = "  ".repeat(depth);
    return `${indent}<${tag}${cls}>${text}\n${kids}`;
  };
  return describe(document.body);
});

console.log("=== VISIBLE TEXT (first 2000 chars) ===");
console.log(visibleText || "(no visible text)");
console.log("\n=== DOM STRUCTURE ===");
console.log(domStructure);
console.log("\n=== ERRORS ===");
for (const e of errors) console.log("  " + e.slice(0, 200));

await browser.close();
