'use strict';
// mobile-audit P0/P1 [1]: the last 4 papers still zoom-shrink because wide <pre>
// code listings / wide tables can't be contained by max-width:100% (it resolves
// against a shrink-to-fit container — the mobile chicken-and-egg). Cap the layout
// viewport with html/body overflow-x:hidden; the pre/table/mjx scroll containers
// (overflow-x:auto, already present) then give internal horizontal scroll.
const fs=require('fs'),path=require('path');
const ROOT=path.resolve(__dirname,'..');
const PAPERS=['Papers/awareness','Papers/bootstrap','Papers/chiang-reply','Papers/compression-intelligence','Papers/gup','Papers/in-verse-elephant','Papers/quantum-cyclic-universe','Papers/riemann','Papers/theorem-shorts/signed-riesz','Papers/validation-as-proof','Papers/yang-mills'];
const OLD='.toc li{margin:5px 0}';
const NEW='.toc li{margin:5px 0}html,body{overflow-x:hidden;max-width:100%}';
let n=0;
for(const d of PAPERS){
  const f=path.join(ROOT,d,'index.html');if(!fs.existsSync(f))continue;
  let h=fs.readFileSync(f,'utf8');
  if(h.includes('html,body{overflow-x:hidden;max-width:100%}')){console.log('already '+d);continue;}
  if(h.includes(OLD)){h=h.split(OLD).join(NEW);fs.writeFileSync(f,h);console.log('fixed   '+d);n++;}
  else console.log('NOMATCH '+d);
}
console.log('done '+n);
