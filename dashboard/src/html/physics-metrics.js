// A reader's instrument panel: observations first, model assumptions visible.
// Historical metric keys remain API-compatible; their labels state the operation.
export const PHYSICS_METRICS_JS = String.raw`
var pmKeys = ['spectral', 'entropy', 'darwinism', 'kolmogorov', 'energy'];
var pmLabels = ['Connections', 'Spectral spread', 'Dependents', 'Compression', 'Energy model'];
var pmState = { key: 'spectral', example: 'islands', threshold: 5 };
function pmFinite(x) { return typeof x === 'number' && Number.isFinite(x); }
function pmNumber(x, digits) { return pmFinite(x) ? x.toLocaleString('en-US', { maximumFractionDigits: digits == null ? 0 : digits }) : '—'; }
function pmEsc(x) { return esc(String(x == null ? '' : x)); }
function pmEntropy(values) {
  var total = values.reduce(function(a,b) { return a+b; }, 0);
  return total > 0 ? -values.reduce(function(a,b) { var p=b/total; return a+(p>0?p*Math.log2(p):0); },0) : null;
}
function pmEffective(sp) { return pmFinite(sp.effective_modes) ? sp.effective_modes : (pmFinite(sp.von_neumann_entropy) ? Math.pow(2,sp.von_neumann_entropy) : null); }
function pmPill(key, value, label, hint, visual) {
  return '<button type="button" class="pp-stat pp-stat-clickable pm-pill" aria-label="' + pmEsc(value+' '+label) + '" onclick="showStatTip(&quot;' + key + '&quot;)" title="' + pmEsc(hint) + '"><span class="pp-stat-value">' + value + (visual || '') + '</span><span class="pp-stat-label">' + label + '</span></button>';
}
function pmTinyBars(values, label) {
  if (!values.length) return '';
  var max=Math.max.apply(null,values)||1;
  return '<svg class="pm-spark" viewBox="0 0 48 16" aria-hidden="true">'+values.slice(0,8).map(function(v,i) {
    return '<rect x="'+(i*6)+'" y="'+(16-14*v/max)+'" width="4" height="'+(14*v/max)+'" fill="currentColor"/>';
  }).join('')+'</svg>';
}
function renderPhysicsStats(um) {
  var h='<span class="pp-stat-grouplabel" title="Measurements of the curated map and source files. The electricity calculator is an assumption-based scenario.">structure &amp; resources</span>';
  if (!um) return h+'<span class="pm-unavailable">Snapshot unavailable</span>';
  if (um.spectral) {
    var sp=um.spectral;
    h+=pmPill('spectral',pmNumber(sp.component_count),'components','Disconnected pieces in the curated map. Open the component sizes and measured single-node cuts.',pmTinyBars((sp.component_sizes||[]).slice(0,8),'Largest component sizes'));
    h+=pmPill('entropy',pmNumber(pmEffective(sp)),'effective modes','2 to the power of graph spectral entropy: the number of equally weighted modes with the same entropy. This is not a proof-quality score.');
  }
  if (um.darwinism) h+=pmPill('darwinism',pmNumber(um.darwinism.classical_count),'with 5+ dependents','Nodes with at least five distinct dependents recorded in blockedBy tags. Explore other thresholds.');
  if (um.kolmogorov) {
    var k=um.kolmogorov, ratio=pmFinite(k.total_raw)&&k.total_raw>0&&pmFinite(k.total_compressed)?k.total_compressed/k.total_raw:null;
    h+=pmPill('kolmogorov',ratio>0?pmNumber(1/ratio,1)+'×':'—','gzip compression','Raw bytes divided by the sum of separately gzipped source files, including comments. This is a file-size observation.');
  }
  if (um.energy) h+=pmPill('energy','Unmetered','energy model','Actual electricity use has not been integrated. Explore the assumed power and duration instead.');
  return h;
}
function pmFact(value,label,note) { return '<div class="pm-fact"><strong>'+value+'</strong><span>'+label+'</span>'+(note?'<small>'+note+'</small>':'')+'</div>'; }
function pmMethod(html) { return '<details class="pm-method"><summary>Method, scope &amp; sources</summary><div>'+html+'</div></details>'; }
function pmSource(path,label) { var full=path&&path!=='PhysProof.lean'&&path.indexOf('PhysProof/')!==0?'PhysProof/'+path:path; return full?'<a href="/?file='+encodeURIComponent(full)+'">'+pmEsc(label||path)+'</a>':pmEsc(label); }
function pmRows(rows,valueFn) {
  return '<div class="pm-ledger">'+rows.map(function(r) { return '<div><span>'+pmSource(r.file||'',r.label||r.id||r.name)+'</span><strong>'+valueFn(r)+'</strong></div>'; }).join('')+'</div>';
}
function pmSpectrumFigure(probabilities) {
  if (!probabilities || !probabilities.length) return '<p class="pm-note">The spectrum is not available in this snapshot.</p>';
  var count=Math.min(24,probabilities.length), bins=[];
  for(var i=0;i<count;i++) {
    var lo=Math.floor(i*probabilities.length/count), hi=Math.floor((i+1)*probabilities.length/count);
    bins.push({lo:lo,hi:hi,sum:probabilities.slice(lo,hi).reduce(function(a,b){return a+b;},0)});
  }
  var max=Math.max.apply(null,bins.map(function(b){return b.sum;}))||1;
  return '<figure class="pm-spectrum"><div class="pm-spectrum-bars" role="img" aria-label="Normalized eigenvalues, grouped from largest to smallest">'+bins.map(function(b) {
    return '<span style="height:'+(100*b.sum/max)+'%" title="Modes '+(b.lo+1)+'–'+b.hi+': '+(100*b.sum).toFixed(2)+'% of spectral weight"></span>';
  }).join('')+'</div><div class="pm-axis"><span>Largest modes</span><span>Smallest modes</span></div><figcaption>Bar height = total probability in each consecutive group. All '+probabilities.length+' nonzero modes are included.</figcaption></figure>';
}
function pmComponentFigure(sp) {
  var sizes=sp.component_sizes||[],n=sp.node_count;
  if (!sizes.length||!n) return '<p class="pm-note">Component sizes await a current snapshot.</p>';
  return '<figure class="pm-components"><div class="pm-component-strip" role="img" aria-label="Component sizes: '+sizes.join(', ')+'">'+sizes.map(function(s,i) {
    return '<span style="flex:'+s+';background:'+(i===0?'var(--cyan)':i<3?'var(--purple)':'var(--text3)')+'" title="Component '+(i+1)+': '+s+' nodes"></span>';
  }).join('')+'</div><figcaption><strong>'+pmNumber(sizes[0])+' / '+pmNumber(n)+' nodes</strong> are in the largest component ('+(100*sizes[0]/n).toFixed(1)+'%). Every segment is proportional to its node count.</figcaption></figure>';
}
// Exact spectra of six-node examples. The bridge case has eigenvalues
// 0, (5-sqrt(17))/2, 3, 3, 3, (5+sqrt(17))/2.
var pmExamples={
  islands:{label:'Two islands',edges:[[0,1],[1,2],[2,0],[3,4],[4,5],[5,3]],eigs:[0,0,3,3,3,3],components:2,note:'Entropy is 2 bits even though no path joins the two triangles. High entropy does not certify connectivity.'},
  bridge:{label:'Add one bridge',edges:[[0,1],[1,2],[2,0],[3,4],[4,5],[5,3],[2,3]],eigs:[0,(5-Math.sqrt(17))/2,3,3,3,(5+Math.sqrt(17))/2],components:1,note:'One bridge joins the map. Its two endpoints become cut vertices: remove either and the graph splits again.'},
  star:{label:'One hub',edges:[[0,1],[0,2],[0,3],[0,4],[0,5]],eigs:[0,1,1,1,1,6],components:1,note:'The hub carries every connection. It has a larger λ₂ than the bridged triangles, yet deleting one vertex leaves five isolated nodes.'},
  ring:{label:'A ring',edges:[[0,1],[1,2],[2,3],[3,4],[4,5],[5,0]],eigs:[0,1,1,3,3,4],components:1,note:'The ring and star both have λ₂ = 1. Their failure patterns differ: this ring stays connected after any one vertex is removed.'}
};
function pmExampleHtml() {
  var e=pmExamples[pmState.example]||pmExamples.islands;
  var xy=pmState.example==='star'?[[180,80],[105,28],[255,28],[290,108],[180,145],[70,108]]:[[65,35],[55,120],[145,80],[215,80],[305,35],[315,120]];
  if(pmState.example==='ring') xy=[[110,25],[250,25],[305,85],[250,145],[110,145],[55,85]];
  var h='<div class="pm-example-controls" aria-label="Choose a six-node graph">';
  Object.keys(pmExamples).forEach(function(k) {h+='<button type="button" data-pm-example="'+k+'" aria-pressed="'+(k===pmState.example)+'">'+pmExamples[k].label+'</button>';});
  h+='</div><div class="pm-example-grid"><svg viewBox="0 0 360 170" role="img" aria-label="'+e.label+', six vertices and '+e.edges.length+' edges">';
  e.edges.forEach(function(edge){var a=xy[edge[0]],b=xy[edge[1]];h+='<line x1="'+a[0]+'" y1="'+a[1]+'" x2="'+b[0]+'" y2="'+b[1]+'" stroke="var(--cyan)" stroke-width="2"/>';});
  xy.forEach(function(p,i){h+='<circle cx="'+p[0]+'" cy="'+p[1]+'" r="12" fill="var(--bg1)" stroke="var(--cyan)" stroke-width="2"/><text x="'+p[0]+'" y="'+(p[1]+4)+'" text-anchor="middle">'+(i+1)+'</text>';});
  h+='</svg><dl><div><dt>Components</dt><dd>'+e.components+'</dd></div><div><dt>λ₂</dt><dd>'+pmNumber(e.eigs[1],4)+'</dd></div><div><dt>Entropy</dt><dd>'+pmNumber(pmEntropy(e.eigs),3)+' bits</dd></div></dl></div><p class="pm-takeaway" aria-live="polite">'+e.note+'</p>';
  return h;
}
function pmExampleSection() {return '<section class="pm-experiment"><h3>Try it on six nodes</h3><p class="pm-note">Illustrative graphs, separate from the project snapshot. Keep the node count fixed and change the wiring.</p><div id="pm-example">'+pmExampleHtml()+'</div></section>';}
function pmUnavailable(label) { return '<h2 id="pm-title">'+label+'</h2><p>Measurements are unavailable in this snapshot. Try again after the next data publication.</p>'; }
function pmSpectral(sp) {
  if(!sp) return pmUnavailable('Connections');
  var lambda=sp.component_count>1?0:sp.spectral_gap;
  var cuts=sp.articulation_points||[];
  var h='<div class="pm-hero"><p class="pm-eyebrow">Curated map · graph measurement</p><h2 id="pm-title">How connected is the map?</h2><p class="pm-big">'+pmNumber(sp.component_count)+' <span>components</span></p><p>Follow the recorded links and you can travel within each component. There is no recorded path between components.</p></div>';
  h+=pmComponentFigure(sp);
  h+='<div class="pm-facts">'+pmFact(pmNumber(sp.node_count),'curated nodes')+pmFact(pmNumber(sp.edge_count),'undirected links')+pmFact(pmNumber(sp.isolated_count),'isolated nodes')+pmFact(pmNumber(lambda,6),'λ₂ of the whole map',sp.component_count>1?'Exactly zero: the map is disconnected.':'Second-smallest Laplacian eigenvalue.')+'</div>';
  h+='<p class="pm-takeaway">Disconnected on this map does not mean unimported or broken Lean code. These links are editorial metadata. The <a href="/atlas">Proof Atlas</a> exposes compiler-recorded relationships.</p>';
  h+=pmExampleSection();
  if(cuts.length) {
    h+='<section><h3>'+pmNumber(sp.articulation_count)+' nodes are actual single-node cuts</h3><p>Removing a cut vertex and its links increases the number of components. This is measured directly; a large degree alone cannot establish it.</p>';
    h+=pmRows(cuts.slice(0,6),function(r){return '+'+pmNumber(r.extra_components)+' components';});
    if(cuts.length>6) h+='<details><summary>All '+cuts.length+' cut vertices</summary>'+pmRows(cuts.slice(6),function(r){return '+'+pmNumber(r.extra_components)+' components';})+'</details>';
    h+='</section>';
  }
  var nonCuts=(sp.top_hubs||[]).filter(function(n){return n.is_articulation===false&&n.degree>1;});
  if(nonCuts.length) h+='<p class="pm-takeaway">Busy does not mean fragile: '+nonCuts.slice(0,2).map(function(n){return pmSource(n.file,n.label)+' ('+pmNumber(n.degree)+' links)';}).join(' and ')+' can each be removed without creating another component.</p>';
  h+=pmMethod('<p><code>L = D − A</code>, the combinatorial Laplacian. λ₂ is the second eigenvalue in ascending order, <em>including every zero</em>. Each connected component contributes a zero. This snapshot has '+pmNumber(sp.component_count)+' zeros; its first positive eigenvalue is '+pmNumber(sp.first_positive_eigenvalue,6)+'. The largest component alone has λ₂ ≈ '+pmNumber(sp.largest_component_gap,6)+'.</p><p>Edges are the undirected union of valid <code>blocks</code> and <code>blockedBy</code> tags. Components and cut vertices use exact traversal; eigenvalues use '+pmEsc(sp.eigensolver||'a numerical eigensolver')+'. This finite graph has no physical energy units and establishes no Yang–Mills mass gap.</p><p>The earlier display skipped all zeros and mislabeled the first positive eigenvalue λ₂. It also applied a normalized-Laplacian Cheeger formula to this different operator. Both interpretations are retired.</p><p><a href="https://dml.cz/handle/10338.dmlcz/101168" target="_blank" rel="noopener">Fiedler, Algebraic connectivity of graphs (1973)</a> · <code>compute_spectral()</code> in <code>scripts/compute-universe-metrics.py</code>.</p>');
  return h;
}
function pmSpectralSpread(sp) {
  if(!sp) return pmUnavailable('Spectral spread');
  var eff=pmEffective(sp),rank=sp.spectral_rank;
  var h='<div class="pm-hero"><p class="pm-eyebrow">Curated map · spectral distribution</p><h2 id="pm-title">How widely is the spectrum spread?</h2><p class="pm-big">'+pmNumber(eff)+' <span>effective modes</span></p><p>The graph has the same spectral entropy as about '+pmNumber(eff)+' equally weighted modes. It actually has '+pmNumber(rank)+' nonzero modes with unequal weights.</p></div>';
  h+=pmSpectrumFigure(sp.spectrum_probabilities);
  h+='<div class="pm-facts">'+pmFact(pmNumber(sp.von_neumann_entropy,3)+' bits','von Neumann entropy')+pmFact(pmNumber(rank),'nonzero modes','rank = nodes − components')+pmFact(pmNumber(sp.von_neumann_max,3)+' bits','rank-based upper bound','log₂(rank)')+'</div>';
  h+='<p class="pm-takeaway">A revealing mismatch: this map has '+pmNumber(sp.component_count)+' components even with '+pmNumber(eff)+' effective modes. Spectral spread and connectivity answer different questions.</p>'+pmExampleSection();
  h+=pmMethod('<p>For a graph with at least one edge, <code>ρ = L / tr(L)</code> is positive semidefinite and has trace one. Normalize its nonzero eigenvalues to probabilities <code>pᵢ</code>, then compute <code>S = −Σ pᵢ log₂ pᵢ</code> and <code>effective modes = 2ˢ</code>. “Effective” means entropy-equivalent, not a counted set of independent subprojects.</p><p>The bound is <code>S ≤ log₂(rank L)</code>. Since <code>rank L = N − components</code>, log₂(N) is an unattainable ceiling for a nonempty graph Laplacian. For an edgeless graph, normalization is undefined and no entropy is reported.</p><p>This is mathematically the von Neumann entropy of a constructed matrix. It does not measure physical quantum coherence, the diversity of ideas, or proof reliability. High entropy alone gives no verdict about good architecture.</p><p><a href="https://arxiv.org/abs/quant-ph/0406165" target="_blank" rel="noopener">Braunstein, Ghosh &amp; Severini, The Laplacian of a graph as a density matrix</a> · <code>compute_spectral()</code>.</p>');
  return h;
}
function pmThresholdCount(dw,threshold) {
  var hist=dw.dependent_histogram;
  if(!hist) return null;
  return Object.keys(hist).reduce(function(n,k){return n+(Number(k)>=threshold?hist[k]:0);},0);
}
function pmDependents(dw) {
  if(!dw) return pmUnavailable('Dependents');
  var n=pmFinite(dw.node_count)?dw.node_count:(dw.classical_count+dw.decoherent_count+dw.quantum_count), top=dw.top_classical||[],hist=dw.dependent_histogram||{};
  var h='<div class="pm-hero"><p class="pm-eyebrow">Curated map · recorded dependents</p><h2 id="pm-title">Which nodes do other nodes depend on?</h2><p class="pm-big">'+pmNumber(dw.classical_count)+' <span>nodes with 5+ dependents</span></p><p>A dependent is another node whose metadata names this one as a prerequisite. The threshold of five is a browsing choice, not a natural boundary.</p></div>';
  h+='<div class="pm-facts">'+pmFact(pmNumber(n),'nodes counted')+pmFact(pmNumber(hist['0']),'no recorded dependents')+pmFact(pmNumber(dw.max_redundancy),'largest direct count')+'</div>';
  h+='<section class="pm-experiment"><h3>Change the threshold</h3><label for="pm-threshold">At least <output id="pm-threshold-value">'+pmState.threshold+'</output> dependents</label><input id="pm-threshold" type="range" min="1" max="'+Math.max(10,dw.max_redundancy||10)+'" value="'+pmState.threshold+'"><p id="pm-threshold-result" class="pm-takeaway" aria-live="polite">'+pmNumber(pmThresholdCount(dw,pmState.threshold))+' of '+pmNumber(n)+' nodes meet this threshold.</p></section>';
  h+='<section><h3>Most recorded dependents</h3>'+pmRows(top,function(r){return pmNumber(r.R)+' direct';})+'</section>';
  h+='<p class="pm-takeaway">A leaf may be a finished result, a new idea, or missing metadata. A heavily cited prerequisite can still be wrong. Usage counts cannot decide either question.</p>';
  h+=pmMethod('<p><code>R(v) = number of distinct u with v in blockedBy(u)</code>. Self-links are excluded. Only recorded <code>blockedBy</code> tags count here; the Connections panel uses the undirected union with <code>blocks</code>, so its edge total is different.</p><p>The former “classical / decoherent / quantum” labels were metaphors for arbitrary count ranges. These tags do not measure quantum Darwinism, independent observations, compiler use, or peer review. The count is retained with a literal name. Use the <a href="/progress#progress-reuse">reviewed reuse evidence</a> and <a href="/atlas">Proof Atlas</a> for compiler-recorded use.</p><p><code>compute_darwinism()</code> in <code>scripts/compute-universe-metrics.py</code>. The historical API keys remain compatible.</p>');
  return h;
}
function pmCompression(ko) {
  if(!ko) return pmUnavailable('Compression');
  var ratio=ko.total_raw>0?ko.total_compressed/ko.total_raw:null;
  var h='<div class="pm-hero"><p class="pm-eyebrow">Source files · reproducible compression</p><h2 id="pm-title">How much repetition fits in the source?</h2><p class="pm-big">'+(ratio>0?pmNumber(1/ratio,2)+'×':'—')+' <span>smaller with gzip</span></p><p>Separately compressing '+pmNumber(ko.all_count)+' source files leaves '+(ratio!=null?pmNumber(100*ratio,1)+'%':'—')+' of their original bytes. Comments and documentation are part of those bytes.</p></div>';
  h+='<figure class="pm-compression"><div><span>Original</span><i style="width:100%"></i><strong>'+pmNumber(ko.total_raw/1048576,2)+' MiB</strong></div><div><span>Gzip</span><i style="width:'+Math.max(0,Math.min(100,(ratio||0)*100))+'%"></i><strong>'+pmNumber(ko.total_compressed/1048576,2)+' MiB</strong></div><figcaption>Sum of individual files; a whole-repository archive would have a different size.</figcaption></figure>';
  h+='<div class="pm-facts">'+pmFact(pmNumber(ko.weighted_density,1)+' B','per recognized declaration','Total gzip bytes ÷ total declarations')+pmFact(pmNumber(ko.avg_density,1)+' B','mean module ratio','Every included file gets equal weight')+pmFact(pmNumber(ko.files_excluded),'files excluded','No match in the legacy declaration scanner')+'</div>';
  h+='<p class="pm-takeaway">The same library gives two different “bytes per declaration” averages. A small file gets as much weight as a huge file in the module mean. Neither number measures the difficulty or value of a proof.</p>';
  h+='<section><h3>What changes this number?</h3><div class="pm-comparisons"><div><strong>Add clear commentary</strong><p>Source size can rise while readability improves.</p></div><div><strong>Repeat boilerplate</strong><p>Gzip can compress it well while maintainability worsens.</p></div><div><strong>Factor a shared lemma</strong><p>Code can shrink without changing any theorem’s mathematical strength.</p></div></div></section>';
  h+=pmMethod('<p>Each included file is UTF-8 source compressed with gzip level 9 and a fixed timestamp. The declaration denominator uses the legacy line-leading <code>theorem|lemma|def|instance</code> scanner; it can miss modifiers or count comment text. It is not the elaborated Lean declaration inventory. '+pmNumber(ko.all_count)+' of '+pmNumber(ko.files_scanned)+' source files are included.</p><p>“K / declaration” overstated the measurement. Kolmogorov complexity is the length of a shortest program on a specified machine; gzip gives a particular code, with decoder overhead, not that minimum. Imported libraries, compiled terms, and proof search are outside this size measurement. No conclusion about intelligence or the simplicity of physical law follows.</p><p>Compression depends on the source text and the zlib version recorded with this snapshot. <code>compute_kolmogorov()</code> in <code>scripts/compute-universe-metrics.py</code>.</p>');
  return h;
}
function pmEnergyValue(watts,hours,en) {
  var value=en&&pmFinite(watts)&&watts>=0&&pmFinite(hours)&&hours>=0&&pmFinite(en.session_count)&&en.session_count>0&&pmFinite(en.total_proofs)&&en.total_proofs>0?watts*hours*en.session_count/en.total_proofs/1000:null;
  return pmFinite(value)?value:null;
}
function pmEnergy(en) {
  if(!en) return pmUnavailable('Energy model');
  var watts=pmFinite(en.assumed_watts)?en.assumed_watts:45, hours=pmFinite(en.assumed_hours_per_session)?en.assumed_hours_per_session:3;
  var h='<div class="pm-hero"><p class="pm-eyebrow">Resource scenario · no electrical meter</p><h2 id="pm-title">How much electricity does the work use?</h2><p class="pm-big">Unmetered</p><p>The project has no integrated electricity measurement. The old headline came from an assumed power level and session duration. You can inspect those assumptions here.</p></div>';
  h+='<section class="pm-experiment"><h3>Explore an assumed budget</h3><div class="pm-inputs"><label for="pm-watts">Assumed average power (W)<input id="pm-watts" type="number" min="0" max="100000" step="any" value="'+watts+'"></label><label for="pm-hours">Assumed hours per session<input id="pm-hours" type="number" min="0" max="10000" step="any" value="'+hours+'"></label></div><p id="pm-energy-result" class="pm-takeaway" aria-live="polite">'+pmNumber(pmEnergyValue(watts,hours,en),3)+' kWh per tracked closure under these assumptions.</p><p class="pm-note">Session index '+pmNumber(en.session_count)+' × power × duration ÷ '+pmNumber(en.total_proofs)+' tracked closures. Session IDs are an imperfect workload proxy. A closure is not every theorem, and this omits cloud inference and other unmeasured consumption.</p></section>';
  h+='<section><h3>The real physical surprise</h3><p>Landauer’s bound applies to erasing physical information, not to replacing the word <code>sorry</code>. Proof length does not tell us how many bits the machine erased while finding or checking it.</p><p>At 300 K, resetting one unbiased bit in the standard Landauer setting has a minimum average heat cost of about <strong>2.87 × 10⁻²¹ J</strong>. The project lacks the operational erasure count needed to turn that into a floor per proof.</p></section>';
  h+=pmMethod('<p><code>scenario kWh / closure = W × hours × session index / (1000 × tracked closures)</code>. A zero denominator is undefined, not free computation. The tracked-closure count comes from <code>sorry_db.stats.done</code>; its honest-count taxonomy is unchanged.</p><p>The previous “10²⁰ times above the floor” ratio combined an assumed electricity budget with an arbitrary 400,000-bit proof size. It is withdrawn: neither provides the missing erased-information measurement. Future metering needs integrated, time-aligned power and an explicit workload boundary.</p><p><a href="https://arxiv.org/abs/physics/0210005" target="_blank" rel="noopener">Bennett, Notes on Landauer’s principle, reversible computation and Maxwell’s Demon</a> · <code>compute_energy_estimate()</code>.</p>');
  return h;
}
function showPhysicsMetric(key) {
  if(pmKeys.indexOf(key)<0) return;
  pmState.key=key;
  var id='physics-metrics-modal',wasOpen=document.getElementById(id)&&document.getElementById(id).style.display==='flex';
  ensureReportModal(id);
  var modal=document.getElementById(id),body=document.getElementById(id+'-body');
  modal.classList.add('pm-modal');
  modal.setAttribute('aria-labelledby','pm-title');
  var um=(appData&&appData.universeMetrics)||{}, stamp=um.computed_at, date=stamp?new Date(stamp):null;
  var dateText=date&&!Number.isNaN(date.getTime())?date.toISOString().slice(0,16).replace('T',' ')+' UTC':'Time not recorded';
  var h='<div class="pm-report"><nav class="pm-nav" aria-label="Structure and resource reports">';
  pmKeys.forEach(function(k,i){h+='<button type="button" id="pm-tab-'+k+'" data-pm-tab="'+k+'" aria-pressed="'+(key===k)+'">'+pmLabels[i]+'</button>';});
  h+='</nav><p class="pm-stamp">Snapshot <time>'+pmEsc(dateText)+'</time>'+(um.provenance&&um.provenance.source_revision?' · source '+pmEsc(um.provenance.source_revision.slice(0,12)):'')+'</p>';
  if(!um.computed_at) h+='<p class="pm-note">A complete metric snapshot is not yet available.</p>';
  var renders={spectral:function(){return pmSpectral(um.spectral);},entropy:function(){return pmSpectralSpread(um.spectral);},darwinism:function(){return pmDependents(um.darwinism);},kolmogorov:function(){return pmCompression(um.kolmogorov);},energy:function(){return pmEnergy(um.energy);}};
  h+='<article>'+renders[key]()+'</article>';
  if(um.provenance) h+='<p class="pm-provenance">'+(um.provenance.tree_dirty?'Includes uncommitted Lean source. ':'')+'Compression runtime: '+pmEsc(um.provenance.deflate||'not recorded')+'. Numerical graph measurements are local computations, not Lean proof certificates.</p>';
  if(um.provenance) h+='<details class="pm-method"><summary>Snapshot fingerprints</summary><div><p>Source revision: <code>'+pmEsc(um.provenance.source_revision||'unknown')+'</code><br>Input ledger SHA-256: <code>'+pmEsc(um.provenance.sorry_db_sha256||'not recorded')+'</code><br>Producer SHA-256: <code>'+pmEsc(um.provenance.producer_sha256||'not recorded')+'</code></p><p><a href="/api/universe-metrics" target="_blank" rel="noopener">Inspect the latest published metric JSON</a>. It may be newer than this open report.</p></div></details>';
  body.innerHTML=h+'</div>';
  body.onclick=function(event) {
    var b=event.target.closest('[data-pm-tab],[data-pm-example]');if(!b)return;
    if(b.dataset.pmTab){showPhysicsMetric(b.dataset.pmTab);document.getElementById('pm-tab-'+b.dataset.pmTab).focus();}
    else {pmState.example=b.dataset.pmExample;document.getElementById('pm-example').innerHTML=pmExampleHtml();body.querySelector('[data-pm-example="'+pmState.example+'"]').focus();}
  };
  body.oninput=function(event) {
    if(event.target.id==='pm-threshold') {
      pmState.threshold=Number(event.target.value);document.getElementById('pm-threshold-value').textContent=pmState.threshold;
      document.getElementById('pm-threshold-result').textContent=pmNumber(pmThresholdCount(um.darwinism,pmState.threshold))+' of '+pmNumber(pmFinite(um.darwinism.node_count)?um.darwinism.node_count:(um.darwinism.classical_count+um.darwinism.decoherent_count+um.darwinism.quantum_count))+' nodes meet this threshold.';
    }
    if(event.target.id==='pm-watts'||event.target.id==='pm-hours') {
      var w=document.getElementById('pm-watts'),t=document.getElementById('pm-hours');
      var result=w.value!==''&&t.value!==''&&w.validity.valid&&t.validity.valid?pmEnergyValue(Number(w.value),Number(t.value),um.energy):null;
      document.getElementById('pm-energy-result').textContent=pmFinite(result)?pmNumber(result,3)+' kWh per tracked closure under these assumptions.':'Enter valid assumptions and use a nonzero workload and closure count.';
    }
  };
  if(!wasOpen) openModal(id);
  else modal.querySelector('.modal-content').scrollTop=0;
}
`;

