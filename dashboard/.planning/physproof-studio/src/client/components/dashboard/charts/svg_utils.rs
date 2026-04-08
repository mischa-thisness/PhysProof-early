//! Shared SVG helper functions and color constants for all chart components.
//!
//! Provides utilities for computing SVG polyline points, axis ticks, labels,
//! and number formatting. Color constants match the deep space theme from
//! `tailwind.css` (per D-07).

/// Accent cyan -- primary line color for burndown/sparkline.
pub const CYAN: &str = "#00d4ff";
/// Accent magenta -- calibration scatter points.
pub const MAGENTA: &str = "#ff00d4";
/// Accent green -- proofs-per-session bars.
pub const GREEN: &str = "#00ff88";
/// Grid lines (dim border).
pub const GRID_LINE: &str = "#1e1e30";
/// Grid lines (bright border).
pub const GRID_LINE_BRIGHT: &str = "#2a2a44";
/// Bright text for values.
pub const TEXT_BRIGHT: &str = "#eeeeee";
/// Muted text for labels/titles.
pub const TEXT_MUTED: &str = "#666666";
/// Dim text for secondary labels.
pub const TEXT_DIM: &str = "#444444";
/// Dark background.
pub const BG_DARK: &str = "#0d0d14";

/// Compute SVG polyline `points` attribute from normalized data.
///
/// Each `(x, y)` pair in `data` should be normalized to `0.0..=1.0`.
/// The output is mapped to the coordinate space defined by `width` and `height`,
/// with `padding` inset on all sides. Y-axis is inverted (SVG origin is top-left).
pub fn compute_line_points(
    data: &[(f64, f64)],
    width: f64,
    height: f64,
    padding: f64,
) -> String {
    if data.is_empty() {
        return String::new();
    }
    let plot_w = width - 2.0 * padding;
    let plot_h = height - 2.0 * padding;

    data.iter()
        .map(|(x, y)| {
            let px = padding + x * plot_w;
            // Invert Y: 0.0 maps to bottom (padding + plot_h), 1.0 maps to top (padding)
            let py = padding + (1.0 - y) * plot_h;
            format!("{:.1},{:.1}", px, py)
        })
        .collect::<Vec<_>>()
        .join(" ")
}

/// Compute SVG polygon points for an area fill below a line.
///
/// Extends the polyline with bottom-right and bottom-left corners to close
/// the polygon against the x-axis.
pub fn compute_area_points(
    data: &[(f64, f64)],
    width: f64,
    height: f64,
    padding: f64,
) -> String {
    if data.is_empty() {
        return String::new();
    }
    let plot_w = width - 2.0 * padding;
    let plot_h = height - 2.0 * padding;
    let bottom_y = padding + plot_h;

    let mut points: Vec<String> = data
        .iter()
        .map(|(x, y)| {
            let px = padding + x * plot_w;
            let py = padding + (1.0 - y) * plot_h;
            format!("{:.1},{:.1}", px, py)
        })
        .collect();

    // Close polygon along the bottom axis
    if let Some((last_x, _)) = data.last() {
        let last_px = padding + last_x * plot_w;
        points.push(format!("{:.1},{:.1}", last_px, bottom_y));
    }
    if let Some((first_x, _)) = data.first() {
        let first_px = padding + first_x * plot_w;
        points.push(format!("{:.1},{:.1}", first_px, bottom_y));
    }

    points.join(" ")
}

/// Generate Y-axis tick positions and labels.
///
/// Returns `count` evenly spaced ticks between `min` and `max`.
/// Each tuple is `(normalized_y, label_string)`.
pub fn y_axis_ticks(min: f64, max: f64, count: usize) -> Vec<(f64, String)> {
    if count <= 1 || (max - min).abs() < f64::EPSILON {
        return vec![(0.0, format_number(min))];
    }
    (0..count)
        .map(|i| {
            let t = i as f64 / (count - 1) as f64;
            let value = min + t * (max - min);
            (t, format_number(value))
        })
        .collect()
}

/// Generate X-axis label positions from timestamp strings.
///
/// Selects up to `max_labels` evenly spaced labels from the input.
/// Returns `(normalized_x, label_string)` tuples.
pub fn x_axis_labels(timestamps: &[String], max_labels: usize) -> Vec<(f64, String)> {
    if timestamps.is_empty() {
        return vec![];
    }
    let n = timestamps.len();
    if n <= max_labels {
        return timestamps
            .iter()
            .enumerate()
            .map(|(i, ts)| {
                let x = if n == 1 {
                    0.5
                } else {
                    i as f64 / (n - 1) as f64
                };
                (x, abbreviate_timestamp(ts))
            })
            .collect();
    }

    let step = (n - 1) as f64 / (max_labels - 1) as f64;
    (0..max_labels)
        .map(|i| {
            let idx = (i as f64 * step).round() as usize;
            let idx = idx.min(n - 1);
            let x = idx as f64 / (n - 1) as f64;
            (x, abbreviate_timestamp(&timestamps[idx]))
        })
        .collect()
}

/// Format a number with K suffix for thousands (e.g., 1200 -> "1.2K").
pub fn format_number(n: f64) -> String {
    if n.abs() >= 1000.0 {
        format!("{:.1}K", n / 1000.0)
    } else if n == n.floor() {
        format!("{}", n as i64)
    } else {
        format!("{:.1}", n)
    }
}

/// Abbreviate a timestamp for axis labels.
///
/// Extracts date portion from ISO-style timestamps (e.g., "2026-04-07T..." -> "04-07").
fn abbreviate_timestamp(ts: &str) -> String {
    // Try to extract MM-DD from YYYY-MM-DD... format
    if ts.len() >= 10 && ts.as_bytes().get(4) == Some(&b'-') {
        ts[5..10].to_string()
    } else if ts.len() > 10 {
        ts[..10].to_string()
    } else {
        ts.to_string()
    }
}
