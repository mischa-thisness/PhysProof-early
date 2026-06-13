'use strict';
// mobile-audit P2 [40]: justified text + 2-col TOC produce rivers / 7-10px nav on
// phones. Add left-align + single-column TOC to the existing <=768 media block.
const fs=require('fs'),path=require('path');
const ROOT=path.resolve(__dirname,'..');
const PAPERS=['Papers/awareness','Papers/bootstrap','Papers/chiang-reply','Papers/compression-intelligence','Papers/gup','Papers/in-verse-elephant','Papers/quantum-cyclic-universe','Papers/riemann','Papers/theorem-shorts/signed-riesz','Papers/validation-as-proof','Papers/yang-mills'];
const OLD='pre{max-width:100%!important}';
const NEW='pre{max-width:100%!important}p{text-align:left}.toc{columns:1;font-size:15px}.toc li{margin:5px 0}';
let n=0;
for(const d of PAPERS){
  const f=path.join(ROOT,d,'index.html');
  if(!fs.existsSync(f))continue;
  let h=fs.readFileSync(f,'utf8');
  if(h.includes(NEW)){console.log('already '+d);continue;}
  if(h.includes(OLD)){h=h.split(OLD).join(NEW);fs.writeFileSync(f,h);console.log('fixed   '+d);n++;}
  else console.log('NOMATCH '+d);
}
console.log('done '+n);
