const puppeteer=require('puppeteer');
(async()=>{const b=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-gpu']});
const UA='Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';
for(const path of ['/gup','/in-verse','/signed-riesz','/awareness','/riemann','/yang-mills','/bootstrap','/compression-intelligence']){
  const p=await b.newPage();
  await p.setViewport({width:320,height:680,deviceScaleFactor:2,isMobile:true,hasTouch:true});
  await p.setUserAgent(UA);
  await p.goto('https://physproof.thisness.us'+path,{waitUntil:'networkidle2',timeout:45000}).catch(()=>{});
  await new Promise(r=>setTimeout(r,6500));
  const r=await p.evaluate(()=>({iw:window.innerWidth}));
  console.log(path+'@320 innerW='+r.iw+(r.iw<=330?'  OK':'  zoom '+(320/r.iw).toFixed(2)+'x'));
  await p.close();
}
await b.close();})();
