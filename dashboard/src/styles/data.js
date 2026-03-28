// Data view styles — Experimental Physics Validation Suite
export const DATA_CSS = `
/* Data view layout */
.data-view {
  max-width: 100%;
  margin: 0;
  padding: 20px 0 60px;
}
.data-view > .data-summary-grid,
.data-view > .data-refresh-panel,
.data-view > .data-mass-gap-connection,
.data-view > .data-methodology {
  padding-left: 24px;
  padding-right: 24px;
}

/* Hero */
.data-hero {
  text-align: center;
  padding: 32px 24px 24px;
  border-bottom: 1px solid var(--border);
  margin-bottom: 28px;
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
  margin: 0;
  line-height: 1.5;
  max-width: 700px;
  margin: 0 auto;
}

/* Summary cards */
.data-summary-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 12px;
  margin-bottom: 32px;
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

/* Validation engine section */
.data-validation-engine {
  margin-bottom: 28px;
  padding-bottom: 24px;
  border-bottom: 1px solid var(--border);
}
.validation-header {
  padding: 0 24px;
  margin-bottom: 16px;
}
.dataset-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 12px;
  padding: 0 24px;
}
@media (max-width: 1200px) {
  .dataset-grid { grid-template-columns: repeat(3, 1fr); }
}
@media (max-width: 700px) {
  .dataset-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 480px) {
  .dataset-grid { grid-template-columns: 1fr; }
}
.data-dataset-card {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
.dataset-card-header {
  padding: 12px 14px 8px;
}
.dataset-card-title {
  font-size: 14px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 4px;
  line-height: 1.2;
}
.dataset-card-source {
  font-size: 10px;
  color: var(--text-muted);
  text-decoration: none;
}
.dataset-card-source:hover { text-decoration: underline; color: var(--cyan); }
.dataset-card-entries {
  padding: 0 14px;
  flex: 1;
}
.dataset-card-footer {
  display: flex;
  justify-content: space-between;
  padding: 8px 14px;
  border-top: 1px solid var(--border);
  font-size: 10px;
  color: var(--text-muted);
  margin-top: auto;
}
.data-section-title {
  font-size: 20px;
  font-weight: 600;
  color: var(--heading-color);
  margin: 0 0 6px;
}
.data-section-desc {
  font-size: 13px;
  color: var(--text-dim);
  line-height: 1.5;
  margin: 0 0 20px;
}

/* Individual data entries (compact for card layout) */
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

/* Live API refresh panel */
.data-refresh-panel {
  margin: 32px 0;
  padding: 20px 0 0;
  border-top: 1px solid var(--border);
}
.data-api-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
  gap: 12px;
}
.data-api-card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 16px;
}
.data-api-name {
  font-size: 15px;
  font-weight: 600;
  color: var(--heading-color);
  margin-bottom: 4px;
}
.data-api-desc {
  font-size: 12px;
  color: var(--text-dim);
  margin-bottom: 12px;
}
.data-api-btn {
  display: inline-block;
  padding: 6px 16px;
  font-size: 12px;
  font-weight: 600;
  color: var(--cyan);
  background: transparent;
  border: 1px solid var(--cyan);
  border-radius: 6px;
  cursor: pointer;
  transition: all 0.15s;
  font-family: inherit;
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
  margin-top: 8px;
}

/* Mass gap connection flow */
.data-mass-gap-connection {
  margin: 32px 0;
  padding: 20px 0 0;
  border-top: 1px solid var(--border);
}
.data-mass-gap-flow {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0;
  margin: 20px 0;
  flex-wrap: wrap;
}
.data-flow-step {
  background: var(--bg2);
  border: 1px solid var(--border2);
  border-radius: 10px;
  padding: 18px 24px;
  text-align: center;
  min-width: 160px;
}
.data-flow-label {
  font-size: 11px;
  font-weight: 600;
  color: var(--text-muted);
  text-transform: uppercase;
  letter-spacing: 0.06em;
  margin-bottom: 6px;
}
.data-flow-value {
  font-size: 22px;
  font-weight: 700;
  color: var(--heading-color);
  font-family: 'JetBrains Mono', monospace;
}
.data-flow-note {
  font-size: 11px;
  color: var(--text-dim);
  margin-top: 4px;
}
.data-flow-arrow {
  font-size: 28px;
  color: var(--text-muted);
  padding: 0 12px;
}
.data-mass-gap-explain {
  font-size: 14px;
  color: var(--text);
  line-height: 1.6;
  margin: 16px 0 0;
}

/* Methodology */
.data-methodology {
  margin: 32px 0 0;
  padding: 20px 0 0;
  border-top: 1px solid var(--border);
}
.data-methodology p {
  font-size: 13px;
  color: var(--text-dim);
  line-height: 1.55;
  margin: 0 0 12px;
}
.data-methodology strong {
  color: var(--text);
}

/* Mobile responsive */
@media (max-width: 768px) {
  .data-view {
    padding: 16px 12px 80px;
  }
  .data-hero-title {
    font-size: 22px;
  }
  .data-flow-step {
    min-width: 120px;
    padding: 12px 16px;
  }
  .data-flow-value {
    font-size: 18px;
  }
  .data-flow-arrow {
    font-size: 20px;
    padding: 0 6px;
  }
  .data-summary-grid {
    grid-template-columns: repeat(3, 1fr);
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

/* ============================================
   Claims, Proofs, and Evidence
   ============================================ */

.progress-section {
  margin-bottom: 28px;
  padding-bottom: 24px;
  border-bottom: 1px solid var(--border);
}
.progress-section-header {
  margin-bottom: 16px;
  padding: 0 24px;
}

/* Horizontal card container — fills viewport, scrolls when needed */
.claim-scroll {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
  padding: 0 24px 12px;
}

/* Claim cards — fill their grid cell */
.claim-card {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-width: 0;
}
.claim-header {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  padding: 14px 16px 10px;
}
.claim-icon {
  font-size: 22px;
  flex-shrink: 0;
  line-height: 1;
}
.claim-header-text {
  flex: 1;
  min-width: 0;
}
.claim-title {
  font-size: 15px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 3px;
  line-height: 1.2;
}
.claim-statement {
  font-size: 11px;
  color: var(--text-dim);
  line-height: 1.35;
  font-style: italic;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

/* Proof progress section */
.claim-proof-section {
  padding: 10px 16px 12px;
  border-top: 1px solid var(--border);
}
.claim-pct-row {
  display: flex;
  align-items: baseline;
  gap: 6px;
  margin-bottom: 6px;
}
.claim-pct {
  font-size: 22px;
  font-weight: 700;
  color: var(--green);
  font-family: 'JetBrains Mono', monospace;
  line-height: 1;
}
.claim-pct-label {
  font-size: 11px;
  color: var(--text-muted);
}
.claim-phase {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 2px 0;
}
.claim-phase-label {
  min-width: 100px;
  font-size: 10px;
  color: var(--text);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.claim-phase-num {
  min-width: 32px;
  text-align: right;
  font-size: 10px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-dim);
  flex-shrink: 0;
}

/* Evidence section */
.claim-evidence-section {
  padding: 10px 16px 12px;
  border-top: 1px solid var(--border);
  flex: 1;
}
.claim-evidence-summary {
  display: flex;
  flex-wrap: wrap;
  gap: 4px;
  margin-bottom: 8px;
}
.claim-ev-badge {
  font-size: 10px;
  font-weight: 600;
  padding: 1px 8px;
  border-radius: 10px;
  white-space: nowrap;
}
.claim-ev-proved {
  background: color-mix(in srgb, var(--green) 15%, transparent);
  color: var(--green);
}
.claim-ev-validates {
  background: color-mix(in srgb, var(--cyan) 15%, transparent);
  color: var(--cyan);
}
.claim-ev-supports {
  background: color-mix(in srgb, var(--purple) 15%, transparent);
  color: var(--purple);
}
.claim-ev-consistent {
  background: color-mix(in srgb, var(--amber) 15%, transparent);
  color: var(--amber);
}
.claim-ev-row {
  padding: 5px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
}
.claim-ev-row:last-child {
  border-bottom: none;
}
.claim-ev-top {
  display: flex;
  align-items: center;
  gap: 6px;
}
.claim-ev-icon {
  font-size: 12px;
  flex-shrink: 0;
  width: 16px;
  text-align: center;
}
.claim-ev-name {
  font-size: 11px;
  font-weight: 600;
  color: var(--heading-color);
  flex: 1;
  min-width: 0;
}
.claim-ev-value {
  font-size: 10px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-bright);
  padding-left: 22px;
  margin-top: 1px;
}
.claim-ev-source {
  font-size: 9px;
  color: var(--text-muted);
  padding-left: 22px;
  margin-top: 1px;
}

/* What remains footer */
.claim-remains {
  padding: 10px 16px;
  border-top: 1px solid var(--border);
  background: color-mix(in srgb, var(--amber) 3%, var(--bg2));
  font-size: 11px;
  line-height: 1.4;
  margin-top: auto;
}
.claim-remains-label {
  font-weight: 700;
  color: var(--amber);
}
.claim-remains-text {
  color: var(--text);
}

/* Claim card responsive */
@media (max-width: 1200px) {
  .claim-scroll {
    grid-template-columns: repeat(2, 1fr);
  }
}
@media (max-width: 600px) {
  .claim-scroll {
    grid-template-columns: 1fr;
  }
  .claim-title {
    font-size: 14px;
  }
}

/* Overall bar */
.progress-overall {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 8px;
}
.progress-overall .progress-bar-track {
  flex: 1;
}
.progress-overall-label {
  font-size: 14px;
  font-weight: 600;
  color: var(--heading-color);
}
.progress-overall-pct {
  font-size: 22px;
  font-weight: 700;
  color: var(--green);
  font-family: 'JetBrains Mono', monospace;
}

/* Progress bars */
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

/* Target sections */
.progress-target {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 18px;
  margin-bottom: 16px;
}
.progress-target-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 6px;
}
.progress-target-icon {
  font-size: 28px;
  flex-shrink: 0;
}
.progress-target-info {
  flex: 1;
  min-width: 0;
}
.progress-target-title {
  font-size: 18px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0;
  line-height: 1.2;
}
.progress-target-subtitle {
  font-size: 12px;
  color: var(--text-dim);
}
.progress-target-pct {
  font-size: 28px;
  font-weight: 700;
  color: var(--green);
  font-family: 'JetBrains Mono', monospace;
  flex-shrink: 0;
}
.progress-target-desc {
  font-size: 13px;
  color: var(--text-dim);
  margin: 0 0 12px;
  line-height: 1.4;
}
.progress-target-stats {
  display: flex;
  gap: 16px;
  margin-top: 8px;
  font-size: 12px;
}
.progress-stat-done {
  color: var(--green);
  font-weight: 600;
}
.progress-stat-open {
  color: var(--amber);
  font-weight: 600;
}
.progress-stat-total {
  color: var(--text-muted);
}
.progress-stat-remaining {
  color: var(--amber);
  font-size: 11px;
}

/* Phase breakdown rows */
.progress-phases {
  margin-top: 14px;
  border-top: 1px solid var(--border);
  padding-top: 12px;
}
.progress-phase-row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 4px 0;
}
.progress-phase-label {
  min-width: 140px;
  font-size: 12px;
  color: var(--text);
  display: flex;
  align-items: center;
  gap: 6px;
}
.progress-phase-check {
  color: var(--green);
  font-weight: 700;
  font-size: 14px;
}
.progress-phase-bar-wrap {
  flex: 1;
  display: flex;
  align-items: center;
}
.progress-phase-nums {
  min-width: 100px;
  text-align: right;
  font-size: 12px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-dim);
}
.progress-phase-sep {
  color: var(--text-muted);
  margin: 0 2px;
}

/* Critical path blockers */
.progress-blockers {
  margin-top: 20px;
  background: color-mix(in srgb, var(--red) 3%, var(--bg1));
  border: 1px solid color-mix(in srgb, var(--red) 20%, var(--border));
  border-radius: 8px;
  padding: 16px;
}
.progress-blockers-title {
  font-size: 15px;
  font-weight: 600;
  color: var(--heading-color);
  margin: 0 0 4px;
}
.progress-blockers-desc {
  font-size: 12px;
  color: var(--text-dim);
  margin: 0 0 12px;
}
.progress-blocker-list {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.progress-blocker-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 6px 10px;
  background: var(--bg2);
  border-radius: 6px;
  font-size: 12px;
}
.progress-blocker-name {
  font-family: 'JetBrains Mono', monospace;
  color: var(--heading-color);
  font-weight: 500;
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.progress-blocker-file {
  color: var(--text-muted);
  font-size: 11px;
  flex-shrink: 0;
}
.progress-blocker-diff {
  font-size: 10px;
  font-weight: 600;
  padding: 1px 8px;
  border-radius: 8px;
  flex-shrink: 0;
}
.diff-easy { background: color-mix(in srgb, var(--green) 15%, transparent); color: var(--green); }
.diff-medium { background: color-mix(in srgb, var(--amber) 15%, transparent); color: var(--amber); }
.diff-hard { background: color-mix(in srgb, var(--red) 15%, transparent); color: var(--red); }
.diff-research { background: color-mix(in srgb, var(--purple) 15%, transparent); color: var(--purple); }
.progress-blocker-count {
  font-size: 11px;
  color: var(--red);
  font-weight: 600;
  flex-shrink: 0;
  white-space: nowrap;
}

/* Progress responsive */
@media (max-width: 768px) {
  .progress-target {
    padding: 14px;
  }
  .progress-target-pct {
    font-size: 22px;
  }
  .progress-phase-label {
    min-width: 100px;
    font-size: 11px;
  }
  .progress-phase-nums {
    min-width: 70px;
    font-size: 11px;
  }
  .progress-blocker-item {
    flex-wrap: wrap;
  }
}
@media (max-width: 480px) {
  .progress-phase-row {
    flex-wrap: wrap;
    gap: 4px;
  }
  .progress-phase-label {
    width: 100%;
  }
  .progress-blocker-file {
    display: none;
  }
}

/* ============================================
   Mass Gap Validation Pipeline
   ============================================ */

.pipeline-section {
  margin-bottom: 28px;
  padding-bottom: 24px;
  border-bottom: 1px solid var(--border);
}
.pipeline-section-header {
  padding: 0 24px;
  margin-bottom: 16px;
}

/* Pipeline grid — max 4 per row */
.pipeline-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
  padding: 0 24px;
}
.pipeline-arrow {
  display: none;
}
.pipeline-card {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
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
  padding: 10px 12px 0;
}
.pipeline-card-num {
  font-size: 20px;
  font-weight: 700;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-muted);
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
  font-size: 13px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0;
  padding: 4px 12px 2px;
  line-height: 1.2;
}
.pipeline-card-subtitle {
  font-size: 10px;
  color: var(--text-dim);
  font-style: italic;
  padding: 0 12px 8px;
  line-height: 1.3;
}

/* Data rows inside pipeline card */
.pipeline-data {
  padding: 0 12px 8px;
  flex: 1;
}
.pipeline-datum {
  display: flex;
  justify-content: space-between;
  gap: 6px;
  padding: 2px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 40%, transparent);
}
.pipeline-datum:last-child { border-bottom: none; }
.pipeline-datum-label {
  font-size: 10px;
  color: var(--text);
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.pipeline-datum-value {
  font-size: 10px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-bright);
  flex-shrink: 0;
  white-space: nowrap;
}
.pipeline-card-footer {
  padding: 6px 12px;
  border-top: 1px solid var(--border);
  margin-top: auto;
}
.pipeline-card-footer .data-entry-ref {
  font-size: 10px;
}

@media (max-width: 900px) {
  .pipeline-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
@media (max-width: 500px) {
  .pipeline-grid {
    grid-template-columns: 1fr;
  }
}

/* Pipeline card interactivity (VIZ-04) */
.pipeline-card[data-pipeline-step] {
  cursor: pointer;
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
}
.pipeline-card[data-pipeline-step]:hover {
  border-color: color-mix(in srgb, var(--text-bright) 40%, var(--border));
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);
}

/* Expand/collapse icon */
.pipeline-card-expand-icon {
  font-size: 12px;
  color: var(--text-muted);
  transition: transform 0.3s ease;
  display: inline-block;
  margin-left: 4px;
}
.pipeline-card-expanded .pipeline-card-expand-icon {
  transform: rotate(90deg);
}

/* Expandable detail panel */
.pipeline-card-detail {
  max-height: 0;
  overflow: hidden;
  transition: max-height 0.3s ease;
}
.pipeline-card-expanded .pipeline-card-detail {
  max-height: 600px;
}

/* Description text */
.pipeline-detail-desc {
  font-size: 11px;
  color: var(--text);
  line-height: 1.5;
  padding: 8px 12px;
  border-top: 1px solid var(--border);
}

/* Full data table with sources */
.pipeline-detail-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 10px;
  margin: 0;
}
.pipeline-detail-table th {
  text-align: left;
  padding: 4px 8px;
  font-weight: 600;
  color: var(--heading-color);
  border-bottom: 1px solid var(--border);
  font-size: 9px;
  text-transform: uppercase;
  letter-spacing: 0.04em;
}
.pipeline-detail-table td {
  padding: 3px 8px;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 40%, transparent);
  vertical-align: top;
}
.pipeline-detail-table td:first-child {
  color: var(--text);
  min-width: 80px;
}
.pipeline-detail-table td:nth-child(2) {
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-bright);
  white-space: nowrap;
}
.pipeline-detail-table td:nth-child(3) {
  color: var(--text-dim);
  font-style: italic;
  font-size: 9px;
}
.pipeline-detail-table tr:last-child td {
  border-bottom: none;
}

/* Validation note */
.pipeline-detail-validation {
  font-size: 11px;
  color: var(--text);
  font-style: italic;
  line-height: 1.5;
  padding: 8px 12px;
  border-left: 3px solid var(--blue);
  margin: 6px 12px;
  background: color-mix(in srgb, var(--blue) 5%, transparent);
  border-radius: 0 4px 4px 0;
}

/* Sorry status badge */
.pipeline-detail-sorry {
  font-size: 10px;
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
  margin: 0 24px 12px;
  max-width: calc(100% - 48px);
}

@media (prefers-reduced-motion: reduce) {
  .pipeline-card-detail {
    transition: none;
  }
  .pipeline-card-expand-icon {
    transition: none;
  }
}
@media (max-width: 500px) {
  .massgap-flow-svg text[font-size="8px"] {
    display: none;
  }
}

/* === Narrative Journey (Phase 6) === */

/* 1. Layout container */
.narrative-claim {
  position: relative;
  display: flex;
  gap: 24px;
  margin-bottom: 60px;
  padding: 0 24px;
}

/* 2. Sticky graphic panel */
.narrative-graphic {
  position: sticky;
  top: 80px;
  align-self: flex-start;
  height: calc(100vh - 120px);
  width: 40%;
  flex-shrink: 0;
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 24px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
}

/* 3. Graphic inner content */
.narrative-graphic-inner {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  width: 100%;
}
.narrative-graphic-icon {
  font-size: 48px;
  margin-bottom: 12px;
}
.narrative-graphic-title {
  font-size: 20px;
  font-weight: 700;
  color: var(--heading-color);
  margin-bottom: 8px;
}
.narrative-graphic-stage {
  font-size: 14px;
  color: var(--text-dim);
  text-transform: uppercase;
  letter-spacing: 0.1em;
  margin-bottom: 8px;
}
.narrative-graphic-content {
  margin-top: 24px;
  width: 100%;
}

/* 4. Steps column */
.narrative-steps {
  width: 60%;
}

/* 5. Individual step — DEFAULT opacity 1 for graceful degradation */
.narrative-step {
  min-height: 50vh;
  padding: 40px 0;
  opacity: 1;
}
/* Only dim steps when Scrollama is initialized */
.scrollama-initialized .narrative-step {
  opacity: 0.3;
  transition: opacity 0.4s ease;
}
.scrollama-initialized .narrative-step.is-active {
  opacity: 1;
}

/* 6. Stage label */
.narrative-stage-label {
  font-size: 13px;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: var(--text-dim);
  margin-bottom: 8px;
  margin-top: 0;
}

/* 7. Plain language text */
.narrative-plain {
  font-size: 17px;
  line-height: 1.7;
  color: var(--heading-color);
  margin-bottom: 16px;
}

/* 8. Proof expand (details element) */
.narrative-proof-expand {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 12px 16px;
  margin-bottom: 16px;
  cursor: pointer;
}
.narrative-proof-expand summary {
  font-size: 14px;
  color: var(--cyan);
  font-weight: 600;
}
.narrative-lean-code {
  font-family: 'JetBrains Mono', monospace;
  font-size: 13px;
  background: var(--bg1);
  padding: 12px;
  border-radius: 6px;
  overflow-x: auto;
  white-space: pre;
  color: var(--text-dim);
  margin-top: 8px;
}

/* 9. Evidence items — DEFAULT visible for graceful degradation */
.narrative-ev-item {
  opacity: 1;
  transform: translateY(0);
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 12px 16px;
  margin-bottom: 8px;
}
/* Only animate when Scrollama is initialized */
.scrollama-initialized .narrative-ev-item {
  opacity: 0;
  transform: translateY(20px);
  transition: opacity 0.3s ease, transform 0.3s ease;
}
.narrative-ev-item.is-visible {
  opacity: 1;
  transform: translateY(0);
}
.narrative-ev-name {
  font-weight: 600;
  color: var(--heading-color);
  font-size: 14px;
}
.narrative-ev-value {
  font-family: 'JetBrains Mono', monospace;
  font-size: 13px;
  color: var(--cyan);
  margin-top: 4px;
}
.narrative-ev-detail {
  font-size: 13px;
  color: var(--text-dim);
  margin-top: 4px;
  line-height: 1.5;
}
.narrative-ev-source {
  font-size: 12px;
  color: var(--text-muted);
  margin-top: 4px;
  font-style: italic;
}
.narrative-ev-icon {
  margin-right: 6px;
}
.narrative-ev-icon.ev-proved { color: var(--green); }
.narrative-ev-icon.ev-validates { color: var(--cyan); }
.narrative-ev-icon.ev-supports { color: var(--amber); }
.narrative-ev-icon.ev-consistent { color: var(--text-dim); }
.narrative-ev-top {
  display: flex;
  align-items: center;
  gap: 6px;
}

/* 10. Verdict */
.narrative-verdict-pass {
  background: rgba(76, 175, 80, 0.1);
  border: 1px solid var(--green);
  border-radius: 12px;
  padding: 24px;
  text-align: center;
}
.narrative-verdict-fail {
  background: rgba(244, 67, 54, 0.1);
  border: 1px solid var(--red);
  border-radius: 12px;
  padding: 24px;
  text-align: center;
}
.narrative-verdict-icon {
  font-size: 48px;
  display: block;
  margin-bottom: 12px;
  color: var(--green);
}
.narrative-verdict-fail .narrative-verdict-icon {
  color: var(--red);
}
.narrative-verdict-text {
  font-size: 18px;
  font-weight: 600;
  color: var(--heading-color);
  display: block;
  margin-bottom: 8px;
}
.narrative-verdict-detail {
  font-size: 14px;
  color: var(--text-dim);
  line-height: 1.6;
}

/* 11. Progress bars in graphic panel */
.narrative-progress-row {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 6px;
  font-size: 12px;
  color: var(--text-dim);
}

/* 12. What remains */
.narrative-remains {
  font-size: 14px;
  color: var(--text-dim);
  line-height: 1.6;
  padding: 16px;
  background: var(--bg2);
  border-radius: 8px;
  border-left: 3px solid var(--amber);
  margin-top: 16px;
}

/* 13. Reduced motion */
@media (prefers-reduced-motion: reduce) {
  .narrative-step { opacity: 1 !important; transition: none !important; }
  .narrative-ev-item { opacity: 1 !important; transform: none !important; transition: none !important; }
  .narrative-verdict-icon { animation: none !important; }
}

/* 14. Mobile responsive */
@media (max-width: 768px) {
  .narrative-claim { flex-direction: column; padding: 0 16px; }
  .narrative-graphic { position: relative; top: auto; width: 100%; height: auto; min-height: 200px; }
  .narrative-steps { width: 100%; }
  .narrative-step { min-height: auto; padding: 20px 0; }
}

/* D3 visualization styles (Phase 7) */
.claim-subgraph {
  width: 100%;
  max-height: 400px;
}
.viz-tooltip {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 8px 12px;
  font-size: 12px;
  color: var(--text);
  z-index: 1000;
  box-shadow: 0 4px 12px rgba(0,0,0,0.3);
  max-width: 240px;
  line-height: 1.4;
}
@media (prefers-reduced-motion: reduce) {
  .claim-subgraph circle { transition: none !important; }
}

/* Pipeline animation (Phase 7, Plan 02) */
.pipeline-anim {
  width: 100%;
  max-height: 140px;
}
/* Error bars chart (Phase 7, Plan 02) */
.error-bars {
  width: 100%;
  max-height: 300px;
}
@media (prefers-reduced-motion: reduce) {
  .pipeline-anim circle,
  .error-bars circle { transition: none !important; }
}
@media (max-width: 768px) {
  .pipeline-anim { max-height: 280px; }
  .error-bars { max-height: 200px; }
}

/* ============================================
   Explorer Mode — Dataset Browser (Phase 8)
   ============================================ */

/* Toggle button */
.explorer-toggle-wrapper {
  display: flex;
  justify-content: center;
  margin: 16px auto 0;
  max-width: 240px;
}
.explorer-toggle-btn {
  display: flex;
  border-radius: 8px;
  overflow: hidden;
  border: 1px solid var(--border);
  background: var(--bg2);
  cursor: pointer;
  padding: 0;
}
.toggle-option {
  padding: 8px 20px;
  font-size: 13px;
  font-weight: 600;
  color: var(--text-dim);
  transition: background 0.2s, color 0.2s;
  cursor: pointer;
  user-select: none;
}
.toggle-option.toggle-active {
  background: var(--cyan);
  color: var(--bg1);
}
.toggle-option:hover:not(.toggle-active) {
  background: color-mix(in srgb, var(--cyan) 10%, transparent);
}

/* Explorer layout */
.explorer-layout {
  padding: 0 24px;
  max-width: 100%;
}

/* Collapsible sections */
.explorer-section {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
  margin-bottom: 12px;
  overflow: hidden;
}
.explorer-section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px 18px;
  cursor: pointer;
  user-select: none;
}
.explorer-section-header:hover {
  background: var(--bg2);
}
.explorer-section-title {
  font-size: 16px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0;
}
.explorer-section-count {
  font-size: 12px;
  color: var(--text-muted);
  font-family: 'JetBrains Mono', monospace;
}
.explorer-section-chevron {
  font-size: 14px;
  color: var(--text-dim);
  transition: transform 0.2s;
}
.explorer-section.collapsed .explorer-section-chevron {
  transform: rotate(-90deg);
}
.explorer-section.collapsed .explorer-section-body {
  display: none;
}
.explorer-section-body {
  padding: 0 18px 14px;
}
.explorer-section-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 18px;
  border-top: 1px solid var(--border);
  font-size: 11px;
  color: var(--text-muted);
}

/* Explorer entries */
.explorer-entry {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 8px;
  padding: 8px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
  position: relative;
}
.explorer-entry:last-child {
  border-bottom: none;
}
.explorer-entry-name {
  font-size: 13px;
  font-weight: 600;
  color: var(--heading-color);
  flex: 1;
  min-width: 150px;
}
.explorer-entry-value {
  font-size: 12px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-bright);
}
.explorer-entry-note {
  width: 100%;
  font-size: 11px;
  color: var(--text-dim);
  line-height: 1.4;
  padding-top: 2px;
}

/* Explorer Lean links */
.explorer-lean-link {
  font-size: 11px;
  color: var(--cyan);
  text-decoration: none;
  font-family: 'JetBrains Mono', monospace;
  cursor: pointer;
}
.explorer-lean-link:hover {
  text-decoration: underline;
}

/* Explorer cross-reference link */
.explorer-xref-link {
  font-size: 11px;
  color: var(--purple);
  cursor: pointer;
  text-decoration: none;
  margin-left: auto;
}
.explorer-xref-link:hover {
  text-decoration: underline;
}

/* Cross-reference panel */
.explorer-xref-panel {
  width: 100%;
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 12px 16px;
  margin-top: 8px;
  margin-bottom: 4px;
}
.explorer-xref-header {
  font-size: 13px;
  font-weight: 600;
  color: var(--heading-color);
  margin-bottom: 8px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.explorer-xref-claim {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  padding: 6px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 40%, transparent);
}
.explorer-xref-claim:last-child {
  border-bottom: none;
}
.explorer-xref-icon {
  font-size: 16px;
  flex-shrink: 0;
}
.explorer-xref-title {
  font-size: 12px;
  font-weight: 600;
  color: var(--cyan);
}
.explorer-xref-evidence {
  font-size: 11px;
  color: var(--text-dim);
  line-height: 1.4;
}
.explorer-xref-close {
  font-size: 11px;
  color: var(--text-muted);
  cursor: pointer;
}
.explorer-xref-close:hover {
  color: var(--text);
}
.explorer-xref-empty {
  font-size: 12px;
  color: var(--text-muted);
  font-style: italic;
}

/* Refresh button in explorer */
.explorer-refresh-btn {
  display: inline-block;
  padding: 4px 12px;
  font-size: 11px;
  font-weight: 600;
  color: var(--cyan);
  background: transparent;
  border: 1px solid var(--cyan);
  border-radius: 6px;
  cursor: pointer;
  transition: all 0.15s;
  font-family: inherit;
}
.explorer-refresh-btn:hover:not(:disabled) {
  background: color-mix(in srgb, var(--cyan) 12%, transparent);
}
.explorer-refresh-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

/* No-API badge */
.explorer-no-api {
  font-size: 11px;
  color: var(--text-muted);
  font-style: italic;
}

/* Explorer responsive */
@media (max-width: 768px) {
  .explorer-layout {
    padding: 0 12px;
  }
  .explorer-entry-name {
    min-width: 100px;
  }
  .explorer-section-header {
    padding: 12px 14px;
  }
  .explorer-section-body {
    padding: 0 14px 12px;
  }
}

/* ============================================
   Live Validation Panel (Phase 9)
   ============================================ */

.live-validation {
  padding: 0 24px;
  margin-bottom: 32px;
  border-bottom: 1px solid var(--border);
  padding-bottom: 28px;
}

.live-validation-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 16px;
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
  margin-top: 4px;
}
.live-validate-btn:hover:not(:disabled) {
  border-color: var(--cyan);
  background: color-mix(in srgb, var(--cyan) 8%, transparent);
}
.live-validate-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.live-validation-bound {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 16px;
  margin-bottom: 12px;
}

.live-validation-bound-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 8px;
  margin-bottom: 4px;
}

.live-validation-bound-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--heading-color);
}

.live-validation-bound-module {
  font-size: 10px;
  font-family: 'JetBrains Mono', monospace;
  color: var(--text-muted);
}

.live-validation-bound-desc {
  font-size: 12px;
  color: var(--text-dim);
  margin-bottom: 12px;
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
  align-items: center;
  gap: 12px;
  padding: 8px 0;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 30%, transparent);
}
.live-validation-row:last-child {
  border-bottom: none;
}

.live-validation-detail-row {
  padding: 4px 0;
}

.live-validation-measurement {
  font-family: 'JetBrains Mono', monospace;
  font-size: 13px;
  color: var(--text);
  min-width: 180px;
  flex-shrink: 0;
}

.live-validation-bound-label {
  font-size: 12px;
  color: var(--text-muted);
  flex: 1;
  min-width: 0;
}

.live-validation-result {
  font-size: 11px;
  font-weight: 700;
  padding: 3px 8px;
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
  font-size: 11px;
  color: var(--text-muted);
  margin-top: 12px;
  text-align: right;
}

.live-validation-loading {
  font-size: 12px;
  color: var(--text-muted);
  padding: 16px 0;
  text-align: center;
  font-style: italic;
}

.live-validation-no-bound {
  font-size: 12px;
  color: var(--text-muted);
  font-style: italic;
  padding: 8px 0;
}

/* Live Validation responsive */
@media (max-width: 768px) {
  .live-validation {
    padding: 0 12px;
    padding-bottom: 20px;
  }
  .live-validation-row {
    flex-wrap: wrap;
    gap: 8px;
  }
  .live-validation-measurement {
    min-width: 140px;
    font-size: 12px;
  }
  .live-validation-bound-label {
    font-size: 11px;
  }
  .live-validation-header {
    flex-direction: column;
    gap: 8px;
  }
  .live-validate-btn {
    align-self: flex-start;
  }
}

/* ============================================================
   Contradiction Detector — "What if this violated the bound?"
   ============================================================ */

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
.contradiction-trigger {
  display: inline-block;
  margin-top: 12px;
  padding: 8px 16px;
  background: transparent;
  border: 1px solid var(--red);
  color: var(--red);
  border-radius: 6px;
  cursor: pointer;
  font-size: 13px;
  transition: all 0.2s ease;
}
.contradiction-trigger:hover {
  background: var(--red);
  color: white;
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
  .contradiction-overlay {
    padding: 1rem;
  }
  .cascade-graph-container {
    min-height: 200px;
  }
}

/* Historical Timeline */
.timeline-section {
  padding: 32px 24px;
  border-top: 1px solid var(--border);
  margin-top: 32px;
}
.timeline-container {
  width: 100%;
  min-height: 180px;
  overflow-x: auto;
}
.timeline-legend {
  display: flex;
  gap: 20px;
  justify-content: center;
  margin-top: 16px;
  flex-wrap: wrap;
}
.timeline-legend-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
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
  .timeline-marker {
    transition: none;
  }
}
@media (max-width: 600px) {
  .timeline-container {
    min-height: 140px;
    -webkit-overflow-scrolling: touch;
  }
  .timeline-section {
    padding: 24px 12px;
  }
}
`;
