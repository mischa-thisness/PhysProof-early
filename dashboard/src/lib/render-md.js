// Worker-side markdown renderer (s873, MORE-audit Stage 3 P4).
//
// A clean port of client-app.js's renderMd/inlineMd, for server-rendering the
// milestone essays at /story/<key>. Deliberately a SEPARATE code path: the
// client renderer lives inside a template literal with five recorded escaping
// bug classes and three other consumers (CLAUDE.md / README / Nature modals);
// porting instead of touching it carries zero regression risk to those.
//
// Differences from the client port, all deliberate:
//   - class-based markup (the /story shell owns the stylesheet) instead of
//     inline styles, so the essays inherit the paper typography;
//   - real <h1>-<h6> heading tags with slug ids, so the satellite chrome's
//     Contents rail works on essays for free;
//   - image support: ![alt](src) — the client renderer had none, which meant
//     no essay could ever carry a figure.

function esc(s) {
  return String(s == null ? '' : s)
    .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function slugify(text, used) {
  let t = text.replace(/<[^>]+>/g, '').replace(/&[a-z]+;/g, '')
    .replace(/[^A-Za-z0-9 ]+/g, '').trim().toLowerCase();
  let slug = 'sec-' + (t.replace(/\s+/g, '-').slice(0, 48).replace(/-+$/, '') || 'section');
  const base = slug;
  let i = 2;
  while (used.has(slug)) { slug = base + '-' + i; i += 1; }
  used.add(slug);
  return slug;
}

export function inlineMd(s) {
  // One escape pass for the whole line. Text the regexes capture from the
  // escaped source (alt, src, href, label) is already attribute-safe, so it is
  // emitted as captured: a second esc() would turn ?a=1&b=2 into &amp;amp;.
  // The scheme allowlists are the guard against javascript: and friends.
  // After that pass a raw double quote can only come from an image emitted
  // here. A whole image tag holds an even number of them, so a linked image
  // still links; a label with an odd number starts inside an image attribute
  // and would break out of it, so that match is left as text.
  s = esc(s);
  // images before links (an image is a link with a bang)
  s = s.replace(/!\[([^\]]*)\]\(([^)\s]+)\)/g, function (_, alt, src) {
    if (!/^(\/|https:\/\/|data:image\/)/.test(src)) return alt;
    return '<img src="' + src + '" alt="' + alt + '" loading="lazy">';
  });
  s = s.replace(/`([^`]+)`/g, '<code>$1</code>');
  s = s.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, function (match, label, href) {
    if (label.split('"').length % 2 === 0) return match;
    if (!/^(\/|#|https?:\/\/|mailto:)/.test(href)) return label;
    const ext = /^https?:\/\//.test(href) ? ' target="_blank" rel="noopener noreferrer"' : '';
    return '<a href="' + href + '"' + ext + '>' + label + '</a>';
  });
  s = s.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
  s = s.replace(/\*([^*]+)\*/g, '<em>$1</em>');
  return s;
}

export function renderMd(src) {
  const lines = String(src || '').split('\n');
  const out = [];
  const usedSlugs = new Set();
  let inCode = false, inList = false, listTag = '', paraLines = [];
  function flushPara() {
    if (paraLines.length) {
      out.push('<p>' + inlineMd(paraLines.join(' ')) + '</p>');
      paraLines = [];
    }
  }
  function closeList() {
    if (inList) { out.push('</' + listTag + '>'); inList = false; }
  }
  function parseCells(row) {
    return row.replace(/^\s*\|/, '').replace(/\|\s*$/, '').split('|').map(function (c) { return c.trim(); });
  }
  for (let i = 0; i < lines.length; i++) {
    const L = lines[i];
    if (/^```/.test(L)) {
      flushPara();
      if (inCode) { out.push('</code></pre>'); inCode = false; }
      else { closeList(); out.push('<pre class="code-block"><code>'); inCode = true; }
      continue;
    }
    if (inCode) { out.push(esc(L) + '\n'); continue; }
    if (!L.trim()) { flushPara(); closeList(); continue; }
    const hm = L.match(/^(#{1,6})\s+(.*)/);
    if (hm) {
      flushPara(); closeList();
      const lvl = hm[1].length;
      const body = inlineMd(hm[2]);
      out.push('<h' + lvl + ' id="' + slugify(hm[2], usedSlugs) + '">' + body + '</h' + lvl + '>');
      continue;
    }
    if (/^\s*[-*+]\s/.test(L)) {
      flushPara();
      if (!inList || listTag !== 'ul') { closeList(); out.push('<ul>'); inList = true; listTag = 'ul'; }
      out.push('<li>' + inlineMd(L.replace(/^\s*[-*+]\s+/, '')) + '</li>');
      continue;
    }
    if (/^\s*\d+[.)]\s/.test(L)) {
      flushPara();
      if (!inList || listTag !== 'ol') { closeList(); out.push('<ol>'); inList = true; listTag = 'ol'; }
      out.push('<li>' + inlineMd(L.replace(/^\s*\d+[.)]\s+/, '')) + '</li>');
      continue;
    }
    if (/^>/.test(L)) {
      flushPara(); closeList();
      out.push('<blockquote>' + inlineMd(L.replace(/^>+\s?/, '')) + '</blockquote>');
      continue;
    }
    if (/^[-*_]{3,}\s*$/.test(L)) { flushPara(); closeList(); out.push('<hr>'); continue; }
    if (/^\s*\|/.test(L) && /\|\s*$/.test(L.trim())) {
      flushPara(); closeList();
      const tableLines = [L];
      while (i + 1 < lines.length && /^\s*\|/.test(lines[i + 1]) && /\|\s*$/.test(lines[i + 1].trim())) {
        i += 1; tableLines.push(lines[i]);
      }
      const hasHeader = tableLines.length >= 2 && /^\s*\|[\s:|-]+\|\s*$/.test(tableLines[1]);
      const startRow = hasHeader ? 2 : 0;
      const aligns = [];
      if (hasHeader) {
        parseCells(tableLines[1]).forEach(function (sep) {
          if (/^:-+:$/.test(sep)) aligns.push('center');
          else if (/^-+:$/.test(sep)) aligns.push('right');
          else aligns.push('left');
        });
      }
      out.push('<div class="table-wrap"><table>');
      if (hasHeader) {
        out.push('<thead><tr>');
        parseCells(tableLines[0]).forEach(function (c, ci) {
          out.push('<th style="text-align:' + (aligns[ci] || 'left') + '">' + inlineMd(c) + '</th>');
        });
        out.push('</tr></thead>');
      }
      out.push('<tbody>');
      for (let r = startRow; r < tableLines.length; r++) {
        out.push('<tr>');
        parseCells(tableLines[r]).forEach(function (c, ci) {
          out.push('<td style="text-align:' + (aligns[ci] || 'left') + '">' + inlineMd(c) + '</td>');
        });
        out.push('</tr>');
      }
      out.push('</tbody></table></div>');
      continue;
    }
    if (inList && /^\s{2,}/.test(L)) {
      const li = out.length - 1;
      if (li >= 0 && out[li].indexOf('</li>') >= 0) {
        out[li] = out[li].replace('</li>', ' ' + inlineMd(L.trim()) + '</li>');
        continue;
      }
    }
    closeList();
    paraLines.push(L);
  }
  flushPara();
  if (inCode) out.push('</code></pre>');
  closeList();
  return out.join('');
}
