import { describe, it, expect, beforeEach } from "vitest";

// escapeHtml function (mirrors agent-island.js T-07-09 mitigation)
function escapeHtml(text: string): string {
  return text
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

// splitMathSegments function (mirrors agent-island.js math parsing)
// Splits content into text, math_inline, and math_block segments
function splitMathSegments(text: string): Array<{ type: string; text: string }> {
  // Protect fenced code blocks
  const codeBlocks: string[] = [];
  let placeholder = text.replace(/```[\s\S]*?```/g, function (match) {
    codeBlocks.push(match);
    return "\x00CODE_BLOCK_" + (codeBlocks.length - 1) + "\x00";
  });

  // Protect inline code
  const inlineCodes: string[] = [];
  placeholder = placeholder.replace(/`[^`\n]+`/g, function (match) {
    inlineCodes.push(match);
    return "\x00INLINE_CODE_" + (inlineCodes.length - 1) + "\x00";
  });

  const segments: Array<{ type: string; text: string }> = [];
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

function restorePlaceholders(text: string, codeBlocks: string[], inlineCodes: string[]): string {
  let result = text;
  for (let i = 0; i < codeBlocks.length; i++) {
    result = result.replace("\x00CODE_BLOCK_" + i + "\x00", codeBlocks[i]);
  }
  for (let i = 0; i < inlineCodes.length; i++) {
    result = result.replace("\x00INLINE_CODE_" + i + "\x00", inlineCodes[i]);
  }
  return result;
}

// Simple markdown-to-HTML parser (mirrors agent-island.js)
function markdownToHtml(text: string): string {
  let html = escapeHtml(text);

  // Fenced code blocks
  html = html.replace(/```(\w*)\n([\s\S]*?)```/g, function (_match, _lang, code) {
    return "<pre><code class=\"code-block\">" + code.trim() + "</code></pre>";
  });

  // Inline code
  html = html.replace(/`([^`\n]+)`/g, function (_match, code) {
    return "<code class=\"inline-code\">" + code + "</code>";
  });

  // Headers
  html = html.replace(/^### (.+)$/gm, "<h3>$1</h3>");
  html = html.replace(/^## (.+)$/gm, "<h3>$1</h3>");

  // Bold
  html = html.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");

  // Italic
  html = html.replace(/\*([^*]+)\*/g, "<em>$1</em>");

  // Links
  html = html.replace(/\[([^\]]+)\]\(([^)]+)\)/g, "<a href=\"$2\">$1</a>");

  // Paragraph breaks
  html = html.replace(/\n\n/g, "</p><p>");

  // Single newlines
  html = html.replace(/\n/g, "<br>");

  return html;
}

// Narrative rendering simulation (mirrors narrative-island.js pattern)
function renderNarrative(content: string): string {
  const segments = splitMathSegments(content);
  let html = "";

  for (const seg of segments) {
    if (seg.type === "math_inline") {
      html += `<span class="math-inline">[KaTeX:${seg.text}]</span>`;
    } else if (seg.type === "math_block") {
      html += `<div class="math-block">[KaTeX-display:${seg.text}]</div>`;
    } else {
      html += `<div>${markdownToHtml(seg.text)}</div>`;
    }
  }

  return html;
}

// Clear narrative (mirrors narrative-island.js destroyChatMessage pattern)
function clearNarrative(): string {
  return "";
}

// DOI reference link formatter for narrative citations
function formatReferenceLink(ref: { title: string; doi?: string; url?: string }): string {
  if (ref.doi) {
    return `<a href="https://doi.org/${ref.doi}">${ref.title}</a>`;
  }
  if (ref.url) {
    return `<a href="${ref.url}">${ref.title}</a>`;
  }
  return `<span class="text-muted">${ref.title}</span>`;
}

describe("Narrative rendering (PHYS-03)", () => {
  describe("escapeHtml XSS prevention", () => {
    it("escapes angle brackets to prevent script injection", () => {
      const malicious = "<script>alert('xss')</script>";
      const escaped = escapeHtml(malicious);
      expect(escaped).not.toContain("<script>");
      expect(escaped).toContain("&lt;script&gt;");
    });

    it("escapes ampersand", () => {
      expect(escapeHtml("a & b")).toBe("a &amp; b");
    });

    it("escapes double quotes", () => {
      expect(escapeHtml('say "hello"')).toBe("say &quot;hello&quot;");
    });

    it("escapes greater-than sign", () => {
      expect(escapeHtml("x > y")).toBe("x &gt; y");
    });

    it("escapes less-than sign", () => {
      expect(escapeHtml("x < y")).toBe("x &lt; y");
    });

    it("handles text with no special characters", () => {
      expect(escapeHtml("plain text")).toBe("plain text");
    });

    it("escapes nested HTML tags", () => {
      const nested = '<div onclick="bad()">content</div>';
      const escaped = escapeHtml(nested);
      expect(escaped).not.toContain("<div");
      expect(escaped).toContain("&lt;div");
    });
  });

  describe("splitMathSegments", () => {
    it("parses inline math $x^2$ into math_inline segment", () => {
      const segments = splitMathSegments("The value $x^2$ is positive");
      const mathSeg = segments.find((s) => s.type === "math_inline");
      expect(mathSeg).toBeDefined();
      expect(mathSeg!.text).toBe("x^2");
    });

    it("parses display math $$E = mc^2$$ into math_block segment", () => {
      const segments = splitMathSegments("Result:\n$$E = mc^2$$\nDone.");
      const mathSeg = segments.find((s) => s.type === "math_block");
      expect(mathSeg).toBeDefined();
      expect(mathSeg!.text).toBe("E = mc^2");
    });

    it("preserves text segments between math", () => {
      const segments = splitMathSegments("Before $x$ after");
      expect(segments).toHaveLength(3);
      expect(segments[0].type).toBe("text");
      expect(segments[0].text).toBe("Before ");
      expect(segments[1].type).toBe("math_inline");
      expect(segments[2].type).toBe("text");
      expect(segments[2].text).toBe(" after");
    });

    it("does not parse math inside inline code", () => {
      const segments = splitMathSegments("Use `$x^2$` for math");
      const mathSeg = segments.find((s) => s.type === "math_inline");
      expect(mathSeg).toBeUndefined();
    });

    it("does not parse math inside fenced code blocks", () => {
      const segments = splitMathSegments("```\n$x^2$\n```");
      const mathSeg = segments.find((s) => s.type === "math_inline");
      expect(mathSeg).toBeUndefined();
    });

    it("handles text with no math", () => {
      const segments = splitMathSegments("Plain text only");
      expect(segments).toHaveLength(1);
      expect(segments[0].type).toBe("text");
      expect(segments[0].text).toBe("Plain text only");
    });

    it("handles multiple inline math expressions", () => {
      const segments = splitMathSegments("$a$ plus $b$ equals $c$");
      const mathSegs = segments.filter((s) => s.type === "math_inline");
      expect(mathSegs).toHaveLength(3);
      expect(mathSegs[0].text).toBe("a");
      expect(mathSegs[1].text).toBe("b");
      expect(mathSegs[2].text).toBe("c");
    });
  });

  describe("renderNarrative", () => {
    it("populates output with HTML from simple text", () => {
      const html = renderNarrative("Hello world");
      expect(html).toContain("Hello world");
      expect(html.length).toBeGreaterThan(0);
    });

    it("renders inline math with KaTeX placeholder", () => {
      const html = renderNarrative("The mass $m_W = 80.3602$ GeV");
      expect(html).toContain("math-inline");
      expect(html).toContain("m_W = 80.3602");
    });

    it("renders display math with KaTeX display placeholder", () => {
      const html = renderNarrative("Result:\n$$\\Delta m = 0.0099$$\nDone.");
      expect(html).toContain("math-block");
      expect(html).toContain("\\Delta m = 0.0099");
    });

    it("renders bold text", () => {
      const html = renderNarrative("This is **bold** text");
      expect(html).toContain("<strong>bold</strong>");
    });

    it("renders italic text", () => {
      const html = renderNarrative("This is *italic* text");
      expect(html).toContain("<em>italic</em>");
    });

    it("renders links", () => {
      const html = renderNarrative("[ATLAS](https://doi.org/10.1103)");
      expect(html).toContain('href="https://doi.org/10.1103"');
      expect(html).toContain("ATLAS");
    });
  });

  describe("clearNarrative", () => {
    it("returns empty string", () => {
      expect(clearNarrative()).toBe("");
    });

    it("empty result has zero length", () => {
      expect(clearNarrative().length).toBe(0);
    });
  });

  describe("Reference link formatting", () => {
    it("renders DOI reference as clickable link", () => {
      const ref = { title: "ATLAS Collaboration 2023", doi: "10.1103/PhysRevD.110.030001" };
      const html = formatReferenceLink(ref);
      expect(html).toContain("https://doi.org/10.1103/PhysRevD.110.030001");
      expect(html).toContain("ATLAS Collaboration 2023");
      expect(html).toContain("<a ");
    });

    it("renders URL reference as clickable link", () => {
      const ref = { title: "PDG Review", url: "https://pdg.lbl.gov/" };
      const html = formatReferenceLink(ref);
      expect(html).toContain("https://pdg.lbl.gov/");
      expect(html).toContain("<a ");
    });

    it("renders reference without link as non-clickable text", () => {
      const ref = { title: "Private communication" };
      const html = formatReferenceLink(ref);
      expect(html).not.toContain("<a ");
      expect(html).toContain("text-muted");
      expect(html).toContain("Private communication");
    });

    it("DOI link takes precedence over URL when both present", () => {
      const ref = { title: "Paper", doi: "10.1234/test", url: "https://example.com" };
      const html = formatReferenceLink(ref);
      expect(html).toContain("doi.org");
      expect(html).not.toContain("example.com");
    });
  });

  describe("markdownToHtml", () => {
    it("renders fenced code blocks", () => {
      const html = markdownToHtml("```lean\ntheorem foo := sorry\n```");
      expect(html).toContain("code-block");
      expect(html).toContain("theorem foo := sorry");
    });

    it("renders inline code", () => {
      const html = markdownToHtml("Use `sorry` wisely");
      expect(html).toContain("inline-code");
      expect(html).toContain("sorry");
    });

    it("renders headings", () => {
      const html = markdownToHtml("## Section Title");
      expect(html).toContain("<h3>");
      expect(html).toContain("Section Title");
    });

    it("escapes HTML in input before processing markdown", () => {
      const html = markdownToHtml("<script>alert(1)</script>");
      expect(html).not.toContain("<script>");
      expect(html).toContain("&lt;script&gt;");
    });
  });
});
