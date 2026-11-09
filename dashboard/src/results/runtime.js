export const RESULTS_JS = String.raw`
(function(){
  'use strict';
  function init(){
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
