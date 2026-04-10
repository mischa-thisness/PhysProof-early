// agent-island.js -- chat message renderer with KaTeX math for PhysProof Studio
// Exports 2 interop functions for wasm-bindgen bridge from Leptos.
// Uses KaTeX for LaTeX math rendering (inline and display mode).
// Per CLAUDE.md: double quotes for apostrophes, no standalone // === separators.

import katex from "katex";

// ===// Maximum chat messages to keep in DOM (T-07-10: prevent memory exhaustion)
const MAX_CHAT_MESSAGES = 500;

// ===// Render a chat message with mixed markdown and LaTeX into a container
export function renderChatMessage(container, content, role) {
  container.innerHTML = "";

  const segments = splitMathSegments(content);

  for (const seg of segments) {
    if (seg.type === "math_inline") {
      const span = document.createElement("span");
      span.className = "math-inline";
      katex.render(seg.text, span, { throwOnError: false });
      container.appendChild(span);
    } else if (seg.type === "math_block") {
      const div = document.createElement("div");
      div.className = "math-block";
      div.style.margin = "12px 0";
      div.style.textAlign = "center";
      katex.render(seg.text, div, { throwOnError: false, displayMode: true });
      container.appendChild(div);
    } else {
      const div = document.createElement("div");
      div.innerHTML = markdownToHtml(seg.text);
      container.appendChild(div);
    }
  }

  // Apply role-specific styling for tool call/result messages
  if (role === "ToolCall" || role === "ToolResult") {
    container.style.borderLeft = "4px solid #1e1e30";
    container.style.paddingLeft = "12px";
  }
}

// ===// Clear a chat message container
export function destroyChatMessage(container) {
  container.innerHTML = "";
}

// ===// Split content into text, math_inline, and math_block segments
// Skips math delimiters inside code blocks (backtick-fenced).
function splitMathSegments(text) {
  // First, extract fenced code blocks so math inside them is not parsed
  const codeBlockRegex = /```[\s\S]*?```/g;
  const codeBlocks = [];
  let placeholder = text.replace(codeBlockRegex, function (match) {
    codeBlocks.push(match);
    return "\x00CODE_BLOCK_" + (codeBlocks.length - 1) + "\x00";
  });

  // Also protect inline code
  const inlineCodeRegex = /`[^`\n]+`/g;
  const inlineCodes = [];
  placeholder = placeholder.replace(inlineCodeRegex, function (match) {
    inlineCodes.push(match);
    return "\x00INLINE_CODE_" + (inlineCodes.length - 1) + "\x00";
  });

  const segments = [];
  const mathRegex = /(\$\$[\s\S]*?\$\$|\$[^$\n]+?\$)/g;
  let lastIndex = 0;
  let match;

  while ((match = mathRegex.exec(placeholder)) !== null) {
    if (match.index > lastIndex) {
      segments.push({ type: "text", text: restorePlaceholders(placeholder.slice(lastIndex, match.index), codeBlocks, inlineCodes) });
    }
    const raw = match[1];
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
  let result = text;
  for (let i = 0; i < codeBlocks.length; i++) {
    result = result.replace("\x00CODE_BLOCK_" + i + "\x00", codeBlocks[i]);
  }
  for (let i = 0; i < inlineCodes.length; i++) {
    result = result.replace("\x00INLINE_CODE_" + i + "\x00", inlineCodes[i]);
  }
  return result;
}

// ===// Simple markdown-to-HTML parser (keeps bundle small, no external lib)
// Handles: fenced code blocks, inline code, bold, italic, headers, links, paragraphs.
// Per T-07-09: escapes raw HTML tags to prevent injection.
function markdownToHtml(text) {
  // Escape HTML entities first (T-07-09 mitigation)
  let html = escapeHtml(text);

  // Fenced code blocks: ```lang\n...\n```
  html = html.replace(/```(\w*)\n([\s\S]*?)```/g, function (_match, _lang, code) {
    return "<pre style=\"background: #0d0d14; padding: 8px; border-radius: 4px; overflow-x: auto;\"><code class=\"code-block\" style=\"color: #00d4ff; font-family: monospace; font-size: 13px;\">" + code.trim() + "</code></pre>";
  });

  // Inline code: `...`
  html = html.replace(/`([^`\n]+)`/g, function (_match, code) {
    return "<code class=\"inline-code\" style=\"background: #0d0d14; color: #00d4ff; padding: 2px 4px; border-radius: 2px; font-family: monospace; font-size: 12px;\">" + code + "</code>";
  });

  // Headers: ## ... -> h3 (agent messages use h3 level)
  html = html.replace(/^### (.+)$/gm, "<h3 class=\"agent-heading\" style=\"font-size: 16px; font-weight: 600; color: #cccccc; margin: 8px 0 4px;\">$1</h3>");
  html = html.replace(/^## (.+)$/gm, "<h3 class=\"agent-heading\" style=\"font-size: 16px; font-weight: 600; color: #cccccc; margin: 8px 0 4px;\">$1</h3>");

  // Bold: **...**
  html = html.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");

  // Italic: *...*
  html = html.replace(/\*([^*]+)\*/g, "<em>$1</em>");

  // Links: [text](url)
  html = html.replace(/\[([^\]]+)\]\(([^)]+)\)/g, "<a href=\"$2\" target=\"_blank\" style=\"color: #00d4ff; text-decoration: underline;\">$1</a>");

  // Paragraph breaks: double newline
  html = html.replace(/\n\n/g, "</p><p style=\"margin: 8px 0;\">");

  // Single newlines within paragraphs
  html = html.replace(/\n/g, "<br>");

  // Wrap in paragraph if not already wrapped
  if (!html.startsWith("<pre") && !html.startsWith("<h3")) {
    html = "<p style=\"margin: 0;\">" + html + "</p>";
  }

  return html;
}

// ===// Escape HTML entities to prevent XSS (T-07-09)
function escapeHtml(text) {
  return text
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}
