//! Statement Verifier sidebar section for 4-check verification protocol (D-03, D-04, D-07).
//!
//! Collapsible section below TacticFinder in the Editor sidebar.
//! User selects a statement, clicks Verify to run vacuity/circularity/type_constraint/counterexample
//! checks in parallel. Results displayed as a pass/fail/inconclusive scorecard.

use leptos::prelude::*;
use crate::client::store::{
    VerificationResults, VerificationLoading, VerificationTarget,
    VerificationScorecard, CheckResult, EditorLspStatus, LspStatus,
};
use crate::client::components::editor::editor_island::{
    run_verification_check, get_statement_at_cursor,
};

/// Parse verification check JSON response into a CheckResult.
///
/// Expected JSON format: `{ "result": "pass"|"fail"|"inconclusive"|"error", "details": "..." }`
fn parse_check_result(json_str: &str) -> CheckResult {
    // Extract "result" field
    let result_value = extract_json_string(json_str, "result").unwrap_or_default();
    let details = extract_json_string(json_str, "details").unwrap_or_default();

    match result_value.as_str() {
        "pass" => CheckResult::Pass,
        "fail" => CheckResult::Fail(details),
        "inconclusive" => CheckResult::Inconclusive(details),
        "error" => CheckResult::Fail(details),
        _ => CheckResult::Inconclusive("Unknown result format".to_string()),
    }
}

/// Extract a string value from a JSON object string by key.
fn extract_json_string(obj: &str, key: &str) -> Option<String> {
    let search = format!("\"{}\"", key);
    if let Some(key_pos) = obj.find(&search) {
        let after_key = &obj[key_pos + search.len()..];
        let trimmed = after_key.trim_start().trim_start_matches(':').trim_start();
        if trimmed.starts_with('"') {
            let value_start = 1;
            // Handle escaped quotes by finding the closing unescaped quote
            let bytes = trimmed.as_bytes();
            let mut i = value_start;
            while i < bytes.len() {
                if bytes[i] == b'"' && (i == 0 || bytes[i - 1] != b'\\') {
                    return Some(trimmed[value_start..i].to_string());
                }
                i += 1;
            }
        }
    }
    None
}

/// Truncate a string to a maximum length, appending "..." if truncated.
fn truncate(s: &str, max_len: usize) -> String {
    if s.len() <= max_len {
        s.to_string()
    } else {
        format!("{}...", &s[..max_len.saturating_sub(3)])
    }
}

/// Render a single check result row with icon, label, and result text.
fn check_result_view(label: &'static str, result: CheckResult) -> impl IntoView {
    let (icon, icon_class, text, text_class, title) = match &result {
        CheckResult::NotStarted => (
            "--", "text-text-dim", "Pending".to_string(), "text-text-dim", String::new(),
        ),
        CheckResult::Running => (
            "...", "text-text-muted", "Checking...".to_string(), "text-text-muted", String::new(),
        ),
        CheckResult::Pass => (
            "\u{2713}", "text-[#22c55e]", "Pass".to_string(), "text-text-primary", String::new(),
        ),
        CheckResult::Fail(detail) => (
            "\u{2717}", "text-[#ef4444]",
            truncate(detail, 60),
            "text-[#ff4466]",
            detail.clone(),
        ),
        CheckResult::Inconclusive(detail) => (
            "?", "text-[#eab308]",
            truncate(detail, 60),
            "text-[#eab308]",
            detail.clone(),
        ),
    };

    view! {
        <div class="flex items-center justify-between py-1" aria-live="polite">
            <span class="text-[11px] font-semibold text-text-muted">{label}</span>
            <span class=format!("{} text-[11px] font-semibold", text_class) title=title>
                <span class=icon_class>{icon}</span>
                " "
                {text}
            </span>
        </div>
    }
}

