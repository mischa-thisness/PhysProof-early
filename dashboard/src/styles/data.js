// Data view styles — Two-column card layout
export const DATA_CSS = `
/* Data view layout */
.data-view {
  max-width: 100%;
  margin: 0;
  padding: 20px 0 60px;
}
.data-view > .data-summary-grid {
  padding-left: 24px;
  padding-right: 24px;
}

/* Hero — two-column: title left, mass gap flow right */
.data-hero {
  display: flex;
  align-items: center;
  gap: 32px;
  padding: 32px 24px 24px;
  border-bottom: 1px solid var(--border);
  margin-bottom: 28px;
}
.data-hero-left {
  flex: 1;
  min-width: 0;
}
.data-hero-right {
  flex-shrink: 0;
}
.data-hero-flow-label {
  font-size: 11px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-muted);
  margin-bottom: 8px;
  text-align: center;
}
.data-hero-title {
  font-size: 28px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 8px;
  letter-spacing: -0.02em;
}
.data-hero-subtitle {
  font-size: 15px;
  color: var(--text-dim);
  margin: 0 0 12px;
  line-height: 1.5;
  max-width: 700px;
}
.data-hero-stats {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 10px;
  font-size: 15px;
  color: var(--text-dim);
}
.data-hero-stat strong {
  color: var(--heading-color);
  font-family: 'JetBrains Mono', monospace;
}
.data-hero-divider {
  color: var(--border);
}
.data-hero-metrics {
  display: flex;
  flex-wrap: wrap;
  gap: 6px 16px;
  margin-top: 14px;
}
.data-hero-metric {
  font-size: 13px;
  color: var(--text-dim);
}
.data-hero-metric strong {
  color: var(--green);
  font-family: 'JetBrains Mono', monospace;
  font-weight: 700;
}
@media (max-width: 900px) {
  .data-hero {
    flex-direction: column;
    text-align: center;
  }
  .data-hero-left { text-align: center; }
  .data-hero-metrics { justify-content: center; }
}

/* Summary cards */
.data-summary-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 12px;
  margin-bottom: 28px;
}
.data-summary-card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 16px;
  text-align: center;
}
.data-card-count {
  font-size: 32px;
  font-weight: 700;
  line-height: 1;
  margin-bottom: 4px;
}
.data-card-of {
  font-size: 16px;
  font-weight: 400;
  color: var(--text-muted);
}
.data-card-label {
  font-size: 13px;
  font-weight: 600;
  color: var(--heading-color);
  margin-bottom: 4px;
}
.data-card-desc {
  font-size: 11px;
  color: var(--text-muted);
  line-height: 1.3;
}

/* ============================================
   Two-Column Grid
   ============================================ */

.data-two-col {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
  padding: 0 24px;
}

/* Generic card wrapper — unified base for all sections */
.data-card {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 16px;
  min-width: 0;
  overflow: hidden;
}
.data-card-full {
  grid-column: 1 / -1;
}

/* Section bands — subtle background tint + padding */
.data-section-band {
  border-radius: 16px;
  padding: 20px;
}
.data-section-claims {
  background: color-mix(in srgb, var(--cyan) 3%, transparent);
}
.data-section-pipeline {
  background: color-mix(in srgb, var(--amber) 3%, transparent);
}
.data-section-datasets {
  background: color-mix(in srgb, var(--purple) 3%, transparent);
}

/* Section headers */
.data-section-header {
  margin-bottom: 14px;
}
.data-section-header .data-section-title {
  font-size: 20px;
  margin-bottom: 4px;
}
.data-section-header .data-section-desc {
  margin-bottom: 0;
}

/* Color-coded card TOP borders by section */
.claim-rich-card {
  border-top: 3px solid var(--cyan);
  border-left: none;
}
.data-card-validation {
  border-top: 3px solid var(--green);
  border-left: none;
}
.data-card-pipeline {
  border-top: 3px solid var(--amber);
  border-left: none;
}
.data-card-pipeline .pipeline-card {
  border-top: 2px solid color-mix(in srgb, var(--amber) 40%, var(--border));
}
.data-card-dataset {
  border-top: 3px solid var(--purple);
  border-left: none;
}

@media (max-width: 900px) {
  .data-section-band {
    padding: 14px;
    border-radius: 12px;
  }
}
/* Stack multiple cards vertically in one grid cell */
.data-card-stack {
  display: flex;
  flex-direction: column;
  gap: 16px;
}
.data-card-title {
  font-size: 15px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 6px;
}
.data-card-desc {
  font-size: 12px;
  color: var(--text-dim);
  line-height: 1.5;
  margin: 0 0 12px;
}

@media (max-width: 900px) {
  .data-two-col {
    grid-template-columns: 1fr;
    padding: 0 16px;
  }
  .data-card-full {
    grid-column: 1;
  }
}

/* Claims — three-column sub-grid */
.data-claims-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
}
@media (max-width: 1100px) {
  .data-claims-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 600px) {
  .data-claims-grid { grid-template-columns: 1fr; }
}

/* ============================================
   Rich Claim Cards
   ============================================ */

.claim-rich-card {
  display: flex;
  flex-direction: column;
  gap: 0;
  padding: 0;
}
.claim-rich-header {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  padding: 16px 16px 10px;
}
.claim-rich-icon {
  flex-shrink: 0;
  line-height: 1;
  width: 32px;
  height: 32px;
}
.claim-icon-svg {
  width: 32px;
  height: 32px;
  display: block;
}
.claim-rich-header-text {
  flex: 1;
  min-width: 0;
}
.claim-rich-title {
  font-size: 15px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 3px;
  line-height: 1.2;
}
.claim-rich-statement {
  font-size: 11px;
  color: var(--text-dim);
  line-height: 1.4;
  font-style: italic;
  margin: 0;
}

.claim-rich-story {
  padding: 0 16px 10px;
}
.claim-rich-desc {
  font-size: 12px;
  color: var(--text);
  line-height: 1.55;
  margin: 0;
}

/* Proof expand */
.claim-proof-expand {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 8px 12px;
  margin: 0 16px 10px;
  cursor: pointer;
}
.claim-proof-expand summary {
  font-size: 13px;
  color: var(--cyan);
  font-weight: 600;
}
.claim-rich-proof-plain {
  font-size: 12px;
  color: var(--text-dim);
  line-height: 1.5;
  margin: 8px 0;
}
.claim-rich-lean-code {
  font-family: 'JetBrains Mono', monospace;
  font-size: 11px;
  background: var(--bg1);
  padding: 10px;
  border-radius: 6px;
  overflow-x: auto;
  white-space: pre;
  color: var(--text-dim);
  margin: 4px 0 0;
}

/* Progress section */
.claim-rich-progress {
  padding: 10px 16px;
  border-top: 1px solid var(--border);
}
.claim-rich-pct-row {
  display: flex;
  align-items: baseline;
  gap: 8px;
  margin-bottom: 6px;
}
.claim-rich-pct {
  font-size: 20px;
  font-weight: 700;
  color: var(--green);
  font-family: 'JetBrains Mono', monospace;
  line-height: 1;
}
.claim-rich-pct-label {
  font-size: 12px;
  color: var(--text-muted);
}
.claim-rich-phase {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 3px 0;
}
.claim-rich-phase-label {
  min-width: 110px;
  font-size: 11px;
  color: var(--text);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.claim-rich-phase-num {
  min-width: 40px;
  text-align: right;
  font-size: 10px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-dim);
  flex-shrink: 0;
}

/* Evidence section */
.claim-rich-evidence {
  padding: 10px 16px;
  border-top: 1px solid var(--border);
}
.claim-rich-evidence-label {
  font-size: 11px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-muted);
  margin-bottom: 8px;
}
.claim-rich-ev-row {
  display: flex;
  gap: 8px;
  padding: 6px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 40%, transparent);
}
.claim-rich-ev-row:last-child {
  border-bottom: none;
}
.claim-rich-ev-icon {
  font-size: 13px;
  flex-shrink: 0;
  width: 16px;
  text-align: center;
  margin-top: 1px;
}
.claim-rich-ev-icon.ev-proved { color: var(--green); }
.claim-rich-ev-icon.ev-validates { color: var(--cyan); }
.claim-rich-ev-icon.ev-supports { color: var(--amber); }
.claim-rich-ev-icon.ev-consistent { color: var(--text-dim); }
.claim-rich-ev-body {
  flex: 1;
  min-width: 0;
}
.claim-rich-ev-name {
  font-size: 12px;
  font-weight: 600;
  color: var(--heading-color);
  line-height: 1.3;
}
.claim-rich-ev-val {
  font-family: 'JetBrains Mono', monospace;
  font-size: 11px;
  color: var(--cyan);
  font-weight: 400;
}
.claim-rich-ev-detail {
  font-size: 11px;
  color: var(--text-dim);
  line-height: 1.4;
  margin-top: 2px;
}

/* Verdict */
.claim-rich-verdict {
  padding: 10px 16px;
  border-top: 1px solid var(--border);
  background: color-mix(in srgb, var(--green) 4%, transparent);
}
.claim-rich-verdict-text {
  font-size: 12px;
  font-weight: 600;
  color: var(--heading-color);
  line-height: 1.5;
}

/* What remains */
.claim-rich-remains {
  padding: 8px 16px;
  border-top: 1px solid var(--border);
  background: color-mix(in srgb, var(--amber) 3%, var(--bg2));
  font-size: 11px;
  line-height: 1.4;
}
.claim-rich-remains-label {
  font-weight: 700;
  color: var(--amber);
}
.claim-rich-remains-text {
  color: var(--text);
}

/* Card links footer — shared across claims + pipeline + datasets */
.claim-rich-links {
  display: flex;
  gap: 10px;
  padding: 8px 16px;
  border-top: 1px solid var(--border);
}
.claim-link {
  font-size: 12px;
  font-weight: 600;
  text-decoration: none;
  padding: 4px 12px;
  border-radius: 6px;
  transition: all 0.15s;
  font-family: 'JetBrains Mono', monospace;
}
.claim-link-paper {
  color: var(--amber);
  border: 1px solid color-mix(in srgb, var(--amber) 40%, transparent);
}
.claim-link-paper:hover {
  background: color-mix(in srgb, var(--amber) 10%, transparent);
  border-color: var(--amber);
}
.claim-link-source {
  color: var(--cyan);
  border: 1px solid color-mix(in srgb, var(--cyan) 40%, transparent);
}
.claim-link-source:hover {
  background: color-mix(in srgb, var(--cyan) 10%, transparent);
  border-color: var(--cyan);
}
.claim-link-disabled {
  opacity: 0.35;
  cursor: not-allowed;
  pointer-events: none;
  border-style: dashed;
}

/* Section nav in hero */
.data-section-nav {
  display: flex;
  gap: 8px;
  margin-top: 14px;
  flex-wrap: wrap;
}
.data-section-nav-link {
  font-size: 12px;
  font-weight: 600;
  font-family: 'JetBrains Mono', monospace;
  text-decoration: none;
  padding: 4px 14px;
  border-radius: 6px;
  border: 1px solid var(--border);
  color: var(--text2);
  transition: all 0.15s;
}
.data-section-nav-link:hover {
  background: color-mix(in srgb, var(--cyan) 8%, transparent);
  border-color: var(--cyan);
  color: var(--cyan);
}

/* Live validation links */
.live-validation-link {
  color: var(--cyan);
  text-decoration: none;
  font-family: 'JetBrains Mono', monospace;
}
.live-validation-link:hover {
  text-decoration: underline;
}

/* Contradiction trigger */
.contradiction-trigger {
  display: block;
  margin: 0;
  padding: 10px 20px;
  background: transparent;
  border: none;
  border-top: 1px solid var(--border);
  color: var(--red);
  cursor: pointer;
  font-size: 12px;
  font-family: inherit;
  text-align: left;
  width: 100%;
  transition: background 0.2s;
}
.contradiction-trigger:hover {
  background: color-mix(in srgb, var(--red) 6%, transparent);
}

/* ============================================
   Section titles (reused across cards)
   ============================================ */

.data-section-title {
  font-size: 18px;
  font-weight: 600;
  color: var(--heading-color);
  margin: 0 0 6px;
}
.data-section-desc {
  font-size: 13px;
  color: var(--text-dim);
  line-height: 1.5;
  margin: 0 0 16px;
}

/* ============================================
   Progress bars (shared)
   ============================================ */

.progress-bar-track {
  width: 100%;
  height: 10px;
  background: var(--bg2);
  border-radius: 5px;
  overflow: hidden;
  border: 1px solid var(--border);
}
.progress-bar-lg {
  height: 14px;
  border-radius: 7px;
}
.progress-bar-sm {
  height: 8px;
  border-radius: 4px;
  flex: 1;
}
.progress-bar-fill {
  height: 100%;
  background: linear-gradient(90deg, var(--green), color-mix(in srgb, var(--green) 70%, var(--cyan)));
  border-radius: inherit;
  transition: width 0.6s ease;
  min-width: 2px;
}
.progress-bar-complete {
  background: var(--green);
}

/* ============================================
   Dataset cards — three-column sub-grid
   ============================================ */

.data-dataset-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
}
@media (max-width: 1100px) {
  .data-dataset-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 600px) {
  .data-dataset-grid { grid-template-columns: 1fr; }
}

.data-dataset-card {
  display: flex;
  flex-direction: column;
  height: 100%;
}
.dataset-card-header {
  margin-bottom: 8px;
}
.dataset-card-title {
  font-size: 14px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 3px;
  line-height: 1.2;
}
.dataset-card-source {
  font-size: 10px;
  color: var(--text-muted);
  text-decoration: none;
}
.dataset-card-source:hover { text-decoration: underline; color: var(--cyan); }
.dataset-card-desc {
  font-size: 12px;
  color: var(--text-dim);
  line-height: 1.5;
  margin: 0 0 8px;
  padding-bottom: 8px;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
}
.dataset-card-entries {
  flex: 1;
}
.dataset-card-footer {
  display: flex;
  justify-content: space-between;
  padding-top: 8px;
  border-top: 1px solid var(--border);
  font-size: 10px;
  color: var(--text-muted);
  margin-top: 8px;
}

/* Individual data entries */
.data-entry {
  display: flex;
  align-items: baseline;
  gap: 6px;
  padding: 4px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
}
.data-entry:last-child {
  border-bottom: none;
}
.data-entry-left {
  flex: 1;
  min-width: 0;
}
.data-entry-name {
  font-size: 11px;
  font-weight: 600;
  color: var(--heading-color);
}
.data-entry-value {
  font-size: 10px;
  color: var(--text);
  font-family: 'JetBrains Mono', monospace;
}
.data-entry-symbol {
  color: var(--purple);
  font-weight: 600;
}
.data-entry-num {
  color: var(--text-bright);
}
.data-entry-unit {
  color: var(--text-muted);
  font-size: 9px;
}
.data-entry-center {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2px;
  flex-shrink: 0;
}
.data-entry-right { display: none; }
.data-entry-status {
  font-size: 11px;
  font-weight: 600;
  padding: 2px 10px;
  border-radius: 10px;
  white-space: nowrap;
}
.data-status-formalized .data-entry-status,
.data-entry-status.data-status-formalized {
  background: color-mix(in srgb, var(--green) 15%, transparent);
  color: var(--green);
}
.data-status-proved .data-entry-status,
.data-entry-status.data-status-proved {
  background: color-mix(in srgb, var(--purple) 15%, transparent);
  color: var(--purple);
}
.data-status-validated .data-entry-status,
.data-entry-status.data-status-validated {
  background: color-mix(in srgb, var(--cyan) 15%, transparent);
  color: var(--cyan);
}
.data-status-referenced .data-entry-status,
.data-entry-status.data-status-referenced {
  background: color-mix(in srgb, var(--amber) 15%, transparent);
  color: var(--amber);
}
.data-status-target .data-entry-status,
.data-entry-status.data-status-target {
  background: color-mix(in srgb, var(--red) 15%, transparent);
  color: var(--red);
}
.data-status-planned .data-entry-status,
.data-entry-status.data-status-planned {
  background: color-mix(in srgb, var(--text-muted) 12%, transparent);
  color: var(--text-muted);
}

.data-entry-ref {
  font-size: 11px;
  color: var(--cyan);
  text-decoration: none;
  font-family: 'JetBrains Mono', monospace;
}
.data-entry-ref:hover {
  text-decoration: underline;
}

.data-entry-right {
  min-width: 0;
}
.data-entry-note {
  font-size: 12px;
  color: var(--text-dim);
  line-height: 1.45;
}

/* ============================================
   Mass gap connection flow
   ============================================ */

.data-mass-gap-flow {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0;
  margin: 16px 0;
  flex-wrap: wrap;
}
.data-flow-step {
  background: var(--bg2);
  border: 1px solid var(--border2);
  border-radius: 10px;
  padding: 14px 20px;
  text-align: center;
  min-width: 140px;
}
.data-flow-label {
  font-size: 10px;
  font-weight: 600;
  color: var(--text-muted);
  text-transform: uppercase;
  letter-spacing: 0.06em;
  margin-bottom: 4px;
}
.data-flow-value {
  font-size: 20px;
  font-weight: 700;
  color: var(--heading-color);
  font-family: 'JetBrains Mono', monospace;
}
.data-flow-note {
  font-size: 10px;
  color: var(--text-dim);
  margin-top: 2px;
}
.data-flow-arrow {
  font-size: 24px;
  color: var(--text-muted);
  padding: 0 10px;
}
.data-mass-gap-explain {
  font-size: 13px;
  color: var(--text);
  line-height: 1.6;
  margin: 12px 0 0;
}

/* ============================================
   Live API refresh (inside card)
   ============================================ */

.data-api-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.data-api-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 8px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
}
.data-api-row:last-child { border-bottom: none; }
.data-api-name {
  font-size: 13px;
  font-weight: 600;
  color: var(--heading-color);
}
.data-api-desc {
  font-size: 11px;
  color: var(--text-dim);
}
.data-api-btn {
  display: inline-block;
  padding: 5px 14px;
  font-size: 11px;
  font-weight: 600;
  color: var(--cyan);
  background: transparent;
  border: 1px solid var(--cyan);
  border-radius: 6px;
  cursor: pointer;
  transition: all 0.15s;
  font-family: inherit;
  flex-shrink: 0;
  white-space: nowrap;
}
.data-api-btn:hover:not(:disabled) {
  background: color-mix(in srgb, var(--cyan) 12%, transparent);
}
.data-api-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}
.data-api-status {
  font-size: 11px;
  color: var(--text-muted);
  margin-top: 4px;
}

/* ============================================
   Methodology
   ============================================ */

.data-methodology p {
  font-size: 13px;
  color: var(--text-dim);
  line-height: 1.55;
  margin: 0 0 10px;
}
.data-methodology p:last-child { margin-bottom: 0; }
.data-methodology strong {
  color: var(--text);
}

/* ============================================
   Mass Gap Validation Pipeline
   ============================================ */

.pipeline-section {
  margin: 0;
}
.pipeline-section-header {
  margin-bottom: 12px;
}

.pipeline-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 14px;
}
.pipeline-arrow {
  display: none;
}
.pipeline-card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-width: 0;
}
.pipeline-card.pipeline-status-formalized {
  border-color: color-mix(in srgb, var(--green) 40%, var(--border));
}
.pipeline-card.pipeline-status-target {
  border-color: color-mix(in srgb, var(--red) 40%, var(--border));
  border-style: dashed;
}
.pipeline-card-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 10px 0;
}
.pipeline-card-num {
  font-size: 12px;
  font-weight: 700;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-muted);
  text-transform: uppercase;
  letter-spacing: 0.04em;
}
.pipeline-status-formalized .pipeline-card-num { color: var(--green); }
.pipeline-status-target .pipeline-card-num { color: var(--red); }
.pipeline-card-status {
  font-size: 9px;
  font-weight: 600;
  padding: 1px 8px;
  border-radius: 10px;
  white-space: nowrap;
}
.pipeline-card-title {
  font-size: 14px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0;
  padding: 2px 12px 2px;
  line-height: 1.2;
}
.pipeline-card-subtitle {
  font-size: 11px;
  color: var(--text-dim);
  font-style: italic;
  padding: 0 12px 6px;
  line-height: 1.4;
}

.pipeline-data {
  padding: 0 12px 8px;
}
.pipeline-datum {
  display: flex;
  justify-content: space-between;
  gap: 8px;
  padding: 3px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 40%, transparent);
}
.pipeline-datum:last-child { border-bottom: none; }
.pipeline-datum-label {
  font-size: 12px;
  color: var(--text);
  min-width: 0;
}
.pipeline-datum-value {
  font-size: 12px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-bright);
  flex-shrink: 0;
  text-align: right;
}
.pipeline-card-footer {
  padding: 8px 12px;
  border-top: 1px solid var(--border);
  margin-top: auto;
  display: flex;
  align-items: center;
  gap: 10px;
}
.pipeline-card-footer .data-entry-ref {
  font-size: 12px;
}
.pipeline-card-footer .claim-link-paper {
  font-size: 11px;
  padding: 2px 8px;
}

@media (max-width: 1100px) {
  .pipeline-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
@media (max-width: 500px) {
  .pipeline-grid {
    grid-template-columns: 1fr;
  }
}


.pipeline-detail-desc {
  font-size: 13px;
  color: var(--text);
  line-height: 1.55;
  padding: 8px 12px 10px;
  border-top: 1px solid var(--border);
}

.pipeline-detail-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 9px;
  margin: 0;
}
.pipeline-detail-table th {
  text-align: left;
  padding: 3px 6px;
  font-weight: 600;
  color: var(--heading-color);
  border-bottom: 1px solid var(--border);
  font-size: 8px;
  text-transform: uppercase;
  letter-spacing: 0.04em;
}
.pipeline-detail-table td {
  padding: 2px 6px;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 40%, transparent);
  vertical-align: top;
}
.pipeline-detail-table td:first-child {
  color: var(--text);
  min-width: 70px;
}
.pipeline-detail-table td:nth-child(2) {
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-bright);
  white-space: nowrap;
}
.pipeline-detail-table td:nth-child(3) {
  color: var(--text-dim);
  font-style: italic;
  font-size: 8px;
}
.pipeline-detail-table tr:last-child td {
  border-bottom: none;
}

.pipeline-detail-validation {
  font-size: 12px;
  color: var(--text);
  font-style: italic;
  line-height: 1.5;
  padding: 8px 12px;
  border-left: 3px solid var(--blue);
  margin: 6px 12px;
  background: color-mix(in srgb, var(--blue) 5%, transparent);
  border-radius: 0 4px 4px 0;
}

.pipeline-detail-sorry {
  font-size: 11px;
  font-weight: 600;
  padding: 4px 12px;
  margin: 6px 12px 8px;
  border-radius: 6px;
  text-align: center;
}
.pipeline-detail-sorry.sorry-badge-done {
  color: var(--green);
  background: color-mix(in srgb, var(--green) 10%, transparent);
  border: 1px solid color-mix(in srgb, var(--green) 30%, transparent);
}
.pipeline-detail-sorry.sorry-badge-partial {
  color: var(--yellow);
  background: color-mix(in srgb, var(--yellow) 10%, transparent);
  border: 1px solid color-mix(in srgb, var(--yellow) 30%, transparent);
}
.pipeline-detail-sorry.sorry-badge-open {
  color: var(--red);
  background: color-mix(in srgb, var(--red) 10%, transparent);
  border: 1px solid color-mix(in srgb, var(--red) 30%, transparent);
}

/* D3 flow animation SVG */
.massgap-flow-svg {
  width: 100%;
  max-height: 80px;
  margin-bottom: 10px;
}

@media (max-width: 500px) {
  .massgap-flow-svg text[font-size="8px"] { display: none; }
}

/* ============================================
   Live Validation Panel
   ============================================ */

.live-validation {
  margin: 0;
}

.live-validation-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 12px;
}

.live-validate-btn {
  font-size: 11px;
  padding: 4px 10px;
  border-radius: 4px;
  background: var(--bg2);
  border: 1px solid var(--border);
  color: var(--cyan);
  cursor: pointer;
  font-family: inherit;
  font-weight: 600;
  transition: all 0.15s;
  white-space: nowrap;
  flex-shrink: 0;
}
.live-validate-btn:hover:not(:disabled) {
  border-color: var(--cyan);
  background: color-mix(in srgb, var(--cyan) 8%, transparent);
}
.live-validate-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.live-validation-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 12px;
}
@media (max-width: 1100px) {
  .live-validation-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 600px) {
  .live-validation-grid { grid-template-columns: 1fr; }
}

.live-validation-bound {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 14px;
}

.live-validation-bound-header {
  display: flex;
  flex-direction: column;
  gap: 2px;
  margin-bottom: 4px;
}

.live-validation-bound-title {
  font-size: 13px;
  font-weight: 600;
  color: var(--heading-color);
}

.live-validation-bound-module {
  font-size: 10px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-muted);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  max-width: 100%;
}

.live-validation-bound-desc {
  font-size: 11px;
  color: var(--text-dim);
  margin-bottom: 10px;
  line-height: 1.4;
}

.live-validation-lean-badge {
  display: inline-block;
  font-size: 10px;
  padding: 2px 6px;
  border-radius: 4px;
  font-weight: 600;
  white-space: nowrap;
  vertical-align: middle;
  margin-left: 6px;
}
.live-validation-lean-badge.proved {
  background: color-mix(in srgb, var(--green) 15%, transparent);
  color: var(--green);
}
.live-validation-lean-badge.formalized {
  background: color-mix(in srgb, var(--purple) 15%, transparent);
  color: var(--purple);
}

.live-validation-row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 4px 8px;
  padding: 6px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 30%, transparent);
}
.live-validation-row:last-child {
  border-bottom: none;
}

.live-validation-detail-row {
  padding: 3px 0;
}

.live-validation-measurement {
  font-family: 'JetBrains Mono', monospace;
  font-size: 11px;
  color: var(--text);
  flex-shrink: 0;
}

.live-validation-bound-label {
  font-size: 10px;
  color: var(--text-muted);
  flex: 1;
  min-width: 0;
}

.live-validation-result {
  font-size: 10px;
  font-weight: 700;
  padding: 2px 6px;
  border-radius: 4px;
  flex-shrink: 0;
  white-space: nowrap;
}
.live-validation-result.pass {
  background: color-mix(in srgb, var(--green) 15%, transparent);
  color: var(--green);
}
.live-validation-result.fail {
  background: color-mix(in srgb, var(--red) 15%, transparent);
  color: var(--red);
}
.live-validation-result.formalized {
  background: color-mix(in srgb, rgba(128,128,128,1) 10%, transparent);
  color: var(--text-muted);
}

.live-validation-timestamp {
  font-size: 10px;
  color: var(--text-muted);
  margin-top: 10px;
  text-align: right;
}

.live-validation-loading {
  font-size: 12px;
  color: var(--text-muted);
  padding: 12px 0;
  text-align: center;
  font-style: italic;
}

.live-validation-no-bound {
  font-size: 11px;
  color: var(--text-muted);
  font-style: italic;
  padding: 6px 0;
}

@media (max-width: 768px) {
  .live-validation-row {
    flex-wrap: wrap;
    gap: 6px;
  }
  .live-validation-measurement {
    min-width: 120px;
    font-size: 11px;
  }
  .live-validation-header {
    flex-direction: column;
    gap: 6px;
  }
}

/* ============================================
   Contradiction Detector
   ============================================ */

.contradiction-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.92);
  z-index: 10000;
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 2rem;
  overflow-y: auto;
  animation: cascadeFadeIn 0.3s ease;
}
.contradiction-overlay-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;
  max-width: 800px;
  color: var(--text-primary);
  margin-bottom: 1rem;
}
.contradiction-overlay-close {
  background: none;
  border: none;
  color: var(--text-dim);
  font-size: 24px;
  cursor: pointer;
  padding: 8px;
  line-height: 1;
}
.contradiction-overlay-close:hover {
  color: var(--text-primary);
}
.cascade-slider-wrap {
  width: 100%;
  max-width: 600px;
  margin: 0 auto 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}
.cascade-slider {
  width: 100%;
  accent-color: var(--red);
  height: 6px;
  cursor: pointer;
}
.cascade-slider-labels {
  display: flex;
  justify-content: space-between;
  font-size: 11px;
  color: var(--text-dim);
}
.cascade-graph-container {
  width: 100%;
  max-width: 800px;
  min-height: 300px;
  position: relative;
}
.cascade-graph-container svg {
  width: 100%;
  max-height: 450px;
}
.cascade-impact {
  max-width: 600px;
  text-align: center;
  margin-top: 1.5rem;
  padding: 1.5rem;
  border: 1px solid var(--red);
  border-radius: 8px;
  background: rgba(239, 68, 68, 0.08);
  animation: cascadeFadeIn 0.5s ease;
}
.cascade-impact-text {
  font-size: 16px;
  line-height: 1.6;
  color: var(--text-primary);
}
@keyframes cascadeFadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}
@media (prefers-reduced-motion: reduce) {
  .contradiction-overlay,
  .cascade-impact {
    animation: none;
  }
}
@media (max-width: 600px) {
  .contradiction-overlay { padding: 1rem; }
  .cascade-graph-container { min-height: 200px; }
}

/* ============================================
   Historical Timeline
   ============================================ */

.timeline-container {
  width: 100%;
  min-height: 180px;
  overflow-x: auto;
}
.timeline-legend {
  display: flex;
  gap: 20px;
  justify-content: center;
  margin-top: 12px;
  flex-wrap: wrap;
}
.timeline-legend-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: var(--text-dim);
}
.timeline-legend-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  display: inline-block;
}
.timeline-marker {
  cursor: pointer;
  transition: r 0.2s;
}
.timeline-span-label {
  font-size: 11px;
  fill: var(--text-dim);
  text-anchor: middle;
}
.timeline-axis text {
  font-size: 12px;
  fill: var(--text-dim);
  font-family: JetBrains Mono, monospace;
}
.timeline-axis line,
.timeline-axis path {
  stroke: var(--border);
}
@media (prefers-reduced-motion: reduce) {
  .timeline-marker { transition: none; }
}
@media (max-width: 600px) {
  .timeline-container {
    min-height: 140px;
    -webkit-overflow-scrolling: touch;
  }
}

/* ============================================
   Mobile responsive
   ============================================ */

@media (max-width: 768px) {
  .data-view {
    padding: 16px 0 80px;
  }
  .data-hero-title {
    font-size: 22px;
  }
  .data-hero-stats {
    flex-wrap: wrap;
    gap: 8px;
    font-size: 13px;
  }
  .data-summary-grid {
    grid-template-columns: repeat(3, 1fr);
    padding-left: 16px;
    padding-right: 16px;
  }
  .data-flow-step {
    min-width: 110px;
    padding: 10px 14px;
  }
  .data-flow-value {
    font-size: 16px;
  }
  .data-flow-arrow {
    font-size: 18px;
    padding: 0 6px;
  }
}

@media (max-width: 480px) {
  .data-summary-grid {
    grid-template-columns: repeat(2, 1fr);
  }
  .data-mass-gap-flow {
    flex-direction: column;
  }
  .data-flow-arrow {
    transform: rotate(90deg);
    padding: 4px 0;
  }
}

/* --- Grounding badge on claim cards --- */
.claim-grounding-badge {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 6px 0;
  margin: 4px 0;
  font-size: 12px;
}
.claim-grounding-icon {
  font-size: 14px;
}
.claim-grounding-count {
  font-weight: 700;
  color: var(--green);
}
.claim-grounding-label {
  color: var(--text3);
  font-size: 11px;
}

/* --- Consolidated datasets inside claims --- */
.claim-datasets-expand {
  margin: 8px 0;
  border: 1px solid var(--border);
  border-radius: 6px;
  overflow: hidden;
}
.claim-datasets-expand > summary {
  padding: 8px 12px;
  font-size: 12px;
  font-weight: 600;
  color: var(--text2);
  cursor: pointer;
  background: var(--bg2);
  user-select: none;
}
.claim-datasets-expand > summary:hover {
  color: var(--text);
  background: var(--bg3);
}
.claim-datasets-inner {
  padding: 8px;
}
.claim-dataset-block {
  margin-bottom: 12px;
}
.claim-dataset-block:last-child {
  margin-bottom: 0;
}
.claim-dataset-header {
  display: flex;
  align-items: baseline;
  gap: 8px;
  margin-bottom: 6px;
  padding-bottom: 4px;
  border-bottom: 1px solid var(--border);
}
.claim-dataset-title {
  font-size: 11px;
  font-weight: 700;
  color: var(--text);
}
.claim-dataset-source {
  font-size: 10px;
  color: var(--text3);
  text-decoration: none;
}
.claim-dataset-source:hover {
  color: var(--cyan);
}

/* --- Show in graph link on data entries --- */
.data-entry-graph-link {
  font-size: 9px;
  color: var(--text3);
  text-decoration: none;
  padding: 1px 4px;
  border: 1px solid var(--border);
  border-radius: 3px;
  margin-left: 4px;
  cursor: pointer;
  transition: all 0.15s;
}
.data-entry-graph-link:hover {
  color: var(--cyan);
  border-color: var(--cyan);
  background: color-mix(in srgb, var(--cyan) 8%, transparent);
}

/* --- Show in graph link on claim cards --- */
.claim-link-graph {
  color: var(--text3) !important;
  border-color: var(--border) !important;
}
.claim-link-graph:hover {
  color: var(--cyan) !important;
  border-color: var(--cyan) !important;
}
`;
