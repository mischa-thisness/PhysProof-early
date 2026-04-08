//! Proofs-per-session bar chart (D-05, D-06, D-07).
//!
//! Renders a green bar chart showing the number of proofs completed in each
//! session, derived from `SorryDb` attempt history. SVG rendered directly
//! in Leptos with no JS charting dependencies.

use leptos::prelude::*;
use std::collections::BTreeMap;
use crate::data::sorry_db::SorryDb;
use super::svg_utils;

/// Proofs-per-session bar chart.
///
/// Reads `RwSignal<Option<SorryDb>>` from Leptos context. Derives
/// proofs-per-session by counting successful attempts per session number
/// across all sorry entries. Renders as green bars per D-07.
#[component]
pub fn ProofsPerSessionChart() -> impl IntoView {
    let sorry_db_signal = expect_context::<RwSignal<Option<SorryDb>>>();

    let chart_data = Memo::new(move |_| {
        let db = sorry_db_signal.get()?;

        // Count successful attempts per session number
        let mut session_counts: BTreeMap<u32, u32> = BTreeMap::new();
        for entry in &db.sorrys {
            for attempt in &entry.attempt_history {
                if attempt.result == "success" {
                    *session_counts.entry(attempt.session).or_insert(0) += 1;
                }
            }
        }

        if session_counts.is_empty() {
            return None;
        }

        let bars: Vec<(u32, u32)> = session_counts.into_iter().collect();
        Some(bars)
    });

    view! {
        <div>
            {move || {
                match chart_data.get() {
                    None => view! {
                        <div class="flex flex-col items-center justify-center h-[200px]">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "No proof data available"
                            </p>
                            <p class="text-text-dim text-[11px] font-normal leading-normal mt-2">
                                "Data appears after proof attempts are recorded."
                            </p>
                        </div>
                    }.into_any(),
                    Some(bars) => {
                        let max_count = bars.iter().map(|(_, c)| *c).max().unwrap_or(1);
                        let n = bars.len();

                        // Chart dimensions
                        let chart_w = 600.0_f64;
                        let chart_h = 200.0_f64;
                        let pad_left = 50.0_f64;
                        let pad_right = 10.0_f64;
                        let pad_top = 30.0_f64;
                        let pad_bottom = 30.0_f64;
                        let plot_w = chart_w - pad_left - pad_right;
                        let plot_h = chart_h - pad_top - pad_bottom;

                        let bar_gap = 2.0_f64;
                        let bar_width = if n > 0 {
                            ((plot_w / n as f64) - bar_gap).max(2.0)
                        } else {
                            10.0
                        };

                        let y_ticks = svg_utils::y_axis_ticks(0.0, max_count as f64, 5);

                        // Build bars
                        let bar_elements: Vec<(f64, f64, f64, String)> = bars
                            .iter()
                            .enumerate()
                            .map(|(i, (session, count))| {
                                let x = pad_left + (i as f64 / n as f64) * plot_w + bar_gap / 2.0;
                                let bar_h = if max_count > 0 {
                                    (*count as f64 / max_count as f64) * plot_h
                                } else {
                                    0.0
                                };
                                let y = pad_top + plot_h - bar_h;
                                (x, y, bar_h, format!("S{}", session))
                            })
                            .collect();

                        // Select x-axis labels (show at most 10 to avoid overlap)
                        let label_step = if n > 10 { n / 10 } else { 1 };

                        view! {
                            <svg viewBox="0 0 600 200" class="w-full h-auto" xmlns="http://www.w3.org/2000/svg">
                                // Title
                                <text x="50" y="16" fill={svg_utils::TEXT_MUTED} font-size="11" font-weight="600">
                                    "Proofs Per Session"
                                </text>

                                // Y-axis grid lines
                                {y_ticks.iter().map(|(t, label)| {
                                    let y = pad_top + (1.0 - t) * plot_h;
                                    let y_str = format!("{:.1}", y);
                                    let label = label.clone();
                                    view! {
                                        <line
                                            x1={format!("{:.0}", pad_left)}
                                            y1={y_str.clone()}
                                            x2={format!("{:.0}", chart_w - pad_right)}
                                            y2={y_str.clone()}
                                            stroke={svg_utils::GRID_LINE}
                                            stroke-width="1"
                                        />
                                        <text
                                            x={format!("{:.0}", pad_left - 4.0)}
                                            y={y_str}
                                            fill={svg_utils::TEXT_DIM}
                                            font-size="9"
                                            text-anchor="end"
                                            dominant-baseline="middle"
                                        >
                                            {label}
                                        </text>
                                    }
                                }).collect::<Vec<_>>()}

                                // Bars
                                {bar_elements.iter().enumerate().map(|(i, (x, y, h, label))| {
                                    let x_str = format!("{:.1}", x);
                                    let y_str = format!("{:.1}", y);
                                    let h_str = format!("{:.1}", h);
                                    let w_str = format!("{:.1}", bar_width);
                                    let show_label = i % label_step == 0;
                                    let label_x = format!("{:.1}", x + bar_width / 2.0);
                                    let label = label.clone();
                                    view! {
                                        <rect
                                            x={x_str}
                                            y={y_str}
                                            width={w_str}
                                            height={h_str}
                                            fill={svg_utils::GREEN}
                                            opacity="0.8"
                                            rx="1"
                                        />
                                        {if show_label {
                                            Some(view! {
                                                <text
                                                    x={label_x}
                                                    y={format!("{:.0}", pad_top + plot_h + 14.0)}
                                                    fill={svg_utils::TEXT_DIM}
                                                    font-size="8"
                                                    text-anchor="middle"
                                                >
                                                    {label}
                                                </text>
                                            })
                                        } else {
                                            None
                                        }}
                                    }
                                }).collect::<Vec<_>>()}
                            </svg>
                        }.into_any()
                    }
                }
            }}
        </div>
    }
}