/// Statement Verifier collapsible sidebar component with 4-check scorecard.
///
/// Renders target selection from cursor, Verify button (LSP-aware),
/// and parallel 4-check scorecard with pass/fail/inconclusive icons.
/// Circularity always returns inconclusive per RESEARCH Pitfall 3.
#[component]
pub fn StatementVerifier() -> impl IntoView {
    // Phase 6 verification signals
    let verification_results = expect_context::<VerificationResults>().0;
    let verification_loading = expect_context::<VerificationLoading>().0;
    let verification_target = expect_context::<VerificationTarget>().0;
    let lsp_status = expect_context::<EditorLspStatus>().0;

    // Local collapse state
    let collapsed = RwSignal::new(false);

    // Check if LSP is available
    let lsp_available = move || {
        let status = lsp_status.get();
        status != LspStatus::Disconnected && status != LspStatus::Failed
    };

    // Handler: Select statement from cursor
    let on_select_from_cursor = move |_: web_sys::MouseEvent| {
        let json_str = get_statement_at_cursor();
        // Parse the JSON to extract name
        if let Some(name) = extract_json_string(&json_str, "name") {
            if name != "null" && !name.is_empty() {
                verification_target.set(Some(name));
            }
        }
    };

    // Handler: Run all 4 verification checks in parallel
    let on_verify = move |_: web_sys::MouseEvent| {
        let target = verification_target.get_untracked();
        if target.is_none() || !lsp_available() || verification_loading.get_untracked() {
            return;
        }
        let target_name = target.unwrap();

        // Set loading state and initialize scorecard with Running
        verification_loading.set(true);
        verification_results.set(Some(VerificationScorecard {
            vacuity: CheckResult::Running,
            circularity: CheckResult::Running,
            type_constraint: CheckResult::Running,
            counterexample: CheckResult::Running,
        }));

        // Track completion of all 4 checks
        let completed_count = RwSignal::new(0u32);

        // Spawn 4 parallel async tasks
        let check_types: [&'static str; 4] = ["vacuity", "circularity", "type_constraint", "counterexample"];

        for check_type in check_types {
            let name = target_name.clone();
            wasm_bindgen_futures::spawn_local(async move {
                let result_js = run_verification_check(check_type, &name).await;
                let result_str = result_js.as_string().unwrap_or_default();
                let check_result = parse_check_result(&result_str);

                // Update the corresponding field in the scorecard
                verification_results.update(|maybe_scorecard| {
                    if let Some(scorecard) = maybe_scorecard.as_mut() {
                        match check_type {
                            "vacuity" => scorecard.vacuity = check_result,
                            "circularity" => scorecard.circularity = check_result,
                            "type_constraint" => scorecard.type_constraint = check_result,
                            "counterexample" => scorecard.counterexample = check_result,
                            _ => {}
                        }
                    }
                });

                // Increment completed count
                completed_count.update(|c| *c += 1);
                if completed_count.get_untracked() >= 4 {
                    verification_loading.set(false);
                }
            });
        }
    };

    view! {
        <div>
            // Divider above header
            <div class="h-px bg-border-dim mt-2"></div>

            // Collapsible section header
            <button
                class="w-full flex items-center justify-between px-4 py-2 text-[11px] font-semibold text-text-muted hover:text-text-primary uppercase tracking-wider"
                aria-expanded=move || if collapsed.get() { "false" } else { "true" }
                aria-controls="statement-verifier-content"
                on:click=move |_| collapsed.update(|v| *v = !*v)
            >
                <span>"STATEMENT VERIFIER"</span>
                <span class="text-text-dim">
                    {move || if collapsed.get() { "+" } else { "-" }}
                </span>
            </button>

            // Content section (visible when not collapsed)
            <Show when=move || !collapsed.get()>
                <div id="statement-verifier-content">
                    // Target display
                    {move || {
                        if let Some(name) = verification_target.get() {
                            view! {
                                <div class="px-4 py-1">
                                    <span class="text-[11px] font-semibold text-text-muted">"Target: "</span>
                                    <span class="text-[11px] font-semibold text-accent-cyan">{name}</span>
                                </div>
                            }.into_any()
                        } else {
                            view! {
                                <p class="px-4 py-2 text-[13px] font-normal text-text-muted">
                                    "Select a statement in the editor, then click Verify"
                                </p>
                            }.into_any()
                        }
                    }}

                    // Select from cursor button
                    <button
                        class="mx-4 mb-2 px-2 py-1 text-[11px] font-semibold text-text-muted hover:text-text-primary border border-border-dim rounded hover:bg-space-light"
                        on:click=on_select_from_cursor
                    >
                        "Select from cursor"
                    </button>

                    // Verify button
                    {move || {
                        let has_target = verification_target.get().is_some();
                        let lsp_ok = lsp_available();
                        let is_loading = verification_loading.get();
                        let enabled = has_target && lsp_ok && !is_loading;

                        let button_class = if is_loading {
                            "mx-4 mb-2 px-3 py-1 text-[11px] font-semibold rounded border text-text-dim border-border-dim cursor-not-allowed"
                        } else if enabled {
                            "mx-4 mb-2 px-3 py-1 text-[11px] font-semibold rounded border text-accent-cyan border-accent-cyan hover:bg-space-light"
                        } else {
                            "mx-4 mb-2 px-3 py-1 text-[11px] font-semibold rounded border text-text-dim border-border-dim cursor-not-allowed"
                        };

                        let button_text = if is_loading { "Running..." } else { "Verify Statement" };

                        let tooltip = if !lsp_ok {
                            "Requires LSP connection"
                        } else if !has_target {
                            "Select a statement first"
                        } else {
                            ""
                        };

                        view! {
                            <button
                                class=button_class
                                disabled=!enabled
                                aria-disabled=move || if !enabled { "true" } else { "false" }
                                title=tooltip
                                on:click=on_verify
                            >
                                {button_text}
                            </button>
                        }
                    }}

                    // Scorecard (when verification results exist)
                    {move || {
                        verification_results.get().map(|scorecard| {
                            view! {
                                <div class="px-4 py-2">
                                    {check_result_view("Vacuity", scorecard.vacuity.clone())}
                                    {check_result_view("Circularity", scorecard.circularity.clone())}
                                    {check_result_view("Type Constraint", scorecard.type_constraint.clone())}
                                    {check_result_view("Counterexample", scorecard.counterexample.clone())}
                                </div>
                            }
                        })
                    }}
                </div>
            </Show>
        </div>
    }
}
