// Before/after paper-fold table. usage: node table.js <beforeDir> <afterDir>
const fs = require('fs'); const path = require('path');
const load = (dir) => { const rows = {}; const walk = (d) => { for (const e of fs.readdirSync(d, { withFileTypes: true })) { const p = path.join(d, e.name); if (e.isDirectory()) walk(p); else if (e.name === 'report.json') for (const r of JSON.parse(fs.readFileSync(p, 'utf8')).results) rows[r.route + '@' + r.viewport] = r; } }; walk(dir); return rows; };
const B = load(process.argv[2]); const A = load(process.argv[3]);
const LAND = ['844x390', '740x360', '932x430'];
const routes = [...new Set(Object.keys(A).map((k) => k.split('@')[0]))].filter((r) => A[r + '@844x390'] && A[r + '@844x390'].paperFold);
console.log('| route | ' + LAND.map((v) => v + ' before -> after').join(' | ') + ' | title block |');
console.log('|---|' + LAND.map(() => '---').join('|') + '|---|');
let above = [0, 0];
for (const r of routes) {
  const cells = LAND.map((v) => { const b = B[r + '@' + v].paperFold, a = A[r + '@' + v].paperFold;
    if (b.aboveFold) above[0]++; if (a.aboveFold) above[1]++;
    return `${b.proseTopPx} -> **${a.proseTopPx}**${a.aboveFold ? ' (above)' : ''}`; });
  console.log(`| ${r} | ${cells.join(' | ')} | ${A[r + '@844x390'].paperFold.titleSel} |`);
}
console.log(`\nrows starting on the first screen: before ${above[0]}, after ${above[1]} of ${routes.length * 3}`);
