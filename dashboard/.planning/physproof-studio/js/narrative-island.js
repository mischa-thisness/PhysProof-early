// narrative-island.js -- KaTeX + markdown rendering for NARRATIVE blocks
// Exports 2 interop functions for wasm-bindgen bridge from Leptos.
// Reuses splitMathSegments and markdownToHtml patterns from agent-island.js.
// Per CLAUDE.md: double quotes for apostrophes, no standalone // === separators.
// Per T-08-07: escapeHtml() applied to all NARRATIVE text before processing.

import katex from "katex";

// ===// Render a narrative document with KaTeX math, markdown, and references
// containerId: DOM id of the target container element
// narrativeText: raw prose text from NARRATIVE block (may contain $math$ and markdown)
// referencesJson: JSON string of PaperReference[] array (parsed from REFERENCES block)
window.renderNarrative = function renderNarrative(containerId, narrativeText, referencesJson) {
  var container = document.getElementById(containerId);
  if (!container) return;
  container.innerHTML = "";

  // T-08-07: Escape raw HTML before any processing
  var escaped = escapeHtml(narrativeText);

  // Split into math and text segments (handles $...$ inline and $$...$$ display)
  var segments = splitMathSegments(escaped);

  var contentDiv = document.createElement("div");
  contentDiv.style.maxWidth = "720px";
  contentDiv.style.margin = "0 auto";

  for (var i = 0; i < segments.length; i++) {
    var seg = segments[i];
    if (seg.type === "math_inline") {
      var span = document.createElement("span");
      span.className = "math-inline";
      try {
        katex.render(seg.text, span, { throwOnError: false });
      } catch (_e) {
        span.textContent = seg.text;
      }
      contentDiv.appendChild(span);
    } else if (seg.type === "math_block") {
      var div = document.createElement("div");
      div.className = "math-block";
      div.style.margin = "12px 0";
      div.style.textAlign = "center";
      try {
        katex.render(seg.text, div, { throwOnError: false, displayMode: true });
      } catch (_e) {
        div.textContent = seg.text;
      }
      contentDiv.appendChild(div);
    } else {
      var textDiv = document.createElement("div");
      textDiv.innerHTML = markdownToHtml(seg.text);
      contentDiv.appendChild(textDiv);
    }
  }

  container.appendChild(contentDiv);

  // Render references section if provided
  var references = [];
  if (referencesJson && referencesJson.length > 2) {
    try {
      references = JSON.parse(referencesJson);
    } catch (_e) {
      references = [];
    }
  }

  if (references.length > 0) {
    var refSection = document.createElement("div");
    refSection.style.maxWidth = "720px";
    refSection.style.margin = "0 auto";

    // Divider
    var divider = document.createElement("div");
    divider.style.height = "1px";
    divider.style.background = "#1e1e30";
    divider.style.margin = "16px 0";
    refSection.appendChild(divider);

    // References heading
    var refHeading = document.createElement("div");
    refHeading.style.fontSize = "11px";
    refHeading.style.fontWeight = "600";
    refHeading.style.color = "#8888aa";
    refHeading.style.marginBottom = "8px";
    refHeading.textContent = "References";
    refSection.appendChild(refHeading);

    for (var r = 0; r < references.length; r++) {
      var ref = references[r];
      var refCard = document.createElement("div");
      refCard.style.padding = "8px 0";
      refCard.style.borderBottom = "1px solid #1e1e30";

      // Title
      var titleEl = document.createElement("div");
      titleEl.style.fontSize = "13px";
      titleEl.style.color = "#cccccc";
      titleEl.textContent = escapeHtml(ref.title || "Untitled");
      refCard.appendChild(titleEl);

      // DOI/URL link
      if (ref.doi && ref.doi.length > 0) {
        var doiLink = document.createElement("a");
        // T-08-08: hardcode prefix, only ID from data
        doiLink.href = "https://doi.org/" + encodeURI(ref.doi);
        doiLink.target = "_blank";
        doiLink.rel = "noopener noreferrer";
        doiLink.style.fontSize = "13px";
        doiLink.style.color = "#00d4ff";
        doiLink.style.textDecoration = "none";
        doiLink.textContent = "doi:" + escapeHtml(ref.doi);
        doiLink.setAttribute("aria-label", "Open DOI " + escapeHtml(ref.doi) + " in new tab");
        doiLink.addEventListener("mouseenter", function () { this.style.textDecoration = "underline"; });
        doiLink.addEventListener("mouseleave", function () { this.style.textDecoration = "none"; });
        refCard.appendChild(doiLink);
      } else if (ref.url && ref.url.length > 0) {
        var urlLink = document.createElement("a");
        urlLink.href = ref.url;
        urlLink.target = "_blank";
        urlLink.rel = "noopener noreferrer";
        urlLink.style.fontSize = "13px";
        urlLink.style.color = "#00d4ff";
        urlLink.style.textDecoration = "none";
        urlLink.textContent = escapeHtml(ref.url);
        urlLink.setAttribute("aria-label", "Open reference link in new tab");
        refCard.appendChild(urlLink);
      }

      // Summary
      if (ref.summary && ref.summary.length > 0) {
        var summaryEl = document.createElement("div");
        summaryEl.style.fontSize = "13px";
        summaryEl.style.color = "#8888aa";
        summaryEl.style.overflow = "hidden";
        summaryEl.style.display = "-webkit-box";
        summaryEl.style.webkitLineClamp = "2";
        summaryEl.style.webkitBoxOrient = "vertical";
        summaryEl.textContent = escapeHtml(ref.summary);
        refCard.appendChild(summaryEl);
      }

      // Cited-by count
      if (ref.cited_by != null && ref.cited_by > 0) {
        var citedEl = document.createElement("div");
        citedEl.style.fontSize = "11px";
        citedEl.style.color = "#555577";
        citedEl.textContent = "Cited by " + ref.cited_by + " declarations";
        refCard.appendChild(citedEl);
      }

      refSection.appendChild(refCard);
    }

    container.appendChild(refSection);
  }
};

