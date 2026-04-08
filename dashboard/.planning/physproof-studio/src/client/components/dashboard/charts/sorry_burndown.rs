//! Sorry burndown line chart (D-05, D-06, D-07).
//!
//! Renders a cyan line chart showing sorry count decreasing over time,
//! derived from `ProofMetrics` snapshots. SVG rendered directly in Leptos
//! with no JS charting dependencies.

use leptos::prelude::*;
use crate::data::proof_metrics_db::ProofMetrics;
use super::svg_utils;

/// Sorry burndown line chart.
///
/// Reads `RwSignal<Option<ProofMetrics>>` from Leptos context. Extracts
/// `(timestamp, proved)` pairs and computes approximate sorry count as
/// `total - proved` for each snapshot. Renders as a cyan line on dark
/// background per D-07.
#[component]
pub fn SorryBurndownChart() -> impl IntoView {
    let metrics_signal = expect_context::<RwSignal<Option<ProofMetrics>>>();

    // Memoize the computed chart data to avoid re-rendering on unrelated signal changes
    let chart_data = Memo::new(move |_| {
        let metrics = metrics_signal.get()?;
        let points: Vec<(String, f64)> = metrics
            .entries
            .iter()
            .filter_map(|snap| {
                let proved: f64 = snap.proved.as_ref()?.parse().ok()?;
                Some((snap.timestamp.clone(), proved))
            })
            .collect();
        if points.is_empty() {
            return None;
        }

        // Estimate total sorrys from the first snapshot's proved count pattern.
        // The sorry count at time T is approximately: total_at_last - proved_at_T + proved_at_last
        // Since we don't have total in metrics, we approximate sorry count as
        // max_proved - proved_at_T (inverted: higher proved = fewer sorrys).
        // For burndown visual: use (max_proved - proved_at_T) so the line goes down.
        let max_proved = points.iter().map(|(_, p)| *p).fold(0.0f64, f64::max);
        // Assume a reasonable total: max_proved represents the latest state
        // Use 662 as approximate total (from CONTEXT.md) or derive from data
        let estimated_total = (max_proved * 1.2).max(662.0);

        let sorry_counts: Vec<(String, f64)> = points
            .iter()
            .map(|(ts, proved)| {
                let sorry = estimated_total - proved;
                (ts.clone(), sorry)
            })
            .collect();

        Some(sorry_counts)
    });

    view! {
        <div>
            {move || {
                match chart_data.get() {
                    None => view! {
                        <div class="flex flex-col items-center justify-center h-[200px]">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "No proof metrics yet"
                            </p>
                            <p class="text-text-dim text-[11px] font-normal leading-normal mt-2">
                                "Proof metrics appear after the first session completes."
                            </p>
                        </div>
                    }.into_any(),
                    Some(data) => {
                        let timestamps: Vec<String> = data.iter().map(|(ts, _)| ts.clone()).collect();
                        let values: Vec<f64> = data.iter().map(|(_, v)| *v).collect();

                        let min_val = values.iter().copied().fold(f64::INFINITY, f64::min);
                        let max_val = values.iter().copied().fold(f64::NEG_INFINITY, f64::max);
                        let range = if (max_val - min_val).abs() < f64::EPSILON { 1.0 } else { max_val - min_val };

                        let n = values.len();
                        let normalized: Vec<(f64, f64)> = values
                            .iter()
                            .enumerate()
                            .map(|(i, v)| {
                                let x = if n == 1 { 0.5 } else { i as f64 / (n - 1) as f64 };
                                let y = (v - min_val) / range;
                                (x, y)
                            })
                            .collect();

                        let line_points = svg_utils::compute_line_points(&normalized, 600.0, 200.0, 50.0);
                        let area_points = svg_utils::compute_area_points(&normalized, 600.0, 200.0, 50.0);
                        let y_ticks = svg_utils::y_axis_ticks(min_val, max_val, 5);
                        let x_labels = svg_utils::x_axis_labels(&timestamps, 6);

                        view! {
                            <svg viewBox="0 0 600 200" class="w-full h-auto" xmlns="http://www.w3.org/2000/svg">
                                // Title
                                <text x="50" y="16" fill={svg_utils::TEXT_MUTED} font-size="11" font-weight="600">
                                    "Sorry Burndown"
                                </text>

                                // Grid lines
                                {y_ticks.iter().map(|(t, label)| {
                                    let y = 50.0 + (1.0 - t) * 100.0;
                                    let y_str = format!("{:.1}", y);
                                    let label = label.clone();
                                    view! {
                                        <line
                                            x1="50" y1={y_str.clone()}
                                            x2="550" y2={y_str.clone()}
                                            stroke={svg_utils::GRID_LINE}
                                            stroke-width="1"
                                        />
                                        <text
                                            x="46" y={y_str}
                                            fill={svg_utils::TEXT_DIM}
                                            font-size="9"
                                            text-anchor="end"
                                            dominant-baseline="middle"
                                        >
                                            {label}
                                        </text>
                                    }
                                }).collect::<Vec<_>>()}

                                // Area fill
                                <polygon
                                    points={area_points}
                                    fill="rgba(0, 212, 255, 0.05)"
                                />

                                // Line
                                <polyline
                                    points={line_points}
                                    stroke={svg_utils::CYAN}
                                    stroke-width="2"
                                    fill="none"
                                    stroke-linejoin="round"
                                    stroke-linecap="round"
                                />

                                // X-axis labels
                                {x_labels.iter().map(|(t, label)| {
                                    let x = 50.0 + t * 500.0;
                                    let x_str = format!("{:.1}", x);
                                    let label = label.clone();
                                    view! {
                                        <text
                                            x={x_str}
                                            y="170"
                                            fill={svg_utils::TEXT_DIM}
                                            font-size="9"
                                            text-anchor="middle"
                                        >
                                            {label}
                                        </text>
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