export const PHYSICS_METRICS_CSS = String.raw`
.pp-metric-physics .pm-pill { appearance:none; font:inherit; background:none; border:0; text-align:left; }
.pp-metric-physics .pm-pill .pp-stat-label { font-size:11px; text-transform:none; letter-spacing:0; }
.pp-metric-physics .pm-pill .pp-stat-value { color:var(--cyan); font-variant-numeric:tabular-nums; }
.pp-metric-physics .pm-pill:last-child .pp-stat-value { color:var(--text2); font-size:12px; }
.pm-spark { width:35px; height:15px; margin-left:6px; vertical-align:middle; }
.pm-unavailable { color:var(--text2); font-size:12px; }
.pm-modal .modal-content.modal-content-report { max-width:1040px; width:94%; max-height:92dvh; animation:none; }
.pm-modal .modal-close { width:36px; height:36px; }
.pm-modal .modal-content.modal-content-report .modal-close.mreport-close { position:sticky; top:14px; right:0; float:right; margin:14px 14px -50px 0; z-index:5; }
.pm-report { padding:26px 36px 32px; font-size:15px; line-height:1.65; color:var(--text); }
.pm-report * { box-sizing:border-box; }
.pm-report p { max-width:76ch; margin:10px 0 16px; }
.pm-report a { color:var(--cyan); text-underline-offset:3px; }
.pm-report code { font-size:.9em; overflow-wrap:anywhere; }
.pm-report section { margin-top:28px; }
.pm-report h2 { font-size:clamp(25px,3vw,37px); line-height:1.2; margin:8px 0 12px; color:var(--heading-color); font-weight:500; }
.pm-report h3 { font-size:18px; line-height:1.35; margin:0 0 10px; color:var(--heading-color); }
.pm-report .pm-eyebrow { text-transform:uppercase; font-size:11px; letter-spacing:.11em; color:var(--cyan); margin:0; }
.pm-report .pm-big { font-size:clamp(34px,5vw,55px); font-weight:600; line-height:1.12; font-variant-numeric:tabular-nums; margin:14px 0; color:var(--cyan); }
.pm-big span { font-size:20px; color:var(--text2); font-weight:400; }
.pm-nav { display:flex; flex-wrap:wrap; gap:5px; padding:10px 35px 10px 0; margin-top:-10px; position:sticky; top:0; z-index:3; background:var(--bg1); }
.pm-nav button,.pm-example-controls button { font:inherit; font-size:12px; color:var(--text2); background:transparent; border:1px solid var(--border); padding:7px 10px; border-radius:5px; cursor:pointer; min-height:36px; }
.pm-nav button[aria-pressed=true],.pm-example-controls button[aria-pressed=true] { background:color-mix(in srgb,var(--cyan) 10%,var(--bg1)); border-color:var(--cyan); color:var(--text); }
.pm-report button:focus-visible,.pm-report input:focus-visible,.pm-report summary:focus-visible { outline:2px solid var(--cyan); outline-offset:3px; }
.pm-report .pm-stamp,.pm-report .pm-note,.pm-report figcaption,.pm-report .pm-provenance { color:var(--text2); font-size:12px; line-height:1.55; }
.pm-report .pm-stamp { margin:14px 0 25px; }
.pm-provenance { border-top:1px solid var(--border); padding-top:14px; }
.pm-report figure { margin:22px 0; }
.pm-report figcaption { margin-top:9px; }
.pm-component-strip { display:flex; height:35px; border:1px solid var(--border); border-radius:4px; overflow:hidden; }
.pm-component-strip span { min-width:0; box-shadow:inset -1px 0 var(--bg1); }
.pm-facts { display:grid; grid-template-columns:repeat(auto-fit,minmax(145px,1fr)); border-top:1px solid var(--border); border-bottom:1px solid var(--border); margin:22px 0; }
.pm-fact { padding:15px 14px 15px 0; display:flex; flex-direction:column; gap:4px; }
.pm-fact strong { font-size:24px; line-height:1.2; font-weight:500; font-variant-numeric:tabular-nums; }
.pm-fact span { font-size:13px; }.pm-fact small { color:var(--text2); font-size:11px; }
.pm-report .pm-takeaway { border-left:3px solid var(--cyan); padding:12px 16px; background:color-mix(in srgb,var(--cyan) 5%,var(--bg1)); max-width:none; }
.pm-ledger>div { display:grid; grid-template-columns:minmax(0,1fr) auto; align-items:baseline; gap:16px; border-bottom:1px solid var(--border); padding:10px 0; font-size:13px; }
.pm-ledger span { overflow-wrap:anywhere; }.pm-ledger strong { font-size:12px; font-weight:500; font-variant-numeric:tabular-nums; }
.pm-report summary { cursor:pointer; padding:12px 0; color:var(--text); font-size:13px; }
.pm-method { margin-top:26px; border-top:1px solid var(--border); }.pm-method>div { font-size:13px; }
.pm-experiment { border:1px solid var(--border); border-radius:8px; padding:20px; }
.pm-example-controls { display:flex; flex-wrap:wrap; gap:6px; }
.pm-example-grid { display:grid; grid-template-columns:minmax(0,1fr) 140px; align-items:center; gap:20px; }
.pm-example-grid svg { width:100%; max-height:200px; }.pm-example-grid text { fill:var(--text); font-size:12px; }
.pm-example-grid dl { margin:0; }.pm-example-grid dl>div { padding:8px 0; border-bottom:1px solid var(--border); }
.pm-example-grid dt { font-size:12px; color:var(--text2); }.pm-example-grid dd { margin:0; font-size:19px; font-variant-numeric:tabular-nums; }
.pm-spectrum-bars { display:flex; align-items:flex-end; height:125px; gap:4px; border-bottom:1px solid var(--border); }
.pm-spectrum-bars span { flex:1; min-height:1px; background:var(--purple); border-radius:2px 2px 0 0; }
.pm-axis { display:flex; justify-content:space-between; font-size:11px; color:var(--text2); margin-top:6px; }
.pm-compression>div { display:grid; grid-template-columns:70px minmax(0,1fr) 90px; gap:12px; align-items:center; margin:12px 0; font-size:13px; }
.pm-compression i { display:block; height:22px; background:var(--cyan); border-radius:3px; }.pm-compression>div:first-child i { opacity:.3; }
.pm-compression strong { font-weight:500; font-variant-numeric:tabular-nums; text-align:right; }
.pm-comparisons { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:20px; font-size:13px; }.pm-comparisons strong { color:var(--heading-color); }
.pm-inputs { display:grid; grid-template-columns:1fr 1fr; gap:20px; }.pm-inputs label { font-size:13px; }
.pm-inputs input { display:block; width:100%; margin-top:8px; padding:10px; background:var(--bg1); border:1px solid var(--border); border-radius:4px; color:var(--text); font:inherit; font-size:18px; }
#pm-threshold { display:block; width:100%; margin:18px 0; accent-color:var(--cyan); }
@media(max-width:650px) {
 .pm-report { padding:20px; font-size:14px; }.pm-modal .modal-content.modal-content-report { width:96%; }
 .pm-nav { padding-right:32px; }.pm-nav button,.pm-example-controls button { min-height:44px; }
 .pm-facts { grid-template-columns:repeat(2,minmax(0,1fr)); }.pm-fact strong { font-size:22px; }
 .pm-experiment { padding:14px; }.pm-example-grid { grid-template-columns:1fr; gap:0; }
 .pm-example-grid dl { display:grid; grid-template-columns:repeat(3,1fr); gap:10px; }
 .pm-inputs,.pm-comparisons { grid-template-columns:1fr; gap:12px; }.pm-comparisons p { margin:5px 0; }
 .pm-ledger>div { grid-template-columns:1fr; gap:3px; }.pm-compression>div { grid-template-columns:55px minmax(0,1fr) 75px; gap:8px; font-size:12px; }
}
`;
