// Paper rendering CSS — theorem environments, Latin Modern font, open problems
// Used by the paper modal for PhD-level mathematical document rendering

export const PAPER_CSS = `
.paper-body {
  font-family: 'Latin Modern Roman', Georgia, 'Times New Roman', serif;
  font-size: 14px;
  line-height: 1.8;
  white-space: normal;
  color: var(--text);
  counter-reset: thm-counter;
}
.paper-body h2 { font-size: 18px; margin: 24px 0 8px; color: var(--heading-color); }
.paper-body h3 { font-size: 15px; margin: 18px 0 6px; color: var(--heading-color); }
.paper-body p { margin: 8px 0; }
.paper-body code, .paper-body pre {
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  font-size: 12px;
}
.paper-body .katex-display { overflow-x: auto; padding: 4px 0; }

.thm-env {
  counter-increment: thm-counter;
  margin: 16px 0;
  padding: 12px 16px;
  border-left: 3px solid var(--border3);
  background: color-mix(in srgb, var(--bg2) 50%, transparent);
}
.thm-theorem, .thm-lemma, .thm-proposition, .thm-corollary { font-style: italic; }
.thm-theorem::before { content: "Theorem " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }
.thm-lemma::before { content: "Lemma " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }
.thm-proposition::before { content: "Proposition " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }
.thm-corollary::before { content: "Corollary " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }
.thm-definition::before { content: "Definition " counter(thm-counter) ". "; font-weight: bold; }
.thm-example::before { content: "Example " counter(thm-counter) ". "; font-weight: bold; }
.thm-remark::before { content: "Remark " counter(thm-counter) ". "; font-style: italic; }

.thm-proof { margin: 16px 0; padding: 12px 16px; }
.thm-proof::before { content: "Proof. "; font-style: italic; }
.thm-proof::after { content: "\\25A0"; float: right; color: var(--text3); }

/* Collapsible proofs */
details.proof-collapsible { margin: 16px 0; }
details.proof-collapsible summary {
  cursor: pointer;
  font-style: italic;
  color: var(--text);
  padding: 8px 16px;
  list-style: none;
  user-select: none;
}
details.proof-collapsible summary::before { content: "\\25B6  Proof. "; font-style: italic; }
details.proof-collapsible[open] summary::before { content: "\\25BC  Proof. "; }
details.proof-collapsible summary::-webkit-details-marker { display: none; }
details.proof-collapsible .proof-content { padding: 8px 16px; }
details.proof-collapsible .proof-content::after { content: "\\25A0"; float: right; color: var(--text3); }

/* Cross-reference links to other papers */
a.paper-xref {
  color: var(--amber);
  text-decoration: none;
  border-bottom: 1px dotted var(--amber);
  cursor: pointer;
}
a.paper-xref:hover { color: var(--text); border-bottom-color: var(--text); }
.see-also { margin: 24px 0 12px; padding: 12px 16px; border-top: 1px solid var(--border); }
.see-also-title { font-weight: 600; font-size: 13px; color: var(--text3); margin-bottom: 8px; }
.see-also a { display: inline-block; margin: 2px 8px 2px 0; font-size: 13px; }

.thm-open-problem {
  margin: 16px 0;
  padding: 12px 16px;
  border: 2px solid var(--amber);
  border-radius: 4px;
  background: color-mix(in srgb, var(--amber) 5%, transparent);
}
.thm-open-problem::before {
  content: "OPEN PROBLEM";
  display: block;
  font-weight: 700;
  font-size: 10px;
  letter-spacing: 0.08em;
  color: var(--amber);
  margin-bottom: 6px;
}
.difficulty-badge {
  float: right;
  font-size: 9px;
  padding: 2px 6px;
  border-radius: 3px;
  background: color-mix(in srgb, var(--red) 15%, transparent);
  color: var(--red);
}

#paper-modal .modal-content { max-width: 900px; position: relative; }

@media (max-width: 600px) {
  #paper-modal .modal-content {
    width: 100% !important;
    max-width: 100% !important;
    max-height: 100vh !important;
    height: 100%;
    border-radius: 0;
    border: none;
    padding: 12px 16px 60px;
    animation: none;
  }
  .paper-body {
    font-size: 13px;
    line-height: 1.7;
    white-space: normal;
  }
  .paper-body h2 { font-size: 16px; margin: 20px 0 6px; }
  .paper-body h3 { font-size: 14px; margin: 14px 0 4px; }
  .thm-env, .thm-proof, .thm-open-problem { padding: 10px 12px; }
  .thm-env { border-left-width: 2px; }
  .paper-body .katex-display { font-size: 0.88em; overflow-x: auto; -webkit-overflow-scrolling: touch; }
  .paper-body code, .paper-body pre { font-size: 11px; word-break: break-all; }
  .paper-body pre { overflow-x: auto; -webkit-overflow-scrolling: touch; }
  #paper-title { font-size: 15px !important; padding-right: 36px; }
  .difficulty-badge { float: none; display: inline-block; margin-top: 4px; }
  .see-also a { display: block; margin: 4px 0; }
}
`;