// ===// Clear a narrative container
window.clearNarrative = function clearNarrative(containerId) {
  var container = document.getElementById(containerId);
  if (container) {
    container.innerHTML = "";
  }
};

// ===// Split content into text, math_inline, and math_block segments
// Copied from agent-island.js (each JS island is standalone IIFE, no cross-island imports).
// Skips math delimiters inside code blocks (backtick-fenced).
function splitMathSegments(text) {
  // First, extract fenced code blocks so math inside them is not parsed
  var codeBlockRegex = /```[\s\S]*?```/g;
  var codeBlocks = [];
  var placeholder = text.replace(codeBlockRegex, function (match) {
    codeBlocks.push(match);
    return "\x00CODE_BLOCK_" + (codeBlocks.length - 1) + "\x00";
  });

  // Also protect inline code
  var inlineCodeRegex = /`[^`\n]+`/g;
  var inlineCodes = [];
  placeholder = placeholder.replace(inlineCodeRegex, function (match) {
    inlineCodes.push(match);
    return "\x00INLINE_CODE_" + (inlineCodes.length - 1) + "\x00";
  });

  var segments = [];
  var mathRegex = /(\$\$[\s\S]*?\$\$|\$[^$\n]+?\$)/g;
  var lastIndex = 0;
  var match;

  while ((match = mathRegex.exec(placeholder)) !== null) {
    if (match.index > lastIndex) {
      segments.push({ type: "text", text: restorePlaceholders(placeholder.slice(lastIndex, match.index), codeBlocks, inlineCodes) });
    }
    var raw = match[1];
    if (raw.startsWith("$$")) {
      segments.push({ type: "math_block", text: raw.slice(2, -2).trim() });
    } else {
      segments.push({ type: "math_inline", text: raw.slice(1, -1) });
    }
    lastIndex = mathRegex.lastIndex;
  }

  if (lastIndex < placeholder.length) {
    segments.push({ type: "text", text: restorePlaceholders(placeholder.slice(lastIndex), codeBlocks, inlineCodes) });
  }

  return segments;
}

// ===// Restore code block and inline code placeholders
function restorePlaceholders(text, codeBlocks, inlineCodes) {
  var result = text;
  for (var i = 0; i < codeBlocks.length; i++) {
    result = result.replace("\x00CODE_BLOCK_" + i + "\x00", codeBlocks[i]);
  }
  for (var i = 0; i < inlineCodes.length; i++) {
    result = result.replace("\x00INLINE_CODE_" + i + "\x00", inlineCodes[i]);
  }
  return result;
}

// ===// Simple markdown-to-HTML parser (keeps bundle small, no external lib)
// Copied from agent-island.js. Handles: fenced code blocks, inline code, bold,
// italic, headers, links, blockquotes, paragraphs.
// Per T-08-07: input is already escaped via escapeHtml() before splitMathSegments.
function markdownToHtml(text) {
  var html = text;

  // Fenced code blocks: ```lang\n...\n```
  html = html.replace(/```(\w*)\n([\s\S]*?)```/g, function (_match, _lang, code) {
    return "<pre style=\"background: #0d0d14; padding: 8px; border-radius: 4px; overflow-x: auto;\"><code style=\"color: #00d4ff; font-family: monospace; font-size: 13px;\">" + code.trim() + "</code></pre>";
  });

  // Inline code: `...`
  html = html.replace(/`([^`\n]+)`/g, function (_match, code) {
    return "<code style=\"background: #0d0d14; color: #00d4ff; padding: 2px 4px; border-radius: 2px; font-family: monospace; font-size: 12px;\">" + code + "</code>";
  });

  // Blockquotes: > text
  html = html.replace(/^&gt; (.+)$/gm, function (_match, content) {
    return "<blockquote style=\"border-left: 2px solid #2a2a44; padding-left: 12px; color: #8888aa; font-style: italic; margin: 8px 0;\">" + content + "</blockquote>";
  });

  // Headers (h2, h3)
  html = html.replace(/^### (.+)$/gm, "<h3 style=\"font-size: 16px; font-weight: 600; color: #eeeeee; margin: 16px 0 8px;\">$1</h3>");
  html = html.replace(/^## (.+)$/gm, "<h2 style=\"font-size: 16px; font-weight: 600; color: #eeeeee; margin: 16px 0 8px;\">$1</h2>");

  // Bold: **...**
  html = html.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");

  // Italic: *...*
  html = html.replace(/\*([^*]+)\*/g, "<em>$1</em>");

  // Links: [text](url)
  html = html.replace(/\[([^\]]+)\]\(([^)]+)\)/g, "<a href=\"$2\" target=\"_blank\" rel=\"noopener noreferrer\" style=\"color: #00d4ff; text-decoration: none;\">$1</a>");

  // Paragraph breaks: double newline
  html = html.replace(/\n\n/g, "</p><p style=\"margin: 0 0 12px 0; line-height: 1.5;\">");

  // Single newlines within paragraphs
  html = html.replace(/\n/g, "<br>");

  // Wrap in paragraph if not already wrapped
  if (!html.startsWith("<pre") && !html.startsWith("<h")) {
    html = "<p style=\"margin: 0 0 12px 0; line-height: 1.5;\">" + html + "</p>";
  }

  return html;
}

// ===// Escape HTML entities to prevent XSS (T-08-07)
// Copied from agent-island.js. Applied to all NARRATIVE text before processing.
function escapeHtml(text) {
  if (typeof text !== "string") return "";
  return text
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}
