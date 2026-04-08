//! Difficulty calibration scatter chart (D-05, D-06, D-07).
//!
//! Renders a magenta scatter plot showing predicted vs actual difficulty,
//! derived from `SorryDb` entries. Points above the diagonal indicate
//! underestimated difficulty; below indicates overestimated. SVG rendered
//! directly in Leptos with no JS charting dependencies.

use leptos::prelude::*;
use crate::data::sorry_db::SorryDb;
use super::svg_utils;

/// Map difficulty string to numeric value (1-5 scale).
fn difficulty_to_numeric(d: &str) -> f64 {
    match d.to_lowercase().as_str() {
        "trivial" => 1.0,
        "easy" => 2.0,
        "medium" => 3.0,
        "hard" => 4.0,
        "research" => 5.0,
        _ => 3.0, // default to medium for unknown
    }
}

/// Difficulty calibration scatter chart.
///
/// Reads `RwSignal<Option<SorryDb>>` from Leptos context. For each sorry
/// entry with at least one successful attempt, plots predicted difficulty
/// (from `entry.difficulty`) against actual difficulty (approximated from
/// attempt count). A diagonal reference line shows perfect calibration.
#[component]
pub fn CalibrationChart() -> impl IntoView {
    let sorry_db_signal = expect_context::<RwSignal<Option<SorryDb>>>();

    let chart_data = Memo::new(move |_| {
        let db = sorry_db_signal.get()?;

        let points: Vec<(f64, f64)> = db
            .sorrys
            .iter()
            .filter(|entry| {
                entry
                    .attempt_history
                    .iter()
                    .any(|a| a.result == "success")
            })
            .map(|entry| {
                let predicted = difficulty_to_numeric(&entry.difficulty);
                // Actual difficulty proxy: min(5, attempt count)
                // More attempts = harder than predicted
                let actual = (entry.attempts as f64).min(5.0).max(1.0);
                (predicted, actual)
            })
            .collect();

        if points.is_empty() {
            return None;
        }

        Some(points)
    });

    view! {
        <div>
            {move || {
                match chart_data.get() {
                    None => view! {
                        <div class="flex flex-col items-center justify-center h-[200px]">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Insufficient data for calibration"
                            </p>
                            <p class="text-text-dim text-[11px] font-normal leading-normal mt-2">
                                "Requires completed proof attempts with difficulty ratings."
                            </p>
                        </div>
                    }.into_any(),
                    Some(points) => {
                        // Chart is square: 300x300 viewBox
                        let size = 300.0_f64;
                        let pad = 40.0_f64;
                        let plot_size = size - 2.0 * pad;

                        let difficulty_labels = ["", "trivial", "easy", "medium", "hard", "research"];

                        // Normalize points to 0..1 range (difficulty 1-5 -> 0-1)
                        let scatter: Vec<(f64, f64)> = points
                            .iter()
                            .map(|(pred, actual)| {
                                let x = (pred - 1.0) / 4.0;
                                let y = (actual - 1.0) / 4.0;
                                (x, y)
                            })
                            .collect();

                        view! {
                            <svg viewBox="0 0 300 300" class="w-full h-auto" xmlns="http://www.w3.org/2000/svg">
                                // Title
                                <text x={format!("{}", pad)} y="16" fill={svg_utils::TEXT_MUTED} font-size="11" font-weight="600">
                                    "Difficulty Calibration"
                                </text>

                                // Grid lines (5x5 for difficulty levels 1-5)
                                {(0..5).map(|i| {
                                    let t = i as f64 / 4.0;
                                    let pos = pad + t * plot_size;
                                    let pos_str = format!("{:.1}", pos);
                                    let y_inv = pad + (1.0 - t) * plot_size;
                                    let y_str = format!("{:.1}", y_inv);
                                    let label = difficulty_labels.get(i + 1).unwrap_or(&"").to_string();
                                    view! {
                                        // Vertical grid
                                        <line
                                            x1={pos_str.clone()} y1={format!("{:.0}", pad)}
                                            x2={pos_str.clone()} y2={format!("{:.0}", pad + plot_size)}
                                            stroke={svg_utils::GRID_LINE}
                                            stroke-width="1"
                                        />
                                        // Horizontal grid
                                        <line
                                            x1={format!("{:.0}", pad)} y1={y_str.clone()}
                                            x2={format!("{:.0}", pad + plot_size)} y2={y_str.clone()}
                                            stroke={svg_utils::GRID_LINE}
                                            stroke-width="1"
                                        />
                                        // X-axis label
                                        <text
                                            x={pos_str}
                                            y={format!("{:.0}", pad + plot_size + 14.0)}
                                            fill={svg_utils::TEXT_DIM}
                                            font-size="8"
                                            text-anchor="middle"
                                        >
                                            {label.clone()}
                                        </text>
                                        // Y-axis label
                                        <text
                                            x={format!("{:.0}", pad - 4.0)}
                                            y={y_str}
                                            fill={svg_utils::TEXT_DIM}
                                            font-size="8"
                                            text-anchor="end"
                                            dominant-baseline="middle"
                                        >
                                            {label}
                                        </text>
                                    }
                                }).collect::<Vec<_>>()}

                                // Axis labels
                                <text
                                    x={format!("{:.0}", pad + plot_size / 2.0)}
                                    y={format!("{:.0}", size - 4.0)}
                                    fill={svg_utils::TEXT_MUTED}
                                    font-size="9"
                                    text-anchor="middle"
                                >
                                    "Predicted"
                                </text>
                                <text
                                    x="10"
                                    y={format!("{:.0}", pad + plot_size / 2.0)}
                                    fill={svg_utils::TEXT_MUTED}
                                    font-size="9"
                                    text-anchor="middle"
                                    transform={format!("rotate(-90, 10, {:.0})", pad + plot_size / 2.0)}
                                >
                                    "Actual"
                                </text>

                                // Diagonal reference line (perfect calibration)
                                <line
                                    x1={format!("{:.0}", pad)}
                                    y1={format!("{:.0}", pad + plot_size)}
                                    x2={format!("{:.0}", pad + plot_size)}
                                    y2={format!("{:.0}", pad)}
                                    stroke={svg_utils::GRID_LINE_BRIGHT}
                                    stroke-width="1"
                                    stroke-dasharray="4 4"
                                />

                                // Scatter points
                                {scatter.iter().map(|(x, y)| {
                                    let cx = pad + x * plot_size;
                                    let cy = pad + (1.0 - y) * plot_size;
                                    view! {
                                        <circle
                                            cx={format!("{:.1}", cx)}
                                            cy={format!("{:.1}", cy)}
                                            r="3"
                                            fill={svg_utils::MAGENTA}
                                            opacity="0.6"
                                        />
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
