//! Health grading system (D-14, D-15, PROOF-06).
//!
//! Computes A-F letter grades per module from sorry ratio, contagion depth,
//! audit findings, and attempt freshness. The HealthSummary component shows
//! all modules ranked by health grade (worst first).

use leptos::prelude::*;
use std::collections::HashMap;
use crate::data::sorry_db::{SorryDb, SorryEntry};
use crate::data::contagion_db::{ContagionDb, ContagionChain};
use crate::data::audit_db::{AuditDb, AuditFinding};

/// Extract module path from a file path.
///
/// E.g., "PhysProof/Analysis/Spectral.lean" -> "PhysProof/Analysis"
fn module_path(file: &str) -> String {
    // Take everything up to the last '/' to get directory path.
    match file.rsplit_once('/') {
        Some((dir, _)) => dir.to_string(),
        None => file.to_string(),
    }
}

/// Compute a health score and grade for a module.
///
/// Per RESEARCH.md algorithm and D-14:
/// - Sorry ratio: `(1.0 - open/total) * 100` weight 40%
/// - Contagion depth: `(100 - max_downstream * 5).max(0)` weight 25%
/// - Audit findings: `(100 - findings_count * 15).max(0)` weight 20%
/// - Attempt freshness: `(100 - avg_days_stale * 2).max(0)` weight 15%
///
/// Grade thresholds: A=90-100, B=75-89, C=60-74, D=40-59, F=0-39
/// If no sorrys in module, returns ('A', 100).
pub fn compute_module_health(
    module_sorrys: &[&SorryEntry],
    contagion_chains: &[&ContagionChain],
    audit_findings: &[&AuditFinding],
) -> (char, u32) {
    // If no sorrys, this module is healthy.
    if module_sorrys.is_empty() {
        return ('A', 100);
    }

    // Sorry ratio: fraction proved (done).
    let total = module_sorrys.len() as f64;
    let done = module_sorrys.iter()
        .filter(|s| s.status == "done")
        .count() as f64;
    let sorry_score = ((done / total) * 100.0).min(100.0);

    // Contagion depth: penalize by worst chain's downstream count.
    let max_downstream = contagion_chains.iter()
        .map(|c| c.downstream_poisoned)
        .max()
        .unwrap_or(0);
    let contagion_score = (100.0 - (max_downstream as f64) * 5.0).max(0.0).min(100.0);

    // Audit findings: penalize by count.
    let findings_count = audit_findings.len() as f64;
    let audit_score = (100.0 - findings_count * 15.0).max(0.0).min(100.0);

    // Attempt freshness: penalize by average days since last attempt on open sorrys.
    // Since we don't have real timestamps in the client, approximate from attempt count:
    // sorrys with 0 attempts are "stale". Use inverse of attempts as a proxy.
    let open_sorrys: Vec<&&SorryEntry> = module_sorrys.iter()
        .filter(|s| s.status != "done")
        .collect();
    let freshness_score = if open_sorrys.is_empty() {
        100.0
    } else {
        let avg_attempts = open_sorrys.iter()
            .map(|s| s.attempts as f64)
            .sum::<f64>() / open_sorrys.len() as f64;
        // More attempts = fresher work. Cap at 100.
        // 0 attempts = 0 freshness, 5+ attempts = 100 freshness.
        (avg_attempts * 20.0).min(100.0)
    };

    // Weighted combination: 40% sorry, 25% contagion, 20% audit, 15% freshness.
    let score = (sorry_score * 0.40
        + contagion_score * 0.25
        + audit_score * 0.20
        + freshness_score * 0.15) as u32;

    let grade = match score {
        90..=100 => 'A',
        75..=89 => 'B',
        60..=74 => 'C',
        40..=59 => 'D',
        _ => 'F',
    };

    (grade, score)
}

/// Health grade badge component. Renders a letter grade (A-F) with color coding.
///
/// Colors: A=green, B=blue, C=primary, D=yellow, F=red.
/// Container: colored background at 10% opacity.
#[component]
pub fn HealthBadge(
    /// The letter grade character.
    grade: char,
    /// The numeric score (0-100).
    score: u32,
) -> impl IntoView {
    let text_class = match grade {
        'A' => "text-status-proved",
        'B' => "text-status-ready",
        'C' => "text-text-primary",
        'D' => "text-status-stuck",
        _ => "text-status-blocked",
    };
    let bg_style = match grade {
        'A' => "background-color: rgba(34, 197, 94, 0.1);",
        'B' => "background-color: rgba(59, 130, 246, 0.1);",
        'C' => "background-color: rgba(204, 204, 204, 0.1);",
        'D' => "background-color: rgba(234, 179, 8, 0.1);",
        _ => "background-color: rgba(239, 68, 68, 0.1);",
    };

    view! {
        <span
            class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold inline-block {}", text_class)
            style=bg_style
            title=format!("Health score: {}/100", score)
        >
            {grade.to_string()}
        </span>
    }
}

