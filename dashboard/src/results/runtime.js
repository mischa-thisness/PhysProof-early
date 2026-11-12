export const RESULTS_JS = String.raw`
(function(){
  'use strict';
  function syncXray(force){
    var on=force===undefined?!document.body.classList.contains('epistemic-xray'):!!force;
    document.body.classList.toggle('epistemic-xray',on);
    try{sessionStorage.setItem('pp.epistemicXray',on?'1':'0');}catch(_){}
    var btn=document.getElementById('result-xray-btn');
    if(btn)btn.setAttribute('aria-pressed',on?'true':'false');
    return on;
  }
  function init(){
    var savedXray=false;
    try{savedXray=sessionStorage.getItem('pp.epistemicXray')==='1';}catch(_){}
    if(savedXray)syncXray(true);
    var xrayBtn=document.getElementById('result-xray-btn');
    if(xrayBtn){xrayBtn.addEventListener('click',function(){syncXray();});}
    document.addEventListener('keydown',function(e){
      if(e.defaultPrevented||e.metaKey||e.ctrlKey||e.altKey)return;
      var ae=document.activeElement;
      if(ae&&(ae.tagName==='INPUT'||ae.tagName==='TEXTAREA'||ae.tagName==='SELECT'||ae.isContentEditable))return;
      if(e.key==='x'||e.key==='X')syncXray();
    });

    // Interactive 4-Axis Honesty Prism tooltips
    var prismTip=document.getElementById('result-prism-tooltip');
    var prismChips=Array.from(document.querySelectorAll('.prism-axis-chip'));
    if(prismTip&&prismChips.length){
      var activatePrism=function(chip){
        prismChips.forEach(function(c){c.classList.toggle('is-active',c===chip);});
        prismTip.textContent=chip.getAttribute('data-prism-tip')||'';
      };
      prismChips.forEach(function(chip){
        chip.addEventListener('mouseenter',function(){activatePrism(chip);});
        chip.addEventListener('focus',function(){activatePrism(chip);});
        chip.addEventListener('click',function(){activatePrism(chip);});
      });
    }

    // Tactic Cardiogram Scrubber
    var cgDataEl=document.getElementById('result-cardiogram-data');
    var cgRange=document.getElementById('result-cg-range');
    var cgReadout=document.getElementById('result-cg-readout');
    var cgPill=document.getElementById('result-cg-pill');
    if(cgDataEl&&cgRange&&cgReadout){
      var cgSteps=[];
      try{cgSteps=JSON.parse(cgDataEl.textContent)||[];}catch(_){}
      var cgNodes=Array.from(document.querySelectorAll('.cg-node'));
      var setCgStep=function(idx){
        var i=Math.max(0,Math.min(cgSteps.length-1,Number(idx)||0));
        var st=cgSteps[i];
        if(!st)return;
        cgRange.value=String(i);
        if(cgPill)cgPill.textContent='Step '+(i+1)+' / '+cgSteps.length+(st.pivot?' · Pivot':'');
        cgNodes.forEach(function(n,k){n.classList.toggle('is-active',k===i);});
        cgReadout.textContent='';
        var strong=document.createElement('strong');
        strong.textContent=st.phase+': ';
        var code=document.createElement('code');
        code.textContent=st.hyp+' \u22a2 '+st.goal;
        cgReadout.appendChild(strong);
        cgReadout.appendChild(code);
        if(st.decl)pinLeanDecl(st.decl);
      };
      cgRange.addEventListener('input',function(){setCgStep(cgRange.value);});
      cgNodes.forEach(function(node){
        node.addEventListener('click',function(){setCgStep(node.getAttribute('data-cg-step'));});
      });
    }

    // Bidirectional Equation-to-Kernel Term Pinning ([data-lean-decl])
    function pinLeanDecl(decl){
      document.querySelectorAll('[data-lean-decl]').forEach(function(el){
        el.classList.toggle('is-lean-pinned',!!decl&&el.getAttribute('data-lean-decl')===decl);
      });
    }
    document.querySelectorAll('[data-lean-decl]').forEach(function(el){
      var d=el.getAttribute('data-lean-decl');
      el.addEventListener('mouseenter',function(){pinLeanDecl(d);});
      el.addEventListener('mouseleave',function(){pinLeanDecl('');});
      el.addEventListener('focusin',function(){pinLeanDecl(d);});
      el.addEventListener('focusout',function(){pinLeanDecl('');});
    });

    var form=document.querySelector('.result-filters');
    if(form){
      var search=document.getElementById('result-search');
      var domain=document.getElementById('result-domain');
      var cards=Array.from(document.querySelectorAll('[data-result-card]'));
      function filter(updateUrl){
        var q=search.value.trim().toLowerCase(), selected=domain.value, count=0;
        cards.forEach(function(card){
          var match=(!q||card.dataset.search.includes(q))&&(!selected||card.dataset.domain===selected);
          card.hidden=!match;if(match)count++;
        });
        document.getElementById('result-count').textContent=count+' of '+cards.length+' results';
        document.getElementById('result-empty').hidden=count!==0;
        if(updateUrl){var u=new URL(location.href);if(q)u.searchParams.set('q',search.value.trim());else u.searchParams.delete('q');
          if(selected)u.searchParams.set('domain',selected);else u.searchParams.delete('domain');history.replaceState(null,'',u);}
      }
      form.addEventListener('submit',function(e){e.preventDefault();filter(true);});
      search.addEventListener('input',function(){filter(true);});
      domain.addEventListener('change',function(){filter(true);});
      window.addEventListener('popstate',function(){var p=new URLSearchParams(location.search);search.value=p.get('q')||'';domain.value=p.get('domain')||'';filter(false);});
      filter(false);
    }
    var button=document.getElementById('result-check-source');
    if(button){button.addEventListener('click',async function(){
      var status=document.getElementById('result-source-status');
      button.disabled=true;status.className='';status.textContent='Comparing published files with the cited snapshot…';
      var timer,controller;
      try{
        if(!globalThis.crypto||!crypto.subtle)throw Error('File comparison needs a secure browser context.');
        var files=JSON.parse(document.getElementById('result-source-record').textContent);
        controller=new AbortController();timer=setTimeout(function(){controller.abort();},12000);
        var results=await Promise.all(files.map(async function(file){
          var response=await fetch('/api/file?path='+encodeURIComponent(file.file),{cache:'no-cache',signal:controller.signal});
          if(!response.ok)throw Error('Published source is unavailable (HTTP '+response.status+').');
          var content=await response.arrayBuffer();
          var digest=await crypto.subtle.digest('SHA-256',content);
          var hash=Array.from(new Uint8Array(digest)).map(function(n){return n.toString(16).padStart(2,'0');}).join('');
          return {file:file.file,matches:hash===file.sha256};
        }));
        var changed=results.filter(function(r){return !r.matches;});
        if(changed.length){status.className='result-source-changed';status.textContent='Published source differs for '+changed.map(function(r){return r.file;}).join(', ')+'. Read this note as historical; use the revision links for its exact source.';}
        else status.textContent='All '+results.length+' cited source files match this snapshot. Imported definitions, builds and reviews were not checked.';
      }catch(e){status.className='result-source-unavailable';status.textContent='Comparison unavailable. '+(e.name==='AbortError'?'The source request timed out.':e.message)+' The pinned revision remains available; retry when ready.';}
      finally{clearTimeout(timer);if(controller)controller.abort();button.disabled=false;}
    });}
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',init);else init();
})();
`;
