// Attributed editorial explanations, authored after source review. These do not
// replace or rewrite a session's journal, heartbeat, capsule, or proof receipt.
// Each drawing has its own composition; figure() only escapes text and records
// the explicit layout coordinates for audit. All artwork uses a dark plate so
// its contrast is independent of the surrounding application theme.
const xml = (text) => String(text).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&apos;'}[c]));
function figure(id, viewport, width, height, title, description, shapes, rows) {
  const layout = rows.map(([x,y,size,text]) => `  (${x}, ${y}, ${Math.ceil(text.length * size * 0.55)}, ${size}, "${text.replace(/"/g,"'")}")`).join('\n');
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${width} ${height}" role="img" aria-labelledby="${id}-title ${id}-desc">
<!-- LAYOUT viewport=${viewport} canvas=${width}x${height}
${layout}
  Mobile body is at least 17 units on a 360-wide canvas; 320px gives 15.1px.
-->
<title id="${id}-title">${xml(title)}</title><desc id="${id}-desc">${xml(description)}</desc>
<rect width="${width}" height="${height}" rx="12" fill="#10252e"/>
<g stroke-linecap="round" stroke-linejoin="round">${shapes}</g>
<g font-family="system-ui, sans-serif">${rows.map(([x,y,size,text,color]) => `<text x="${x}" y="${y}" font-size="${size}" fill="${color || '#f4fafb'}">${xml(text)}</text>`).join('')}</g></svg>`;
}

const attainmentDesktop = figure('re-attain-desktop','desktop',720,332,
  'A nearest limit is not automatically a local operator',
  'A target sits outside a convex set of feasible vacuum images. Its nearest point lies on the closure boundary. The unresolved question is whether that point is an actual image of an allowed local operator. Closedness is exactly the condition for every target to have a minimizer.',
  `<path d="M42 250 C24 168 60 108 148 100 C214 98 254 148 248 237 C196 276 104 288 42 250Z" fill="#173e43" stroke="#82dfd0" stroke-width="2" stroke-dasharray="6 5"/>
<circle cx="92" cy="156" r="5" fill="#82dfd0"/><circle cx="150" cy="192" r="5" fill="#82dfd0"/><circle cx="181" cy="141" r="5" fill="#82dfd0"/>
<path d="M248 203 L340 145" fill="none" stroke="#ffcf80" stroke-width="3"/>
<circle cx="248" cy="203" r="7" fill="#10252e" stroke="#ffcf80" stroke-width="3"/><circle cx="340" cy="145" r="6" fill="#f4fafb"/>
<path d="M396 94 V270" stroke="#50717b"/>
<rect x="420" y="182" width="268" height="76" rx="8" fill="#173e43"/>`,
  [[24,34,24,'Can the best limit be reached?'],[24,63,17,'Fixed tube · operator norm budget K ≥ 0','#b8ccd2'],
   [49,309,18,'Dots: actual images BΩ','#82dfd0'],[270,115,18,'Target DΩ'],[259,237,17,'Nearest limit','#ffcf80'],
   [423,122,18,'The missing condition:'],[423,152,22,'the image set is closed'],
   [438,211,18,'Every target has'],[438,239,18,'an actual minimizer.'],[423,292,17,'Equivalence, not closedness.','#ffcf80']]);

const attainmentMobile = figure('re-attain-mobile','mobile',360,480,
  'The nearest limit and the missing local operator',
  'Actual feasible vacuum images are dots in a convex region. A target projects to its closure boundary, where actual membership is still a question. Closedness is equivalent to universal attainment; closedness at positive budgets is not asserted.',
  `<path d="M38 253 C22 180 55 126 132 120 C192 118 223 164 216 241 C166 281 85 287 38 253Z" fill="#173e43" stroke="#82dfd0" stroke-width="2" stroke-dasharray="6 5"/>
<circle cx="75" cy="174" r="5" fill="#82dfd0"/><circle cx="130" cy="217" r="5" fill="#82dfd0"/><circle cx="170" cy="157" r="5" fill="#82dfd0"/>
<path d="M216 208 L298 150" stroke="#ffcf80" stroke-width="3"/><circle cx="216" cy="208" r="7" fill="#10252e" stroke="#ffcf80" stroke-width="3"/><circle cx="298" cy="150" r="6" fill="#f4fafb"/>
<rect x="20" y="321" width="320" height="102" rx="8" fill="#173e43"/>`,
  [[20,31,22,'A limit is not yet an operator'],[20,60,17,'Fixed tube · budget K ≥ 0','#b8ccd2'],[250,118,17,'Target DΩ'],
   [221,244,17,'Nearest limit','#ffcf80'],[38,300,17,'Dots: actual images BΩ','#82dfd0'],
   [34,348,18,'Closed feasible image set'],[34,377,18,'⇔ every target has'],[34,406,18,'an actual local minimizer.'],
   [20,454,17,'Positive-budget closedness: open.','#ffcf80']]);

const remoteDesktop = figure('re-remote-desktop','desktop',720,350,
  'Distance weakens covariance, leaving an error floor',
  'A fixed local detector A has nonzero covariance c with target D. Candidate B moves into a distant translated box. The covariance it can sustain is bounded by operator norm times exponential decay. When weighted budget vanishes, every allowed B eventually has error at least delta equal to c divided by twice norm A.',
  `<rect x="30" y="92" width="185" height="99" rx="8" fill="#173e43" stroke="#82dfd0" stroke-width="2"/>
<rect x="505" y="92" width="185" height="99" rx="8" fill="#3e3528" stroke="#ffcf80" stroke-width="2"/>
<path d="M230 143 C305 112 365 158 484 143" fill="none" stroke="#b8ccd2" stroke-width="2" stroke-dasharray="5 7"/>
<path d="M471 137 L484 143 L471 149" fill="none" stroke="#b8ccd2" stroke-width="2"/>
<path d="M34 258 H685" stroke="#ffcf80" stroke-width="2" stroke-dasharray="7 5"/>
<path d="M34 292 H685" stroke="#50717b"/>
<rect x="272" y="239" width="177" height="37" rx="6" fill="#10252e"/>`,
  [[24,34,24,'More reach needs more operator norm'],[24,63,17,'Massive free scalar · m > 0 · spatial separation L > 4','#b8ccd2'],
   [47,124,19,'Fixed detector A'],[47,161,17,'Target D: c > 0','#82dfd0'],[524,124,19,'Remote candidate B'],[524,161,17,'‖B‖ ≤ K(L)','#ffcf80'],
   [246,110,17,'Covariance decays','#b8ccd2'],[241,181,17,'rate exp(−2πm(L−4))','#b8ccd2'],
   [34,226,18,'If K(L) × decay → 0:'],[289,264,20,'error ≥ δ > 0','#ffcf80'],
   [35,322,18,'δ = c / (2‖A‖) · an eventual floor, not an error limit']]);

const remoteMobile = figure('re-remote-mobile','mobile',360,526,
  'A growing budget can still leave a positive error floor',
  'A fixed detector A and target D have nonzero covariance. A remote operator B has norm budget K of distance. If this budget times massive exponential decay tends to zero, the error of every feasible B eventually stays above delta. This is not a statement that error tends to one.',
  `<rect x="20" y="84" width="320" height="80" rx="8" fill="#173e43" stroke="#82dfd0" stroke-width="2"/>
<path d="M180 177 V239 M174 226 L180 239 L186 226" fill="none" stroke="#b8ccd2" stroke-width="2" stroke-dasharray="5 5"/>
<rect x="20" y="252" width="320" height="80" rx="8" fill="#3e3528" stroke="#ffcf80" stroke-width="2"/>
<path d="M24 420 H336" stroke="#ffcf80" stroke-width="2" stroke-dasharray="7 5"/>
<rect x="91" y="402" width="181" height="35" rx="6" fill="#10252e"/>`,
  [[20,32,22,'Distance leaves an error floor'],[20,60,17,'Massive free scalar · m > 0','#b8ccd2'],
   [36,113,19,'Fixed detector A + target D'],[36,144,17,'c = ‖cov(A,D)‖ > 0','#82dfd0'],
   [20,204,17,'Exponential'],[20,230,17,'decay','#b8ccd2'],[207,204,17,'L > 4'],[207,230,17,'separation','#b8ccd2'],
   [36,283,19,'Remote candidate B'],[36,312,17,'Operator norm ≤ K(L)','#ffcf80'],
   [20,366,17,'K(L) exp(−2πm(L−4)) → 0'],[108,427,20,'error ≥ δ > 0','#ffcf80'],
   [20,467,18,'δ = c / (2‖A‖)'],[20,498,17,'An eventual floor, not a limit.','#b8ccd2']]);

// The grid is open, not periodic. Its amber interior is A-complement; every
// row and column also contains a teal A vertex. Crossing edges count once.
function complementGrid(x,y,step) {
  let result='';
  const hole=(i,j)=>i>0&&i<4&&j>0&&j<4;
  for(let i=0;i<5;i++) for(let j=0;j<5;j++) {
    for(const [di,dj] of [[1,0],[0,1]]) if(i+di<5&&j+dj<5) {
      const cross=hole(i,j)!==hole(i+di,j+dj);
      result+=`<path d="M${x+j*step} ${y+i*step} L${x+(j+dj)*step} ${y+(i+di)*step}" stroke="${cross?'#ffcf80':'#50717b'}" stroke-width="${cross?4:2}"/>`;
    }
    result+=`<circle cx="${x+j*step}" cy="${y+i*step}" r="7" fill="${hole(i,j)?'#ffcf80':'#82dfd0'}" stroke="#10252e" stroke-width="2"/>`;
  }
  return result;
}
const gridDesktop = figure('re-grid-desktop','desktop',720,342,
  'Read the same quantum cut from the other side',
  'An open grid has region A on its outer frame and complement A-c inside. A meets every row and column, so the complement has no full row or column. Complement symmetry of a normalized pure state makes the entropies equal. Bounding the complement by crossing-edge count gives a boundary-squared mutual-information bound.',
  complementGrid(50,112,38)+`<path d="M258 94 V283" stroke="#50717b"/><circle cx="286" cy="112" r="6" fill="#82dfd0"/><circle cx="286" cy="144" r="6" fill="#ffcf80"/><rect x="278" y="174" width="414" height="92" rx="8" fill="#173e43"/>`,
  [[24,34,24,'The complement carries the same entropy'],[24,63,17,'Open L × L grid · pure state ‖Ω‖ = 1 · q levels per site','#b8ccd2'],
   [303,118,18,'A meets every row and column','#82dfd0'],[303,150,18,'Aᶜ has no full row or column','#ffcf80'],
   [294,204,20,'S(A) = S(Aᶜ)'],[294,239,20,'I(A:Aᶜ) = 2S(A) ≤ ½ log(q) b²'],
   [25,300,17,'b counts edges crossing the cut.'],[25,325,17,'The bound is quadratic; the general linear area law remains open.','#b8ccd2']]);

const gridMobile = figure('re-grid-mobile','mobile',360,535,
  'The complement reveals the quantum boundary bound',
  'Teal A meets every row and column of this open grid. Amber complement has no full row or column. Under a normalized pure state, S(A) equals S(A-complement), and mutual information across the cut is twice that entropy. The resulting bound is quadratic in crossing edges, not a general linear area law.',
  complementGrid(84,117,48)+`<circle cx="24" cy="339" r="6" fill="#82dfd0"/><circle cx="24" cy="369" r="6" fill="#ffcf80"/><rect x="18" y="395" width="324" height="92" rx="8" fill="#173e43"/>`,
  [[20,31,22,'Read the other side of the cut'],[20,60,17,'Open grid · normalized pure state','#b8ccd2'],
   [20,89,17,'q levels per site · b crossing edges','#b8ccd2'],
   [40,345,17,'A meets every row and column','#82dfd0'],[40,375,17,'Aᶜ has no full row or column','#ffcf80'],
   [33,423,19,'S(A) = S(Aᶜ)'],[33,451,19,'I(A:Aᶜ) = 2S(A)'],[33,477,19,'≤ ½ log(q) b²'],
   [20,517,17,'Quadratic bound, not an area law.','#b8ccd2']]);

const explainers = [
  {
    id: 's1031-when-a-limit-has-an-operator',
    session_ids: ['1031'],
    investigation_ids: ['codex-tube-error-attainment-2026-11-02'],
    title: 'A nearest limit still needs an operator',
    question: 'When does the best approximation become a choice we can actually make?',
    summary: 'Fix a finite tube and an operator norm budget K ≥ 0. The allowed vacuum images have a unique nearest vector in their closure, but that limit need not be an allowed image. Every target has an actual minimizing local operator exactly when the feasible image set is closed.',
    mechanism: 'Projection finds the best vector in the closure. Closedness brings it back into the feasible set; conversely, rank-one ambient targets test every possible closure point.',
    why: 'This isolates the precise extra condition needed to turn arbitrarily good approximations into an attained optimum.',
    limitation: 'Positive-budget closedness is not established. Zero budget and zero target provide actual controls. This explanation reviews source; it is not a new kernel run.',
    analogy: { text: 'A workshop can approach a design with ever finer adjustments. A completed design belongs to the workshop only if limits of its feasible designs remain feasible.', confidence: 78, breaks: 'The designs are Hilbert-space vectors, not physical objects; different operators can produce the same vacuum image.' },
    steps: [
      {label:'Keep the budget',text:'Collect BΩ for tube-local B with ‖B‖ ≤ K.'},
      {label:'Take the nearest limit',text:'Find the nearest vector after also admitting limits of feasible images.'},
      {label:'Ask for membership',text:'A feasible nearest image gives a minimizing operator; closure alone does not.'}
    ],
    sources: [
      {label:'Closedness ⇔ every target has a local minimizer',path:'PhysProof/Physics/QFT/FreeField/FreeScalarTubeErrorAttainment.lean'},
      {label:'Projection onto the closure of feasible images',path:'PhysProof/Physics/QFT/FreeField/FreeScalarTubeErrorProjection.lean'}
    ],
    svg: attainmentDesktop, svg_mobile: attainmentMobile,
    author:'Codex', recorded_at:'2026-11-03T01:05:17Z'
  },
  {
    id: 's1031-distance-can-outgrow-the-budget',
    session_ids: ['1031'],
    investigation_ids: ['codex-remote-box-error-floor-2026-11-02','codex-remote-box-growing-budget-2026-11-02'],
    title: 'A growing budget can still lose to distance',
    question: 'Can stronger remote operators overcome a fading correlation?',
    summary: 'For mass m > 0, fix a detector A in the reference box and a target D with c = ‖cov(A,D)‖ > 0. If the nonnegative budget obeys K(L) exp(−2πm(L−4)) → 0, then eventually every allowed B in the distant translated box has vacuum error at least δ = c/(2‖A‖) > 0. The budget can grow without bound and still meet this condition.',
    mechanism: 'Covariance splits into a distance-suppressed contribution and an error term: c ≤ ‖A‖K(L)exp(−2πm(L−4)) + ‖A‖error. Once the first term is below c/2, error must cover the rest.',
    why: 'The same distance threshold controls every feasible B, even when a new operator is chosen at each distance.',
    limitation: 'This is a positive floor, not error → 1. Operator norm is not energy. Critical-rate budgets fall outside this vanishing-cost test; approximation sufficiency remains unproved.',
    analogy: {text:'A larger megaphone can still lose to a faster-fading signal. The detector notices a mismatch that the remote source cannot hide within its allowed strength.',confidence:68,breaks:'This is a covariance bound in a massive quantum field, not sound transmission, signalling, or measured amplifier power.'},
    steps: [
      {label:'Detect the target',text:'Nonzero covariance supplies the fixed positive scale c.'},
      {label:'Compare growth with decay',text:'K₀ exp(α(L−4)) works with K₀ ≥ 0 and α < 2πm; positive K₀ and α give unbounded growth.'},
      {label:'Price a small error',text:'At L > 4, error ≤ δ requires ‖B‖ ≥ δ exp(2πm(L−4)); this does not construct B.'}
    ],
    sources:[
      {label:'Finite-distance norm cost and eventual error floor',path:'PhysProof/Physics/QFT/FreeField/FreeScalarRemoteBoxApproximationObstruction.lean'},
      {label:'Growing budgets and the critical-rate limitation',path:'PhysProof/Physics/QFT/FreeField/FreeScalarRemoteBoxGrowingBudget.lean'},
      {label:'Worker source review and scoped validation',path:'META/codex-remote-box-growing-budget-2026-11-02/README.md'}
    ],
    svg:remoteDesktop, svg_mobile:remoteMobile,
    author:'Codex', recorded_at:'2026-11-03T01:05:17Z'
  },
  {
    id:'s1031-the-complement-keeps-the-entropy',
    session_ids:['1031'],
    investigation_ids:['gemini-grid-isoperimetry-complement-phase-2026-11-02'],
    title:'The other side of the cut tells the same story',
    question:'Why can a large region inherit a bound from the holes it leaves?',
    summary:'For a normalized pure state on an open q-level grid, a region and its complement have equal entropy. If A meets every row and column, its complement contains no full row or column, so counting crossing edges b gives I(A:Aᶜ) = 2S(A) ≤ (log q / 2)b².',
    mechanism:'Apply 4|Aᶜ| ≤ b² to the complement, bound its entropy by |Aᶜ| log q, then use pure-state complement symmetry.',
    why:'Changing which side we count extends a geometric information bound to regions that meet every row and column.',
    limitation:'This is quadratic in boundary size, for every pure state. It uses no gap or ground-state hypothesis and does not establish the open linear area-law target.',
    analogy:{text:'A stencil and the holes it leaves describe the same cut. Sometimes counting the holes is easier than counting the material around them.',confidence:72,breaks:'The cut is a graph edge count; equal entropy comes from quantum purity, not from equal areas or connectedness of the stencil.'},
    steps:[
      {label:'Look at the complement',text:'Meeting every row and column prevents the complement from filling either.'},
      {label:'Count the crossing edges',text:'The complement has at most b²/4 sites.'},
      {label:'Transfer the information bound',text:'S(A)=S(Aᶜ), and complementary mutual information is 2S(A).'}
    ],
    sources:[
      {label:'Complement-cut mutual information and geometry (GridIsoperimetry.lean; Core.lean when sharded, with sections 45–48 in PerturbationStability.lean and 49–52 in AbsorptionAndTests.lean)',path:'PhysProof/Targets/GridIsoperimetry.lean'},
      {label:'Pure-state complement entropy equality',path:'PhysProof/Physics/Quantum/GridComplementEntropy.lean'},
      {label:'The separate, still-open linear area-law target',path:'PhysProof/Targets/GridAreaLaw.lean'}
    ],
    svg:gridDesktop, svg_mobile:gridMobile,
    author:'Codex', recorded_at:'2026-11-03T01:05:17Z'
  }
];

// JSON serialization prevents editorial text from becoming executable markup.
// Escape HTML-significant bytes because this fragment is embedded in a script.
export const RESEARCH_EXPLAINERS_JS = String.raw`var PP_RESEARCH_EXPLAINERS = ${JSON.stringify(explainers).replace(/</g,'\\u003c').replace(/>/g,'\\u003e').replace(/&/g,'\\u0026')};`;
