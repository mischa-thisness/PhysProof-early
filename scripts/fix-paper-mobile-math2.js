'use strict';
// Follow-up to fix-paper-mobile-math.js: strengthen the mobile math/code rule so
// the last two zoom-shrink holdouts (in-verse display-math min-width; signed-riesz
// unbreakable <pre> code) are contained. (mobile-audit P0/P1)
const fs = require('fs'), path = require('path');
const ROOT = path.resolve(__dirname, '..');
const PAPERS = ['Papers/awareness','Papers/bootstrap','Papers/chiang-reply','Papers/compression-intelligence','Papers/gup','Papers/in-verse-elephant','Papers/quantum-cyclic-universe','Papers/riemann','Papers/theorem-shorts/signed-riesz','Papers/validation-as-proof','Papers/yang-mills'];
const OLD = 'mjx-container{max-width:100%!important}mjx-container[display="true"]{overflow-x:auto;overflow-y:hidden;max-width:100%!important}mjx-container:not([display="true"]){min-width:0!important;overflow-x:auto;overflow-y:hidden;vertical-align:middle}.MathJax,math{max-width:100%;overflow-x:auto}';
const NEW = 'mjx-container{max-width:100%!important;min-width:0!important;overflow-x:auto;overflow-y:hidden}.MathJax,math{max-width:100%;overflow-x:auto}pre{max-width:100%!important}';
let n=0;
for(const d of PAPERS){
  const f=path.join(ROOT,d,'index.html');
  if(!fs.existsSync(f)){console.log('(absent) '+d);continue;}
  let h=fs.readFileSync(f,'utf8');
  if(h.includes(OLD)){h=h.split(OLD).join(NEW);fs.writeFileSync(f,h);console.log('fixed   '+d);n++;}
  else if(h.includes('min-width:0!important;overflow-x:auto;overflow-y:hidden}.MathJax,math{max-width:100%;overflow-x:auto}pre{max-width:100%')){console.log('already '+d);}
  else console.log('NOMATCH '+d);
}
console.log('done '+n);
