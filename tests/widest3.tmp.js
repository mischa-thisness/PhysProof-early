const puppeteer=require('puppeteer');
(async()=>{const b=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-gpu']});
const UA='Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';
for(const path of ['/riemann','/yang-mills','/in-verse','/signed-riesz']){
  const p=await b.newPage();
  await p.setViewport({width:320,height:680,deviceScaleFactor:2,isMobile:true,hasTouch:true});
  await p.setUserAgent(UA);
  await p.goto('https://physproof.thisness.us'+path,{waitUntil:'networkidle2',timeout:45000}).catch(()=>{});
  await new Promise(r=>setTimeout(r,6500));
  const res=await p.evaluate(()=>{const iw=window.innerWidth;const out=[];
    document.querySelectorAll('body *').forEach(el=>{const r=el.getBoundingClientRect();
      if(r.width>iw-2 && el.children.length<=2){const t=el.tagName.toLowerCase();
        out.push({t,cls:(typeof el.className==='string'?el.className:'').slice(0,24),w:Math.round(r.width),txt:(el.textContent||'').replace(/\s+/g,' ').trim().slice(0,55)});}});
    out.sort((a,b)=>b.w-a.w);const seen=new Set(),top=[];
    for(const o of out){const k=o.t+o.cls+o.w;if(!seen.has(k)){seen.add(k);top.push(o);}}
    return {iw,top:top.slice(0,5)};});
  console.log('=== '+path+' iw='+res.iw);
  res.top.forEach(o=>console.log('   '+o.w+' <'+o.t+(o.cls?'.'+o.cls:'')+'> "'+o.txt+'"'));
  await p.close();
}
await b.close();})();
