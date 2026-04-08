//! Build terminal component (D-11, D-12, D-13).
//!
//! Renders streaming `lake build` output in the bottom panel with:
//! - ANSI color code rendering via `ansi_to_html` (D-11)
//! - Auto-scroll to bottom on new output (D-11)
//! - Clickable error/warning lines storing navigation targets (D-12)
//! - Build status badge with error/warning counts (D-13)
//!
//! Trust boundary (T-02-11): `inner_html` is used here because build output
//! comes from the local `lake build` process (trusted source). The `ansi_to_html`
//! crate strips non-SGR escape codes. Do NOT use `inner_html` for user-supplied
//! content elsewhere.

use leptos::prelude::*;
use web_sys::Element;

use crate::client::store::BuildStatus;
use crate::data::BuildErrorLocation;

/// Parse a build output line for error/warning location.
///
/// Matches the pattern: `file.lean:line:col: severity: message`
/// Returns Some(BuildErrorLocation) if the line matches.
fn parse_error_location(line: &str) -> Option<BuildErrorLocation> {
    let re = regex::Regex::new(
        r"(.+\.lean):(\d+):(\d+):\s*(warning|error|info):\s*(.+)"
    ).ok()?;
    let caps = re.captures(line)?;
    Some(BuildErrorLocation {
        file: caps[1].to_string(),
        line: caps[2].parse().unwrap_or(0),
        column: caps[3].parse().unwrap_or(0),
        severity: caps[4].to_string(),
        message: caps[5].to_string(),
    })
}

/// Convert a raw ANSI string to HTML using ansi_to_html.
///
/// Per T-02-11: safe because input is from local `lake build` (trusted).
fn ansi_line_to_html(line: &str) -> String {
    ansi_to_html::convert(line).unwrap_or_else(|_| {
        // Fallback: HTML-escape the raw line
        line.replace('&', "&amp;")
            .replace('<', "&lt;")
            .replace('>', "&gt;")
    })
}

/// Build terminal emulator component for the bottom panel.
///
/// Per D-11: terminal-style output with ANSI color rendering, auto-scroll,
/// scroll-back (capped at 5000 lines by ws_client.rs).
///
/// Per D-12: error/warning lines are clickable and store a navigation target
/// in a local signal. Phase 5 editor will read this for file:line navigation.
///
/// Per D-13: header bar shows build status badge with error/warning counts
/// or "Build OK".
#[component]
pub fn BuildTerminal() -> impl IntoView {
    let build_lines = expect_context::<RwSignal<Vec<String>>>();
    let build_status = expect_context::<RwSignal<Option<BuildStatus>>>();

    // Local signal for the selected error location (D-12).
    // Phase 5 will read this to navigate the editor to the error.
    let selected_location = RwSignal::new(Option::<BuildErrorLocation>::None);

    // NodeRef for auto-scroll sentinel at the bottom of the output area
    let scroll_sentinel = NodeRef::<leptos::html::Div>::new();

    // Auto-scroll effect: when build_lines changes, scroll sentinel into view
    Effect::new(move || {
        // Track the build_lines signal
        let _len = build_lines.with(|lines| lines.len());
        // Scroll the sentinel into view
        if let Some(el) = scroll_sentinel.get() {
            let element: &Element = &el;
            element.scroll_into_view();
        }
    });

    // Build status badge text and color class
    let status_badge = move || {
        match build_status.get() {
            None => ("No builds yet".to_string(), "text-text-dim"),
            Some(ref bs) if bs.status == "running" => {
                ("Building...".to_string(), "text-accent-cyan")
            }
            Some(ref bs) if bs.errors > 0 => {
                (
                    format!("{} errors, {} warnings", bs.errors, bs.warnings),
                    "text-destructive",
                )
            }
            Some(ref bs) if bs.warnings > 0 => {
                (
                    format!("Build OK, {} warnings", bs.warnings),
                    "text-warning",
                )
            }
            Some(_) => ("Build OK".to_string(), "text-status-proved"),
        }
    };

    view! {
        <div class="flex flex-col h-full">
            // Header bar: Terminal label + build status badge (D-13)
            <div class="px-4 py-2 flex items-center justify-between bg-space-dark border-b border-border-dim">
                <span class="text-[11px] font-semibold text-text-muted">"Terminal"</span>
                <span class={move || {
                    let (_, color_class) = status_badge();
                    format!("text-[11px] font-semibold {}", color_class)
                }}>
                    {move || {
                        let (text, _) = status_badge();
                        text
                    }}
                </span>
            </div>

            // Output area: scrollable terminal with ANSI-rendered lines
            <div class="flex-1 overflow-auto bg-space-void p-2 font-mono text-[13px] leading-normal">
                <For
                    each=move || {
                        build_lines.with(|lines| {
                            lines.iter().enumerate().map(|(i, l)| (i, l.clone())).collect::<Vec<_>>()
                        })
                    }
                    key=|(i, _)| *i
                    let((_idx, line))
                >
                    {
                        let line_clone = line.clone();
                        let is_error_line = line.contains("error:") || line.contains("warning:");
                        let html_content = ansi_line_to_html(&line);

                        let on_click = move |_| {
                            if let Some(loc) = parse_error_location(&line_clone) {
                                selected_location.set(Some(loc));
                            }
                        };

                        if is_error_line {
                            view! {
                                <div
                                    class="cursor-pointer hover:bg-space-mid rounded-sm px-1"
                                    on:click=on_click
                                    inner_html=html_content
                                ></div>
                            }.into_any()
                        } else {
                            view! {
                                <div class="px-1" inner_html=html_content></div>
                            }.into_any()
                        }
                    }
                </For>
                // Auto-scroll sentinel
                <div node_ref=scroll_sentinel></div>
            </div>
        </div>
    }
}
