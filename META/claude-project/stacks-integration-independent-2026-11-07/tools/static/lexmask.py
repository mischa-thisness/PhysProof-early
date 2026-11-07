"""Comment- and string-aware masking of Lean 4 source (text only; never executes Lean)."""
import re

_SPECIAL = re.compile(r'/-|--|"|\'|r#*"')
_BLOCK = re.compile(r'/-|-/')
_CHAR = re.compile(r"'(?:\\(?:u\{[0-9a-fA-F]+\}|x[0-9a-fA-F]{2}|.)|[^\\'\n])'")

def _blank(s):
    # keep newlines so line numbers survive
    return re.sub(r'[^\n]', ' ', s)

def mask(text):
    """Return (code_ws, code_only, comments) where
    code_ws  : comments blanked, strings kept
    code_only: comments AND string/char contents blanked (quotes kept)
    comments : only the comment text kept (code blanked) -- for prose scans."""
    n = len(text)
    ws, co, cm = [], [], []
    pos = 0
    while pos < n:
        m = _SPECIAL.search(text, pos)
        if not m:
            seg = text[pos:]
            ws.append(seg); co.append(seg); cm.append(_blank(seg)); break
        s = m.start(); tok = m.group(0)
        if s > pos:
            seg = text[pos:s]; ws.append(seg); co.append(seg); cm.append(_blank(seg))
        if tok == '--':
            e = text.find('\n', s)
            if e < 0: e = n
            seg = text[s:e]
            b = _blank(seg); ws.append(b); co.append(b); cm.append(seg)
            pos = e
        elif tok == '/-':
            depth = 1; p = s + 2
            while depth and p < n:
                mm = _BLOCK.search(text, p)
                if not mm: p = n; break
                depth += 1 if mm.group(0) == '/-' else -1
                p = mm.end()
            seg = text[s:p]
            b = _blank(seg); ws.append(b); co.append(b); cm.append(seg)
            pos = p
        elif tok == "'":
            prev = text[s-1] if s > 0 else ' '
            mm = None
            if not (prev.isalnum() or prev in "_'.!?"):
                mm = _CHAR.match(text, s)
            if mm:
                seg = text[s:mm.end()]
                ws.append(seg); co.append("'" + _blank(seg[1:-1]) + "'"); cm.append(_blank(seg))
                pos = mm.end()
            else:
                ws.append("'"); co.append("'"); cm.append(' '); pos = s + 1
        else:
            # string or raw string
            prev = text[s-1] if s > 0 else ' '
            if tok.startswith('r'):
                if prev.isalnum() or prev in "_'.!?":
                    # 'r' is part of an identifier; emit r/hashes and re-scan from the quote
                    seg = tok[:-1]; ws.append(seg); co.append(seg); cm.append(_blank(seg))
                    pos = s + len(tok) - 1
                    # fall through to normal string at the quote
                    s = pos; tok = '"'
                else:
                    hashes = tok[1:-1]
                    close = '"' + hashes
                    e = text.find(close, m.end())
                    e = n if e < 0 else e + len(close)
                    seg = text[s:e]
                    ws.append(seg); co.append(tok + _blank(seg[len(tok):len(seg)-len(close)]) + close); cm.append(_blank(seg))
                    pos = e
                    continue
            p = s + 1
            while p < n:
                c = text[p]
                if c == '\\': p += 2; continue
                if c == '"': p += 1; break
                p += 1
            seg = text[s:p]
            ws.append(seg)
            inner = seg[1:-1] if seg.endswith('"') and len(seg) >= 2 else seg[1:]
            co.append('"' + _blank(inner) + ('"' if seg.endswith('"') and len(seg) >= 2 else ''))
            cm.append(_blank(seg))
            pos = p
    return ''.join(ws), ''.join(co), ''.join(cm)
