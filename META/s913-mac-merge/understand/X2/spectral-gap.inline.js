
(()=>{
'use strict';
const $=id=>document.getElementById(id), NS='http://www.w3.org/2000/svg';
const reduce=matchMedia('(prefers-reduced-motion: reduce)');
let chapter='window',level=0,N=6,revealed=0,epsilon=.5,gamma=.5,playing=false,sweeping=false,raf=0,last=0,acc=0,manualReduce=false;
function motionOff(){return reduce.matches||manualReduce}
const levels=['THE INTUITION','THE FINITE MATRIX','THE OPERATOR','THE PROOF OBLIGATIONS'];
const copy={window:[
 ["The same small calculation can hide two different answers.","<p>Imagine two systems with infinitely many possible states. In the starting example, we check six selected states in each and find the same energies: <strong>1, 2, 3, 4, 5 and 6</strong>. Both also have a lowest-energy state at 0. We have checked only part of each system.</p><ol><li><strong>Compare:</strong> the white dots show energies we already checked. Both pictures match.</li><li><strong>Reveal:</strong> A’s newly revealed low energies stay at 1. B has a state at ½, another at ⅓, another at ¼, and so on.</li><li><strong>Ask about every state:</strong> A keeps the interval from 0 to 1 empty. B has positive energies below any positive threshold we choose.</li></ol><p><strong>The lesson:</strong> checking a finite selection of states cannot, by itself, tell these possibilities apart. A gap claim needs information about the states left out.</p><span class=\"lesson-cue\">Try the three numbered buttons below. “Hidden” means left out of the calculation, not somewhere off to the right on the energy axis.</span>"],
 ["Compression keeps some matrix entries and discards the rest.","<p>In these diagonal examples, the diagonal entries are eigenvalues: allowed energies. Let P<sub>N</sub> retain basis vectors e<sub>0</sub>, …, e<sub>N</sub>. Both compressed matrices are identical:</p><div class=\"equation\">P<sub>N</sub> A<sub>N</sub> P<sub>N</sub> = P<sub>N</sub> B<sub>N</sub> P<sub>N</sub> = diag(0, 1, …, N)<br>A tail: 1, 1, 2, 1, 3, 1, …<br>B tail: 1, 1, 2, ½, 3, ⅓, …</div><p>These are <strong>basis slots, not the lowest N energies</strong>. Omitted slots can therefore reveal energies below 1. Every positive entry of A is at least 1. For any proposed gap δ &gt; 0, choose j &gt; 1/δ: B has an eigenvalue 1/j in (0, δ).</p><p>For example, a proposed gap of 0.01 fails at j = 101. Seeing 24 dots illustrates the sequence; the argument with arbitrary j covers every positive threshold.</p><span class=\"lesson-cue\">Changing N constructs a fresh matching pair. It is not one fixed pair agreeing at every cutoff.</span>"],
 ['Both examples remain genuinely unbounded.', '<p>An unbounded operator is defined only on states for which its output exists in the Hilbert space. Use diagonal multiplication operators on ℓ²(ℕ₀), with their maximal domains. The common odd tail grows without bound; the even tail is bounded in both examples. Consequently the two domains agree, while their gap behavior differs.</p><div class="equation">D(T) = {x ∈ ℓ² : ∑<sub>k</sub> |λ<sub>k</sub>x<sub>k</sub>|² &lt; ∞}<br>λ<sup>A</sup><sub>N+2j−1</sub> = λ<sup>B</sup><sub>N+2j−1</sub> = j<br>λ<sup>A</sup><sub>N+2j</sub> = 1, λ<sup>B</sup><sub>N+2j</sub> = 1/j (j ≥ 1)</div><p>Real nonnegative symbols give self-adjoint nonnegative operators on these domains. The candidate Lean development must prove those facts and connect its gap statement to the project’s spectral predicates.</p>'],
 ['The order of quantifiers is the content.', '<div class="equation">For every N, there exist A<sub>N</sub>, B<sub>N</sub>:<br>same finite compression, same maximal domain;<br>A<sub>N</sub> has gap 1, B<sub>N</sub> has no positive gap.</div><p>This does not say that one fixed pair agrees at every cutoff. If two diagonal operators agreed on every finite prefix, their symbols would agree everywhere. It also does not rule out certificates that use analytical information about the tail.</p><ul class="obligations"><li>Construct both maximal-domain operators and prove self-adjointness, nonnegativity and domain equality.</li><li>Prove equality of the finite compressions and identify the vacuum.</li><li>Prove A’s gap and B’s positive eigenvalues 1/j tending to zero.</li><li>Check non-vacuity and pure-kernel dependency closure.</li></ul>']
],certificate:[
 ["We need a rule for the unseen states, not just more dots.","<p>This is a <strong>separate example</strong>, not a certificate for system B. Suppose we can prove three things about excited states with no vacuum component:</p><ol><li>The part we computed has an energy floor of <strong>1</strong>.</li><li>The part we left out has an energy floor of <strong>4</strong>—a bound for all of it, not a guess from a few samples.</li><li>We have an upper bound on the interaction between the two parts. Mixing can lower their combined energy.</li></ol><p>The question is whether enough of the energy floor survives the mixing. With mixing bound 0.50, the comparison gives a floor of about <strong>0.92</strong>, above our requested 0.50. With the weaker interaction bound 2.20, this test cannot promise the same gap.</p><p><strong>Why this helps:</strong> one proved inequality can cover infinitely many states. Its assumptions must actually be proved for the operator. A failed test leaves the gap unknown.</p><span class=\"lesson-cue\">Try “Passing example” and “Inconclusive example.” Here the chart’s dot represents your two slider settings, not an energy level.</span>"],
 ["Turn the energy estimate into a two-by-two matrix test.","<p>Write u and v for the norms of the finite and tail pieces of an excited state. Actual operator bounds would give q ≥ a u² + b v² − 2εuv. To guarantee the requested floor γ, subtract γ(u²+v²):</p><div class=\"equation\">M<sub>γ</sub> = [[a−γ, −ε], [−ε, b−γ]]<br>a &gt; γ, b &gt; γ, (a−γ)(b−γ) &gt; ε²</div><p>These strict conditions make the comparison matrix positive definite, giving q ≥ γ(u²+v²). Here a = 1 and b = 4. At γ = ε = 0.5, the determinant test is <strong>1.75 &gt; 0.25</strong>, with margin 1.50. At ε = 2.2, it compares 1.75 with 4.84 and fails.</p><p>Failure means these bounds are insufficient, not that the operator is gapless. A formal numerical certificate needs exact or rigorously enclosed values.</p><span class=\"lesson-cue\">The shaded region is where the strict test succeeds. Its boundary is excluded from this sufficient test.</span>"],
 ['The estimate must hold on a real quadratic-form domain.', '<p>Let H be nonnegative and self-adjoint, with a specified vacuum. Decompose its excited subspace orthogonally into finite and tail pieces. Require the form domain to split under these projections, and bound the diagonal forms below by a and b and the mixed form in magnitude by ε‖x‖‖y‖.</p><div class="equation">q(x+y) ≥ a‖x‖² + b‖y‖² − 2ε‖x‖‖y‖<br>≥ γ‖x+y‖²</div><p>A separate spectral argument must turn this form bound into exclusion of spectrum in (0,γ). The recently proved support theorem says an already spectrum-free interval has zero spectral projection; it does not alone prove this reverse step.</p>'],
 ['A numerical margin is only one premise of the certificate.', '<p>The numerical test is just one layer: the analytic and spectral steps must justify applying it to the operator. The strict determinant test is sufficient. A nonpositive margin establishes only that this particular certificate does not apply. The curve plotted here is the smaller eigenvalue of the comparison matrix.</p><div class="equation">μ₋ = (a+b − √((a−b)² + 4ε²)) / 2<br>0 &lt; γ &lt; μ₋ is sufficient.</div><ul class="obligations"><li>Prove self-adjointness, a vacuum and a nontrivial excited subspace.</li><li>Establish form-domain invariance under the two orthogonal projections.</li><li>Prove all three bounds for the actual operator; do not take the desired gap itself as a premise.</li><li>Derive the spectral exclusion and the project’s nonzero excited-mass condition.</li><li>Supply exact arithmetic evidence and pure-kernel guards; keep exploratory numerics separate.</li></ul>']
]};
function node(tag,attrs={},text){const e=document.createElementNS(NS,tag);for(const[k,v]of Object.entries(attrs))e.setAttribute(k,String(v));if(text!==undefined)e.textContent=text;return e}
function add(svg,tag,attrs,text){const e=node(tag,attrs,text);svg.appendChild(e);return e}
function setup(svg,h){const w=Math.max(260,svg.parentElement.clientWidth);svg.replaceChildren();svg.setAttribute('viewBox',`0 0 ${w} ${h}`);return w}
function drawSpectrum(id,isB){const svg=$(id),w=setup(svg,242),left=27,right=w-20,base=174,scale=(right-left)/2.2,x=e=>left+e*scale;
 const color=isB?'var(--b)':'var(--a)';
 add(svg,'rect',{x:left,y:39,width:scale,height:base-39,fill:isB?'#ffc7800c':'var(--shade)'});add(svg,'text',{x:left+8,y:28},level===0?'look between 0 and 1':'candidate gap (0, 1)');
 add(svg,'line',{x1:x(1),y1:39,x2:x(1),y2:base,stroke:color,'stroke-dasharray':'2 5','stroke-opacity':.45});
 add(svg,'line',{x1:left,y1:base,x2:right,y2:base,stroke:'var(--line)'});
 for(const e of[0,.5,1,1.5,2]){add(svg,'line',{x1:x(e),y1:base,x2:x(e),y2:base+5,stroke:'var(--line)'});add(svg,'text',{x:x(e),y:base+22,'text-anchor':'middle'},String(e))}
 add(svg,'text',{x:right,y:base+43,'text-anchor':'end'},level===0?'energy →':'energy λ →');add(svg,'circle',{cx:left,cy:base-7,r:5,fill:'var(--ink)'});add(svg,'text',{x:left,y:base+43},level===0?'lowest state':'vacuum');
 for(let k=1;k<=Math.min(N,2);k++)add(svg,'circle',{cx:x(k),cy:base-7,r:5,fill:'var(--ink)'});
 for(let j=1;j<=24;j++){const opacity=Math.max(0,Math.min(1,revealed-j+1));if(opacity===0)continue;const e=isB?1/j:1,cy=base-23-((j-1)%8)*11;
  if(opacity<1){add(svg,'circle',{cx:x(e),cy,r:5+(1-opacity)*13,fill:color,opacity:opacity*.10})}
  add(svg,'circle',{cx:x(e),cy,r:4,fill:color,opacity});if(j<=2)add(svg,'circle',{cx:x(j),cy:43,r:3.5,fill:color,opacity})}
 add(svg,'text',{x:right,y:67,'text-anchor':'end'},'high-energy tail →');
 if(revealed>1){if(isB){add(svg,'text',{x:left+8,y:56,class:'strong',style:'fill:var(--b)'},'positive energies enter');if(revealed>3)add(svg,'text',{x:left+8,y:74,style:'fill:var(--b)'},'1/j → 0')}else{add(svg,'text',{x:left+8,y:86,class:'strong',style:'fill:var(--a)'},'still empty')}}
 if(revealed===0)add(svg,'text',{x:left+8,y:base-47},'tail not yet revealed');
}
function bound(e){return(5-Math.sqrt(9+4*e*e))/2}
function drawCertificate(){const svg=$('certificate-plot'),w=setup(svg,300),l=42,r=w-18,t=24,b=250,x=e=>l+e/3*(r-l),y=g=>b-g/1.5*(b-t);let path=`M ${x(0)} ${y(0)}`;
 for(let k=0;k<=100;k++){const e=k/100*2;path+=` L ${x(e)} ${y(Math.max(0,bound(e)))}`}
 path+=` L ${x(2)} ${y(0)} Z`;add(svg,'path',{d:path,fill:'var(--shade)'});
 let curve='';for(let k=0;k<=100;k++){const e=k/100*2;curve+=`${k?'L':'M'} ${x(e)} ${y(Math.max(0,bound(e)))}`};add(svg,'path',{d:curve,fill:'none',stroke:'var(--a)','stroke-width':2});
 for(const e of[0,1,2,3]){add(svg,'line',{x1:x(e),y1:t,x2:x(e),y2:b,stroke:'var(--line)','stroke-opacity':.35});add(svg,'text',{x:x(e),y:b+20,'text-anchor':'middle'},e)}
 for(const g of[0,.5,1,1.5]){add(svg,'line',{x1:l,y1:y(g),x2:r,y2:y(g),stroke:'var(--line)','stroke-opacity':.35});add(svg,'text',{x:l-8,y:y(g)+4,'text-anchor':'end'},g)}
 add(svg,'text',{x:l,y:15},level===0?'requested minimum':'trial gap γ');add(svg,'text',{x:r,y:291,'text-anchor':'end'},level===0?'mixing bound →':'coupling bound ε →');add(svg,'text',{x:x(.14),y:y(.23),class:'strong'},level===0?'test passes':'sufficient');
 add(svg,'text',{x:x(1.7),y:y(1.23),style:'fill:var(--b)'},'inconclusive');
 add(svg,'line',{x1:l,y1:y(gamma),x2:r,y2:y(gamma),stroke:'var(--b)','stroke-dasharray':'3 5','stroke-opacity':.45});
 if(gamma<1){const crossing=Math.sqrt((1-gamma)*(4-gamma));add(svg,'circle',{cx:x(crossing),cy:y(gamma),r:5,fill:'var(--bg)',stroke:'var(--a)','stroke-width':1.5});add(svg,'text',{x:x(crossing)+8,y:y(gamma)-10},'boundary')}
 add(svg,'line',{x1:x(epsilon),y1:b,x2:x(epsilon),y2:y(gamma),stroke:'var(--muted)','stroke-dasharray':'3 4'});add(svg,'circle',{cx:x(epsilon),cy:y(gamma),r:15,fill:valid()?'var(--a)':'var(--b)',opacity:.10});add(svg,'circle',{cx:x(epsilon),cy:y(gamma),r:7,fill:valid()?'var(--a)':'var(--b)',stroke:'var(--bg)','stroke-width':2});
}
function valid(){return 1>gamma&&4>gamma&&(1-gamma)*(4-gamma)>epsilon*epsilon}
function narration(){
 const plain=level===0;
 const name=['Plain language','Undergraduate','Graduate','Postgraduate'][level];
 $('level-label').textContent=levels[level];
 $('level-feedback').textContent=name+' selected — lesson, labels and readouts updated below.';
 $('narration-title').textContent=copy[chapter][level][0];
 $('narration-content').innerHTML=copy[chapter][level][1];
 $('window-title').textContent=['The part we checked looks identical.','Equal finite compressions, different spectra.','Same operator domains, different spectral behavior.','For every cutoff, a fresh counterexample.'][level];
 $('window-subtitle').textContent=['The difference is in states we have not checked yet.','The matrix keeps selected basis slots, not the globally lowest energies.','The common unbounded tail gives the same maximal domain in both cases.','The claim is for every N there exists a pair, not one pair for every N.'][level];
 $('a-title').textContent=(plain?'System A':'Operator A')+' · a gap of 1';
 $('b-title').textContent=(plain?'System B':'Operator B')+' · no positive gap';
 $('prefix-label').textContent=plain?'energy values checked':'diagonal entries';
 $('observed-key').textContent=plain?'Energy already checked':'Observed coordinate';
 $('cutoff-label').textContent=plain?'Number of states checked':'Basis cutoff N';
 $('coupling-label').textContent=plain?'How strong can the mixing be?':'Coupling bound ε';
 $('gamma-label').textContent=plain?'Minimum energy we hope to guarantee':'Proposed gap γ';
 $('certificate-title').textContent=['What extra information would be enough?','Does the comparison matrix stay positive?','A uniform bound on the form domain.','From form lower bounds to spectral exclusion.'][level];
 $('certificate-reading').innerHTML=plain
  ? '<strong>A new kind of picture:</strong> left to right is the bound on mixing; bottom to top is the minimum energy we want to guarantee. The dot marks the two slider settings. Start with the passing example, then allow stronger mixing and watch the guarantee disappear.'
  : '<strong>Parameter space, not a spectrum:</strong> the horizontal axis is ε and the vertical axis is γ. The curve is μ₋(ε), the smaller eigenvalue of the comparison matrix. The strict sufficient region is 0 &lt; γ &lt; μ₋. A point outside it is inconclusive.';
 $('margin').hidden=plain;
 $('boundary-readout').hidden=plain;
}
function windowCoach(){
 const j=Math.floor(revealed);
 let text;
 if(j===0)text='We checked selected states with energies 1 through '+N+'. The white dots near zero match. The unshown states could change the answer: click “2 · Reveal the difference”.';
 else if(j===1)text='The first revealed low energy is 1 in both systems. So far they still look alike. Reveal another pair: a new state in B will have energy ½.';
 else if(j<=4)text='Now B has positive energies '+(j===2?'1 and ½':'1, ½, ⅓'+(j===4?' and ¼':''))+'. The new dots enter the shaded interval. A’s low-energy dots stay at 1, so its interval from 0 to 1 remains empty.';
 else text='The smallest fully revealed positive energy in B is 1/'+j+' ≈ '+(1/j).toFixed(3)+'. Continuing gives still smaller positive values. Even a proposed gap of 0.01 fails at 1/101. A’s positive energies never fall below 1.';
 $('window-coach').textContent=text;
 for(const [id,n] of [['guide-known',0],['guide-reveal',4],['guide-limit',24]])$(id).setAttribute('aria-pressed',String(revealed===n));
}
function prefixRail(){const rail=$('prefix-rail');rail.replaceChildren();for(let i=0;i<=N;i++){const cell=document.createElement('span');cell.className='prefix-cell';cell.textContent=i;rail.appendChild(cell)}const tail=document.createElement('span');tail.className='prefix-tail';tail.textContent='│ ? ? ? …';rail.appendChild(tail)}
function status(){
 const prefix=Array.from({length:N+1},(_,i)=>i).join(', '),j=Math.floor(revealed);
 $('cutoff-value').textContent=N;
 $('prefix-match').textContent=level===0?'The same '+N+' selected states, plus the lowest state':'Same first '+N+' excited basis coordinates';
 $('reveal-count').textContent=String(j).padStart(2,'0')+' / 24 tail pairs';
 $('reveal-progress').style.width=revealed/24*100+'%';
 $('reveal-status').textContent=level===0
  ? 'The picture is a finite illustration. The rule 1/j, continued for every positive integer j, is what defeats every positive gap in B.'
  : revealed===0?'The finite matrices agree: diag('+prefix+'). The tails are hidden.'
  : j+' tail pairs revealed. A excludes (0,1); B includes 1/j. The entire infinite sequence—not these frames—establishes gaplessness.';
 windowCoach();
}
function certificateStatus(){
 const pass=valid(),margin=(1-gamma)*(4-gamma)-epsilon*epsilon,floor=bound(epsilon);
 $('coupling-value').textContent=epsilon.toFixed(2);
 $('gamma-value').textContent=gamma.toFixed(2);
 $('verdict').textContent=pass
  ? (level===0?'These bounds would support the requested minimum.':'Illustrative inequality holds')
  : 'Inconclusive · this test does not certify';
 $('verdict').className=pass?'':'warning';
 $('verdict').parentElement.dataset.pass=String(pass);
 $('margin').textContent='Determinant margin '+margin.toFixed(3)+' · a − γ = '+(1-gamma).toFixed(2);
 $('boundary-readout').textContent=gamma<1?'At γ = '+gamma.toFixed(2)+', the strict test needs ε < '+Math.sqrt((1-gamma)*(4-gamma)).toFixed(3)+'…':'This trial gap meets or exceeds the finite-block floor a = 1.';
 $('certificate-coach').textContent=floor>0
  ? 'With mixing bound '+epsilon.toFixed(2)+', the comparison gives an energy floor of about '+floor.toFixed(2)+'. You requested '+gamma.toFixed(2)+'. '+(pass?'The requested minimum is below that floor.':'The strict test needs the requested minimum to be below that floor; rounded values here are only a guide.')
  : 'With mixing bound '+epsilon.toFixed(2)+', these estimates do not guarantee a positive energy floor. The actual operator could still have a gap.';
 $('verdict-note').textContent=pass?'This conclusion requires the actual operator, domain and energy bounds to be proved. The new certificate is proposed Lean work.':'Failure of a sufficient test is not proof that the actual operator is gapless.';
}
function render(){if(chapter==='window'){drawSpectrum('spectrum-a',false);drawSpectrum('spectrum-b',true)}else drawCertificate()}
function stop(){playing=false;sweeping=false;cancelAnimationFrame(raf);raf=0;last=0;acc=0;$('play').textContent='Play reveal';$('play').setAttribute('aria-pressed','false');$('sweep').textContent='Watch the boundary';$('sweep').setAttribute('aria-pressed','false');$('reveal-status').setAttribute('aria-live','polite');$('window-coach').setAttribute('aria-live','polite');$('verdict').parentElement.setAttribute('aria-live','polite')}
function frame(time){if(!playing&&!sweeping)return;const dt=last?Math.min(.05,(time-last)/1000):0;last=time;acc+=dt;
 if(playing){revealed=Math.min(24,revealed+dt*2);drawSpectrum('spectrum-a',false);drawSpectrum('spectrum-b',true);$('reveal-progress').style.width=`${revealed/24*100}%`;if(acc>.6){status();acc=0}if(revealed===24){status();stop();return}}
 if(sweeping){epsilon=Math.min(3,epsilon+dt*.35);$('coupling').value=epsilon;drawCertificate();certificateStatus();if(epsilon===3){stop();certificateStatus();return}}
 raf=requestAnimationFrame(frame)}
function updateURL(){const url=new URL(location.href);url.searchParams.set('scene',chapter);url.searchParams.set('level',String(level));history.replaceState(null,'',url);$('share-status').textContent=''}
function selectChapter(which,writeURL=true){stop();chapter=which;$('window-scene').hidden=which!=='window';$('certificate-scene').hidden=which!=='certificate';$('chapter-window').setAttribute('aria-pressed',String(which==='window'));$('chapter-certificate').setAttribute('aria-pressed',String(which==='certificate'));narration();status();render();certificateStatus();prefs();if(writeURL)updateURL()}
function prefs(){if(motionOff())stop();$('play').disabled=motionOff();$('sweep').disabled=motionOff();$('play').textContent=motionOff()?'Reduced motion · use Step':'Play reveal';$('sweep').textContent=motionOff()?'Reduced motion · use sliders':'Watch the boundary'}
$('chapter-window').onclick=()=>selectChapter('window');$('chapter-certificate').onclick=()=>selectChapter('certificate');
$('level').onchange=e=>{stop();level=Number(e.target.value);narration();status();certificateStatus();render();prefs();updateURL();$('explore').scrollIntoView({behavior:motionOff()?'instant':'smooth',block:'start'})};
$('cutoff').oninput=e=>{stop();N=Number(e.target.value);revealed=0;prefixRail();status();render();prefs()};
$('play').onclick=()=>{if(playing){stop();status();return}if(motionOff())return;if(revealed>=24)revealed=0;playing=true;$('reveal-status').setAttribute('aria-live','off');$('window-coach').setAttribute('aria-live','off');$('play').textContent='Pause reveal';$('play').setAttribute('aria-pressed','true');last=0;raf=requestAnimationFrame(frame)};
$('step').onclick=()=>{stop();revealed=Math.min(24,Math.floor(revealed)+1);status();render();prefs()};
$('rewind').onclick=()=>{stop();revealed=0;status();render();prefs()};
for(const id of['coupling','gamma'])$(id).oninput=e=>{stop();if(id==='coupling')epsilon=Number(e.target.value);else gamma=Number(e.target.value);certificateStatus();render();prefs()};
$('sweep').onclick=()=>{if(sweeping){stop();certificateStatus();return}if(motionOff())return;epsilon=0;$('coupling').value=0;sweeping=true;$('verdict').parentElement.setAttribute('aria-live','off');$('sweep').textContent='Pause coupling';$('sweep').setAttribute('aria-pressed','true');last=0;raf=requestAnimationFrame(frame)};
function preset(e,g){stop();epsilon=e;gamma=g;$('coupling').value=e;$('gamma').value=g;certificateStatus();render();prefs()}
$('safe').onclick=()=>preset(.5,.5);$('unsafe').onclick=()=>preset(2.2,.5);$('reduce-motion').onchange=e=>{manualReduce=e.target.checked;prefs()};
$('begin').onclick=()=>{$('basics-title').scrollIntoView({behavior:motionOff()?'instant':'smooth',block:'start'})};
$('try-lesson').onclick=()=>{$(chapter==='window'?'window-scene':'certificate-scene').scrollIntoView({behavior:motionOff()?'instant':'smooth',block:'start'})};
function showTail(n){stop();revealed=n;status();render();prefs()}
$('guide-known').onclick=()=>showTail(0);
$('guide-reveal').onclick=()=>showTail(4);
$('guide-limit').onclick=()=>showTail(24);
$('share').onclick=async()=>{updateURL();const url=new URL(location.href);url.hash='explore';try{await navigator.clipboard.writeText(url.href);$('share-status').textContent='Scene link copied.'}catch{$('share-status').textContent=url.href}};
function readURL(){const p=new URLSearchParams(location.search),requested=Number(p.get('level'));level=Number.isInteger(requested)&&requested>=0&&requested<=3?requested:0;$('level').value=String(level);selectChapter(p.get('scene')==='certificate'?'certificate':'window',false)}
window.addEventListener('popstate',readURL);
document.addEventListener('visibilitychange',()=>{if(document.hidden){stop();certificateStatus();status();prefs()}});reduce.addEventListener('change',prefs);
new ResizeObserver(render).observe($('explainer'));prefixRail();status();readURL();
})();
