// Shared by tests/argon-decode.mjs and tests/atlas-verdict.mjs (not a test by
// itself): the comment stripper their source guards read through, so a comment
// can neither satisfy nor trip a check.
//
// It scans the way the JS lexer does: string, template and regex literals are
// code and kept whole, so a '//' or '/*' inside one never starts a comment and
// cannot hide the rest of its line from a guard. Comments become spaces and
// their newlines stay, so a line number from the stripped text is the file's.
// { templates: 'glsl' } also strips comments inside template text, for shader
// sources held in template literals (GLSL has no string literals).
const REGEX_AFTER = /[(,=:[!&|?{};+\-*%<>~^]/;
const REGEX_AFTER_WORD = /^(?:return|typeof|case|do|else|in|of|new|delete|void|throw|instanceof|yield|await)$/;

export function stripComments(src, opts = {}) {
  const glsl = opts.templates === 'glsl';
  const out = [];
  const modes = [{ tpl: false, depth: 0 }];
  const n = src.length;
  // a comment from i ('//' or '/*', d its second char) as spaces; returns where it ends
  const comment = (i, d) => {
    const e = d === '/' ? src.indexOf('\n', i) : src.indexOf('*/', i + 2);
    const stop = e < 0 ? n : (d === '/' ? e : e + 2);
    out.push(src.slice(i, stop).replace(/[^\n]/g, ' '));
    return stop;
  };
  let prev = '', word = '', i = 0;
  while (i < n) {
    const top = modes[modes.length - 1];
    const c = src[i], d = src[i + 1];
    if (top.tpl) {
      if (c === '\\') { out.push(src.slice(i, i + 2)); i += 2; continue; }
      if (c === '`') { out.push(c); i++; modes.pop(); prev = c; continue; }
      if (c === '$' && d === '{') { out.push('${'); i += 2; modes.push({ tpl: false, depth: 0 }); prev = '{'; continue; }
      if (glsl && c === '/' && (d === '/' || d === '*')) { i = comment(i, d); continue; }
      out.push(c); i++; continue;
    }
    if (c === '/' && (d === '/' || d === '*')) { i = comment(i, d); continue; }
    if (c === '\'' || c === '"') {
      let j = i + 1;
      while (j < n && src[j] !== c && src[j] !== '\n') j += src[j] === '\\' ? 2 : 1;
      out.push(src.slice(i, j + 1)); i = j + 1; prev = c; continue;
    }
    if (c === '`') { out.push(c); i++; modes.push({ tpl: true }); continue; }
    if (c === '/' && (prev === '' || REGEX_AFTER.test(prev) || (/\w/.test(prev) && REGEX_AFTER_WORD.test(word)))) {
      let j = i + 1, inClass = false;
      while (j < n && src[j] !== '\n') {
        if (src[j] === '\\') { j += 2; continue; }
        if (src[j] === '[') inClass = true;
        else if (src[j] === ']') inClass = false;
        else if (src[j] === '/' && !inClass) break;
        j++;
      }
      j++;
      while (j < n && /[a-z]/i.test(src[j])) j++;
      out.push(src.slice(i, j)); i = j; prev = '/'; continue;
    }
    if (c === '{') top.depth++;
    else if (c === '}') {
      if (modes.length > 1 && top.depth === 0) { out.push(c); i++; modes.pop(); continue; }
      top.depth--;
    }
    out.push(c);
    if (/[\w$]/.test(c)) word = /[\w$]/.test(src[i - 1] || '') ? word + c : c;
    if (!/\s/.test(c)) prev = c;
    i++;
  }
  return out.join('');
}

// Lines the stripper must get right; each test runs these before it trusts a guard.
export const STRIP_SELF_TEST = [
  ["const sep = ' //'; if (atlas.S.STAT[i] >= 4) x = 1;", 'atlas.S.STAT[i] >= 4'],
  ['const re = /https?:\\/\\//; atlas.S.STAT[i];', 'atlas.S.STAT[i]'],
  ['const t = `a // b`; atlas.S.STAT[i];', 'atlas.S.STAT[i]'],
  ["const t = `${'//'} ${a /* c */}`; atlas.S.STAT[i];", 'atlas.S.STAT[i]'],
  ["const s = 'it\\'s // here'; atlas.S.STAT[i];", 'atlas.S.STAT[i]'],
  ['x = a / b; atlas.S.STAT[i]; // gone', 'atlas.S.STAT[i];'],
];
export function stripSelfTest() {
  const bad = STRIP_SELF_TEST.filter(([src, keep]) => !stripComments(src).includes(keep)).map(([src]) => src);
  const cut = stripComments('a; // c1\nb; /* c2\n c3 */ d;');
  if (/c1|c2|c3/.test(cut) || !/a;[\s\S]*b;[\s\S]*d;/.test(cut) || cut.split('\n').length !== 3) bad.push('comments removed, code and line breaks kept');
  if (/c4/.test(stripComments('const g = `x; // c4\ny;`;', { templates: 'glsl' }))) bad.push('glsl template comments');
  return bad;
}
