export const RESULTS_CSS = String.raw`
.result-library{margin:0;background:var(--bg);color:var(--text);font-family:var(--font-ui);font-size:16px;line-height:1.65}
.result-library *{box-sizing:border-box}
.result-library a{color:var(--cyan);text-underline-offset:3px}
.result-library button,.result-library input,.result-library select{font:inherit}
.result-library button,.result-library select,.result-library input{min-height:44px;border:1px solid var(--border2);border-radius:5px;background:var(--bg1);color:var(--text);padding:8px 12px}
.result-library button{cursor:pointer;font-weight:600}
.result-library button:hover{border-color:var(--cyan);background:var(--bg2)}
.result-library :focus-visible{outline:3px solid var(--cyan);outline-offset:4px}
.result-library h1,.result-library h2,.result-library h3{color:var(--heading-color);line-height:1.15;text-wrap:balance}
.result-library h1,.result-library h2{font-family:var(--font-reading);font-weight:500}
.result-library h1{font-size:clamp(36px,5.1vw,68px);max-width:900px;margin:12px 0 22px;letter-spacing:-.025em}
.result-library h2{font-size:31px;margin:0 0 20px}
.result-library h3{font-size:19px;line-height:1.4}
.result-library p{margin:0 0 18px}
.result-library code{font-family:var(--font-mono);font-size:.84em;overflow-wrap:anywhere}
.result-library [hidden]{display:none!important}
.result-index,.result-detail{max-width:1180px;margin:0 auto;padding:38px 32px 80px}
.result-intro{padding:28px 0 38px;border-bottom:1px solid var(--border2);margin-bottom:30px}
.result-eyebrow{font-size:12px;font-weight:650;letter-spacing:.12em;text-transform:uppercase;color:var(--cyan);margin-bottom:12px!important}
.result-deck{font-size:22px;line-height:1.5;max-width:750px}
.result-intro-note,.result-byline{font-size:14px;color:var(--text2)}
.result-filters{display:grid;grid-template-columns:minmax(0,1fr) 220px auto auto;align-items:end;gap:16px}
.result-filters label{display:grid;gap:5px;font-size:13px;color:var(--text2)}
.result-filters input,.result-filters select{width:100%;min-width:0}
.result-reset{min-height:44px;display:flex;align-items:center;padding:0 4px}
.result-count{margin:18px 0!important;font-size:13px;color:var(--text2)}
.result-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:20px}
.result-card{border:1px solid var(--border);background:var(--bg1);border-radius:8px;padding:26px;display:flex;flex-direction:column;min-width:0}
.result-card-meta{display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;font-size:11px;color:var(--text2);margin-bottom:25px;text-transform:uppercase;letter-spacing:.06em}
.result-card h2{font-size:28px;line-height:1.16;margin:0 0 18px}
.result-card h2 a{color:var(--heading-color);text-decoration:none}
.result-card h2 a:hover{text-decoration:underline;text-decoration-thickness:1px}
.result-card>p{font-size:16px;color:var(--text2);line-height:1.6}
.result-featured{grid-column:span 2;background:var(--bg2);border-color:var(--border2)}
.result-featured h2{font-size:39px;max-width:600px}
.result-featured>p{max-width:600px}
.result-card-foot{display:flex;justify-content:space-between;align-items:center;gap:14px;flex-wrap:wrap;padding-top:22px;margin-top:auto;font-size:12px}
.result-card-foot>a{min-height:44px;display:inline-flex;align-items:center;font-weight:600;font-size:14px}
.result-card-foot>span{color:var(--text2)}
.result-preview{display:flex;align-items:center;gap:22px;margin:10px 0 12px;font-size:15px;color:var(--text2)}
.result-glyph{width:76px;height:76px;margin:0 0 16px;padding:8px;border:1px solid var(--border);border-radius:8px;background:var(--bg2);color:var(--cyan);display:flex;align-items:center;justify-content:center}
.result-glyph svg,.result-detail-glyph svg{width:100%;height:100%;display:block}
.result-title-row{display:flex;align-items:flex-start;justify-content:space-between;gap:24px;flex-wrap:wrap}
.result-detail-glyph{width:92px;height:92px;padding:10px;border:1px solid var(--border2);border-radius:10px;background:var(--bg1);color:var(--cyan);flex-shrink:0}
.result-scale-bar{display:inline-flex;align-items:center;gap:4px;padding:3px 4px;margin:0 0 22px;border:1px solid var(--border);border-radius:999px;background:var(--bg1);font:600 12px/1.2 var(--font-ui);flex-wrap:wrap}
.result-scale-bar a{color:var(--text2);text-decoration:none;padding:5px 10px;border-radius:999px;min-height:32px;display:inline-flex;align-items:center}
.result-scale-bar a:hover{color:var(--heading-color);background:var(--bg2)}
.result-scale-bar a.is-active{color:var(--cyan);background:var(--bg2);font-weight:700}
.pp-sat-mast ~ main .result-scale-bar{display:none}
.result-mini-grid{display:grid;grid-template-columns:repeat(3,15px);gap:7px;transform:rotate(-8deg);padding:6px}
.result-mini-grid span{width:15px;height:15px;border:1px solid var(--border3);border-radius:3px}
.result-mini-grid .active{background:var(--cyan);border-color:var(--cyan)}
.result-empty{padding:32px;border:1px dashed var(--border2)}
.result-reading-note{margin-top:44px;border-top:1px solid var(--border2);padding-top:32px;max-width:800px}
.result-reading-note h2{font-size:28px}
.result-reading-note p{color:var(--text2)}
.result-breadcrumb{font-size:14px;margin-bottom:35px;display:flex;gap:10px;flex-wrap:wrap}
.result-breadcrumb a{min-height:32px}
.result-title{padding-bottom:32px;border-bottom:1px solid var(--border2);margin-bottom:45px}
.result-layout{display:grid;grid-template-columns:200px minmax(0,1fr);gap:62px;align-items:start}
.result-contents{position:sticky;top:20px;font-size:14px;line-height:1.4}
.result-contents nav{display:grid;gap:4px;border-left:1px solid var(--border2);padding-left:20px}
.result-contents nav>p{font-weight:650;margin:0 0 12px}
.result-contents nav>a{padding:9px 0;text-decoration:none;min-height:38px;color:var(--text2)}
.result-contents nav>a:hover{color:var(--cyan)}
.result-revision{margin:28px 0 0 20px!important;color:var(--text2);font-size:12px;line-height:1.9}
.result-reading{min-width:0;max-width:800px;font-size:19px;line-height:1.7}
.result-reading>section{padding-bottom:34px;margin-bottom:34px;border-bottom:1px solid var(--border);scroll-margin-top:24px}
.result-reading ul{padding-left:1.2em;margin:0 0 24px}
.result-reading li{padding-left:4px;margin:0 0 12px}
.result-evidence-label{font:600 12px/1.5 var(--font-ui);text-transform:uppercase;letter-spacing:.08em;color:var(--text2)}
.result-analogy{border-left:3px solid var(--cyan);padding:20px 24px;background:var(--bg1);margin-bottom:40px}
.result-library details{font-size:15px;line-height:1.6}
.result-library summary{cursor:pointer;min-height:44px;padding:10px 0;color:var(--cyan)}
.result-library details[open]>summary{margin-bottom:12px}
.result-analogy>p{margin-bottom:10px}
.result-declaration{margin:26px 0;border:1px solid var(--border);border-radius:6px;padding:20px;background:var(--bg1);min-width:0}
.result-declaration h3{text-wrap:wrap;overflow-wrap:anywhere;margin:8px 0 16px}
.result-declaration .result-evidence-label{margin-bottom:8px}
.result-declaration pre{white-space:pre-wrap;overflow-wrap:anywhere;background:var(--bg2);padding:16px;border-radius:4px;font-size:14px;line-height:1.65}
.result-declaration pre code{font-size:1em}
.result-source-links{display:flex;gap:8px 22px;flex-wrap:wrap;font-size:14px}
.result-source-links a{min-height:44px;display:inline-flex;align-items:center}
.result-locator,.result-small{font-size:14px!important;line-height:1.6;color:var(--text2)}
.result-locator{margin:12px 0 0!important}
.result-snapshot{margin-top:28px}
.result-snapshot button{margin-bottom:16px}
.result-source-changed{color:var(--amber)}
.result-source-unavailable{color:var(--text2)}
.result-next{display:grid;grid-template-columns:1fr 1fr;gap:30px;font-size:20px;line-height:1.4}
.result-next a{padding:20px 0;text-decoration:none}
.result-next small{display:block;font:12px/1.5 var(--font-ui);color:var(--text2);margin-bottom:12px}
.result-footer{max-width:1116px;margin:0 auto;padding:26px 0;border-top:1px solid var(--border2);display:flex;gap:24px;align-items:center;flex-wrap:wrap;font-size:13px;color:var(--text2)}
.result-footer span{margin-right:auto}
.result-footer a{min-height:44px;display:inline-flex;align-items:center}
.result-skip{position:absolute;left:16px;top:-100px;padding:12px;background:var(--bg1);z-index:9999}
.result-skip:focus{top:12px}
.result-xray-btn{margin-left:auto;min-height:34px!important;padding:5px 12px!important;border-radius:999px!important;font-size:12px!important;letter-spacing:.04em;background:var(--bg1);color:var(--text2)}
.result-xray-btn[aria-pressed="true"]{border-color:var(--cyan)!important;color:var(--cyan)!important;background:var(--bg2)!important;box-shadow:0 0 0 1px rgba(56,189,248,.28)}
.result-honesty-prism{margin:0 0 34px;padding:20px 22px;border:1px solid var(--border);border-radius:8px;background:var(--bg1);transition:border-color .16s,box-shadow .16s}
body.epistemic-xray .result-honesty-prism{border-color:var(--cyan);box-shadow:0 0 0 2px rgba(56,189,248,.22),0 12px 28px rgba(0,0,0,.18)}
.prism-head{display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap;margin-bottom:14px}
.prism-head h2{font-size:24px;margin:0}
.prism-hint{font-size:12px;color:var(--text2)}
.prism-grid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px}
.prism-axis-chip{display:flex;flex-direction:column;align-items:flex-start;gap:4px;text-align:left;padding:10px 12px!important;min-height:58px!important;background:var(--bg2)!important;border:1px solid var(--border2)!important;border-radius:6px!important}
.prism-axis-chip.is-active,body.epistemic-xray .prism-axis-chip{border-color:var(--cyan)!important}
.prism-axis-k{font-size:11px;text-transform:uppercase;letter-spacing:.08em;color:var(--cyan)}
.prism-axis-v{font-size:13px;color:var(--heading-color);line-height:1.3}
.prism-tooltip{margin:12px 0 0!important;padding:10px 12px;border-radius:6px;background:var(--bg2);font-size:13px;line-height:1.5;color:var(--text2)}
.result-dkl-strip,.result-cardiogram{margin:0 0 34px;padding:18px 20px;border:1px solid var(--border);border-radius:8px;background:var(--bg1)}
.dkl-head,.cg-head{display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap;margin-bottom:10px}
.dkl-head h3,.cg-head h3{margin:4px 0 0;font-size:18px}
.dkl-lab-link{font-size:13px;font-weight:600;min-height:34px;display:inline-flex;align-items:center}
.dkl-svg,.cg-svg{display:block;width:100%;height:auto;margin:6px 0}
.dkl-legend{display:flex;gap:18px;flex-wrap:wrap;font-size:12px;color:var(--text2)}
.dkl-legend span{display:inline-flex;align-items:center;gap:6px}
.dkl-dot-d,.dkl-dot-a{width:10px;height:10px;border-radius:50%;display:inline-block}
.dkl-dot-d{background:#38bdf8}
.dkl-dot-a{background:#f59e0b}
.cg-step-pill{font-size:12px;font-family:var(--font-mono);padding:3px 9px;border-radius:999px;border:1px solid var(--border2);color:var(--cyan)}
.cg-node{fill:var(--bg1);stroke:var(--cyan);stroke-width:2;cursor:pointer}
.cg-node.is-pivot{stroke:var(--amber)}
.cg-node.is-active{fill:var(--cyan);r:6px}
.cardiogram-range{width:100%;min-height:32px!important;padding:0!important;border:0!important;background:transparent!important;accent-color:var(--cyan)}
.cardiogram-readout{margin-top:8px;padding:10px 12px;border-radius:6px;background:var(--bg2);font-size:13px;line-height:1.5}
.result-equation-pinbar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:0 0 18px}
.result-equation-pinbar>span{font-size:12px;color:var(--text2);font-weight:600;text-transform:uppercase;letter-spacing:.06em}
.lean-term-chip{display:inline-flex;align-items:center;gap:8px;min-height:36px!important;padding:5px 10px!important;border-radius:999px!important;font-size:12px!important;background:var(--bg2)!important}
.lean-term-chip span{color:var(--text2);font-weight:400;font-size:11px}
[data-lean-decl].is-lean-pinned{border-color:var(--cyan)!important;box-shadow:0 0 0 2px rgba(56,189,248,.28);background:var(--bg2)}
@media(max-width:799px){.prism-grid{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:1023px){.result-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.result-featured{grid-column:span 2}.result-layout{grid-template-columns:1fr;gap:30px}.result-contents{position:static}.result-contents nav{display:flex;gap:8px 20px;flex-wrap:wrap;padding-left:0;border:0}.result-contents nav>p{width:100%}.result-contents nav>a{min-height:44px;padding:10px 0}.result-revision{margin-left:0!important}.result-title{margin-bottom:28px}.result-footer{margin:0 32px}}
@media(max-width:599px){.result-index,.result-detail{padding:24px 20px 50px}.result-intro{padding-top:12px}.result-library h1{font-size:40px}.result-deck{font-size:20px}.result-grid{grid-template-columns:1fr}.result-featured{grid-column:auto}.result-featured h2{font-size:32px}.result-card{padding:23px}.result-filters{grid-template-columns:minmax(0,1fr) auto}.result-filters>label:first-child{grid-column:1/-1}.result-filters>label:nth-child(2){grid-column:1/-1}.result-reset{justify-self:end}.result-reading{font-size:18px}.result-library h2{font-size:29px}.result-declaration{padding:16px}.result-analogy{padding:18px}.result-next{grid-template-columns:1fr;gap:0}.result-footer{margin:0 20px;gap:14px}.result-footer span{width:100%;order:2}.result-contents nav{gap:2px 18px}}
@media print{.result-contents,.result-filters,.result-footer,.result-next,#result-check-source{display:none}.result-layout{display:block}.result-library{background:white;color:black}.result-detail{padding:0}.result-reading{max-width:none}}
`;
