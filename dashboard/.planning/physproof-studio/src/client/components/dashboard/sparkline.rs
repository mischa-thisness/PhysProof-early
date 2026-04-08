//! Progress sparkline component (UI-SPEC C-05).
//!
//! Renders a compact line chart of proof count over time with interactive
//! hover crosshair and tooltip. SVG rendered directly in Leptos with no
//! JS charting dependencies.

use leptos::prelude::*;
use wasm_bindgen::JsCast;
use crate::data::proof_metrics_db::ProofMetrics;
use crate::client::components::dashboard::charts::svg_utils;

/// A single data point for the sparkline.
struct SparkPoint {
    /// Normalized X position (0.0 to 1.0).
    x: f64,
    /// Proved count (raw value for tooltip).
    proved: u32,
    /// Timestamp string for tooltip.
    timestamp: String,
}

/// Progress sparkline with hover crosshair and tooltip (UI-SPEC C-05).
///
/// Reads `RwSignal<Option<ProofMetrics>>` from Leptos context. Extracts
/// `(index, proved_count)` pairs and renders a compact line chart with
/// interactive hover that shows a vertical crosshair and data tooltip.
#[component]
pub fn ProgressSparkline() -> impl IntoView {
    let metrics_signal = expect_context::<RwSignal<Option<ProofMetrics>>>();

    // Hover state: (mouse_x_ratio, nearest_data_index)
    let hover_state = RwSignal::new(Option::<(f64, usize)>::None);

    // Memoize parsed data points
    let data_points = Memo::new(move |_| {
        let metrics = metrics_signal.get()?;
        let points: Vec<(String, u32)> = metrics
            .entries
            .iter()
            .filter_map(|snap| {
                let proved: u32 = snap.proved.as_ref()?.parse().ok()?;
                Some((snap.timestamp.clone(), proved))
            })
            .collect();
        if points.is_empty() {
            return None;
        }
        Some(points)
    });

    view! {
        <div class="h-[120px] p-4 border-t border-border-dim">
            {move || {
                match data_points.get() {
                    None => view! {
                        <div class="flex flex-col items-center justify-center h-full">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "No proof metrics yet"
                            </p>
                            <p class="text-text-dim text-[11px] font-normal leading-normal mt-2">
                                "Proof metrics appear after the first session completes."
                            </p>
                        </div>
                    }.into_any(),
                    Some(points) => {
                        let n = points.len();
                        let values: Vec<u32> = points.iter().map(|(_, v)| *v).collect();
                        let min_val = values.iter().copied().min().unwrap_or(0) as f64;
                        let max_val = values.iter().copied().max().unwrap_or(1) as f64;
                        let range = if (max_val - min_val).abs() < f64::EPSILON { 1.0 } else { max_val - min_val };

                        // SVG dimensions: full width, 80px chart height with 20px padding
                        let svg_w = 800.0_f64;
                        let svg_h = 80.0_f64;
                        let pad_x = 40.0_f64;
                        let pad_y = 10.0_f64;
                        let plot_w = svg_w - 2.0 * pad_x;
                        let plot_h = svg_h - 2.0 * pad_y;

                        // Build spark points
                        let spark_points: Vec<SparkPoint> = points
                            .iter()
                            .enumerate()
                            .map(|(i, (ts, v))| {
                                let x = if n == 1 { 0.5 } else { i as f64 / (n - 1) as f64 };
                                SparkPoint {
                                    x,
                                    proved: *v,
                                    timestamp: ts.clone(),
                                }
                            })
                            .collect();

                        // Polyline points
                        let normalized: Vec<(f64, f64)> = spark_points
                            .iter()
                            .map(|sp| {
                                let y = (sp.proved as f64 - min_val) / range;
                                (sp.x, y)
                            })
                            .collect();

                        // Compute points with asymmetric padding (pad_x horizontal, pad_y vertical)
                        let line_pts: String = normalized
                            .iter()
                            .map(|(x, y)| {
                                let px = pad_x + x * plot_w;
                                let py = pad_y + (1.0 - y) * plot_h;
                                format!("{:.1},{:.1}", px, py)
                            })
                            .collect::<Vec<_>>()
                            .join(" ");

                        let area_pts: String = {
                            let mut pts: Vec<String> = normalized
                                .iter()
                                .map(|(x, y)| {
                                    let px = pad_x + x * plot_w;
                                    let py = pad_y + (1.0 - y) * plot_h;
                                    format!("{:.1},{:.1}", px, py)
                                })
                                .collect();
                            // Close polygon at bottom
                            if let Some(last) = normalized.last() {
                                pts.push(format!("{:.1},{:.1}", pad_x + last.0 * plot_w, pad_y + plot_h));
                            }
                            if let Some(first) = normalized.first() {
                                pts.push(format!("{:.1},{:.1}", pad_x + first.0 * plot_w, pad_y + plot_h));
                            }
                            pts.join(" ")
                        };

                        // Last value label
                        let last_val = spark_points.last().map(|sp| sp.proved).unwrap_or(0);
                        let last_x = spark_points.last().map(|sp| pad_x + sp.x * plot_w).unwrap_or(0.0);
                        let last_y_norm = if range > 0.0 { (last_val as f64 - min_val) / range } else { 0.5 };
                        let last_y = pad_y + (1.0 - last_y_norm) * plot_h;

                        // Store spark points data for hover lookup (as Vec for closures)
                        let spark_timestamps: Vec<String> = spark_points.iter().map(|sp| sp.timestamp.clone()).collect();
                        let spark_proved: Vec<u32> = spark_points.iter().map(|sp| sp.proved).collect();
                        let spark_xs: Vec<f64> = spark_points.iter().map(|sp| sp.x).collect();

                        // Clone for multiple closures
                        let spark_xs_move = spark_xs.clone();
                        let spark_timestamps_hover = spark_timestamps.clone();
                        let spark_proved_hover = spark_proved.clone();

                        view! {
                            <div class="relative w-full h-full">
                                <svg
                                    viewBox={format!("0 0 {} {}", svg_w, svg_h)}
                                    class="w-full h-full"
                                    xmlns="http://www.w3.org/2000/svg"
                                    on:mousemove=move |ev: web_sys::MouseEvent| {
                                        // Compute mouse X ratio relative to SVG
                                        let target: Option<web_sys::Element> = ev.current_target()
                                            .and_then(|t| t.dyn_into::<web_sys::Element>().ok());
                                        if let Some(el) = target {
                                            let rect = el.get_bounding_client_rect();
                                            let rel_x = (ev.client_x() as f64 - rect.left()) / rect.width();
                                            let rel_x = rel_x.clamp(0.0, 1.0);

                                            // Map to data space (accounting for padding)
                                            let data_x = (rel_x * svg_w - pad_x) / plot_w;
                                            let data_x = data_x.clamp(0.0, 1.0);

                                            // Find nearest data point
                                            let nearest_idx = spark_xs_move
                                                .iter()
                                                .enumerate()
                                                .min_by(|(_, a), (_, b)| {
                                                    let da = (*a - data_x).abs();
                                                    let db = (*b - data_x).abs();
                                                    da.partial_cmp(&db).unwrap_or(std::cmp::Ordering::Equal)
                                                })
                                                .map(|(i, _)| i)
                                                .unwrap_or(0);

                                            hover_state.set(Some((rel_x, nearest_idx)));
                                        }
                                    }
                                    on:mouseleave=move |_| {
                                        hover_state.set(None);
                                    }
                                >
                                    // Title
                                    <text x={format!("{}", pad_x)} y="8" fill={svg_utils::TEXT_MUTED} font-size="11" font-weight="600">
                                        "Proof Progress"
                                    </text>

                                    // Area fill
                                    <polygon
                                        points={area_pts}
                                        fill="rgba(0, 212, 255, 0.05)"
                                    />

                                    // Line
                                    <polyline
                                        points={line_pts}
                                        stroke={svg_utils::CYAN}
                                        stroke-width="1.5"
                                        fill="none"
                                        stroke-linejoin="round"
                                        stroke-linecap="round"
                                    />

                                    // Latest value label
                                    <text
                                        x={format!("{:.1}", last_x + 4.0)}
                                        y={format!("{:.1}", last_y)}
                                        fill={svg_utils::TEXT_BRIGHT}
                                        font-size="13"
                                        dominant-baseline="middle"
                                    >
                                        {last_val.to_string()}
                                    </text>

                                    // Hover crosshair (conditional)
                                    {move || {
                                        hover_state.get().map(|(_, idx)| {
                                            let x_norm = spark_xs.get(idx).copied().unwrap_or(0.0);
                                            let cx = pad_x + x_norm * plot_w;
                                            view! {
                                                <line
                                                    x1={format!("{:.1}", cx)}
                                                    y1={format!("{:.0}", pad_y)}
                                                    x2={format!("{:.1}", cx)}
                                                    y2={format!("{:.0}", pad_y + plot_h)}
                                                    stroke={svg_utils::GRID_LINE_BRIGHT}
                                                    stroke-width="1"
                                                    stroke-dasharray="4 4"
                                                />
                                            }
                                        })
                                    }}
                                </svg>

                                // Tooltip (HTML overlay, conditional)
                                {move || {
                                    hover_state.get().map(|(mouse_x_ratio, idx)| {
                                        let ts = spark_timestamps_hover.get(idx).cloned().unwrap_or_default();
                                        let proved = spark_proved_hover.get(idx).copied().unwrap_or(0);
                                        // Position tooltip relative to container
                                        let left_pct = (mouse_x_ratio * 100.0).min(85.0);
                                        let style = format!(
                                            "position: absolute; left: {}%; top: 4px; transform: translateX(8px); pointer-events: none;",
                                            left_pct
                                        );
                                        view! {
                                            <div
                                                class="bg-space-light border border-border-bright rounded-sm px-2 py-1"
                                                style={style}
                                            >
                                                <div class="text-[11px] text-text-dim">{ts}</div>
                                                <div class="text-[13px] text-text-bright">{format!("{} proved", proved)}</div>
                                            </div>
                                        }
                                    })
                                }}
                            </div>
                        }.into_any()
                    }
                }
            }}
        </div>
    }
}
