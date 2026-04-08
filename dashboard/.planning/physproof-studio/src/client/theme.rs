//! Programmatic theme constants for panel dimensions and responsive breakpoints.
//!
//! CSS color tokens are defined in `tailwind.css` via the `@theme` block.
//! This module holds values needed in Rust logic (drag clamping, defaults).

// Default panel dimensions (per UI-SPEC Layout Contract)
pub const SIDEBAR_DEFAULT_WIDTH: i32 = 220;
pub const SIDEBAR_MIN_WIDTH: i32 = 160;
pub const SIDEBAR_MAX_WIDTH: i32 = 360;
pub const RIGHT_PANEL_DEFAULT_WIDTH: i32 = 280;
pub const RIGHT_PANEL_MIN_WIDTH: i32 = 200;
pub const RIGHT_PANEL_MAX_WIDTH: i32 = 480;
pub const BOTTOM_PANEL_DEFAULT_HEIGHT: i32 = 180;
pub const BOTTOM_PANEL_MIN_HEIGHT: i32 = 100;
pub const BOTTOM_PANEL_MAX_HEIGHT: i32 = 400;
pub const TAB_BAR_HEIGHT: i32 = 36;
pub const STATUS_BAR_HEIGHT: i32 = 24;

// Responsive breakpoints (per UI-SPEC Responsive Behavior)
pub const COLLAPSE_RIGHT_PANEL_WIDTH: i32 = 1280;
pub const COLLAPSE_SIDEBAR_WIDTH: i32 = 960;
pub const COLLAPSE_BOTTOM_HEIGHT: i32 = 720;