/// Module health summary card. Shows all modules ranked by health grade (worst first).
///
/// Per D-15: reads all three DB signals, groups sorrys by module path,
/// computes health per module, displays as sorted list.
#[component]
pub fn HealthSummary() -> impl IntoView {
    let sorry_db = expect_context::<RwSignal<Option<SorryDb>>>();
    let contagion_db = expect_context::<RwSignal<Option<ContagionDb>>>();
    let audit_db = expect_context::<RwSignal<Option<AuditDb>>>();

    view! {
        <div class="bg-space-dark border border-border-dim rounded-sm p-4">
            <h3 class="text-[11px] font-semibold text-text-muted leading-snug mb-3">
                "Module Health"
            </h3>
            {move || {
                let Some(sdb) = sorry_db.get() else {
                    return view! {
                        <p class="text-text-muted text-[13px] font-normal leading-normal">
                            "Waiting for data"
                        </p>
                    }.into_any();
                };

                let cdb = contagion_db.get();
                let adb = audit_db.get();

                // Group sorrys by module path.
                let mut module_sorrys: HashMap<String, Vec<usize>> = HashMap::new();
                for (idx, entry) in sdb.sorrys.iter().enumerate() {
                    let mp = module_path(&entry.file);
                    module_sorrys.entry(mp).or_default().push(idx);
                }

                // Group contagion chains by module path.
                let chains = cdb.as_ref().map(|c| &c.chains[..]).unwrap_or(&[]);
                let mut module_chains: HashMap<String, Vec<usize>> = HashMap::new();
                for (idx, chain) in chains.iter().enumerate() {
                    let mp = module_path(&chain.file);
                    module_chains.entry(mp).or_default().push(idx);
                }

                // Group audit findings by module path.
                let findings = adb.as_ref().map(|a| &a.findings[..]).unwrap_or(&[]);
                let mut module_findings: HashMap<String, Vec<usize>> = HashMap::new();
                for (idx, finding) in findings.iter().enumerate() {
                    let mp = module_path(&finding.file);
                    module_findings.entry(mp).or_default().push(idx);
                }

                // Compute health for each module.
                let mut module_health: Vec<(String, char, u32, usize)> = module_sorrys.iter().map(|(mp, sorry_indices)| {
                    let sorry_refs: Vec<&SorryEntry> = sorry_indices.iter()
                        .map(|&i| &sdb.sorrys[i])
                        .collect();
                    let chain_refs: Vec<&ContagionChain> = module_chains.get(mp)
                        .map(|ci| ci.iter().map(|&i| &chains[i]).collect())
                        .unwrap_or_default();
                    let finding_refs: Vec<&AuditFinding> = module_findings.get(mp)
                        .map(|fi| fi.iter().map(|&i| &findings[i]).collect())
                        .unwrap_or_default();

                    let (grade, score) = compute_module_health(&sorry_refs, &chain_refs, &finding_refs);
                    let open_count = sorry_refs.iter().filter(|s| s.status != "done").count();
                    (mp.clone(), grade, score, open_count)
                }).collect();

                // Sort by score ascending (worst first).
                module_health.sort_by(|a, b| a.2.cmp(&b.2));

                if module_health.is_empty() {
                    return view! {
                        <p class="text-text-muted text-[13px] font-normal leading-normal">
                            "No modules found"
                        </p>
                    }.into_any();
                }

                view! {
                    <div class="space-y-1">
                        {module_health.into_iter().map(|(mp, grade, score, open_count)| {
                            // Shorten module path for display.
                            let display_name = mp.rsplit_once('/').map(|(_, name)| name.to_string()).unwrap_or(mp.clone());

                            view! {
                                <div class="flex items-center justify-between py-1">
                                    <div class="flex items-center gap-2 min-w-0">
                                        <HealthBadge grade=grade score=score />
                                        <span
                                            class="text-[13px] text-text-primary font-normal leading-normal truncate"
                                            title=mp
                                        >
                                            {display_name}
                                        </span>
                                    </div>
                                    <span class="text-[11px] text-text-muted font-semibold leading-snug flex-shrink-0 ml-2">
                                        {if open_count > 0 {
                                            format!("{} open", open_count)
                                        } else {
                                            "all proved".to_string()
                                        }}
                                    </span>
                                </div>
                            }
                        }).collect::<Vec<_>>()}
                    </div>
                }.into_any()
            }}
        </div>
    }
}
