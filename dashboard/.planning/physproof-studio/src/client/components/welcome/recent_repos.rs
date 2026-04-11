//! Recent repositories component with localStorage persistence.
//!
//! Maintains a list of recently opened Lean4 project paths in the browser
//! localStorage. Renders a clickable list of recent projects with tier badges,
//! last-opened timestamps, and delete buttons.
//!
//! Per D-02: recent repos list is part of the welcome screen onboarding UX.
//! Per T-09-10: malformed localStorage data falls back to empty list (serde fallback).

use leptos::prelude::*;
use serde::{Deserialize, Serialize};
use wasm_bindgen::JsCast;

/// A single recently opened repository entry.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct RecentRepo {
    pub path: String,
    pub name: String,
    pub last_opened: String,
    pub tier: u8,
}

/// localStorage key for the recent repos list.
const STORAGE_KEY: &str = "physproof_studio_recent_repos";

/// Maximum number of recent repos to store.
const MAX_RECENT: usize = 10;

/// Read recent repos from localStorage.
///
/// Returns an empty Vec on any failure (missing key, malformed JSON, no window).
/// Per T-09-10: serde fallback on malformed data.
pub fn get_recent_repos() -> Vec<RecentRepo> {
    let window = match web_sys::window() {
        Some(w) => w,
        None => return vec![],
    };
    let storage = match window.local_storage() {
        Ok(Some(s)) => s,
        _ => return vec![],
    };
    let json = match storage.get_item(STORAGE_KEY) {
        Ok(Some(s)) => s,
        _ => return vec![],
    };
    let mut repos: Vec<RecentRepo> = match serde_json::from_str(&json) {
        Ok(r) => r,
        Err(_) => return vec![],
    };
    // Sort by last_opened descending (most recent first)
    repos.sort_by(|a, b| b.last_opened.cmp(&a.last_opened));
    // Cap at MAX_RECENT
    repos.truncate(MAX_RECENT);
    repos
}

/// Add a repo to the recent list in localStorage.
///
/// Deduplicates by path (removes existing entry with same path before prepending).
/// Truncates to MAX_RECENT entries.
pub fn add_recent_repo(repo: RecentRepo) {
    let window = match web_sys::window() {
        Some(w) => w,
        None => return,
    };
    let storage = match window.local_storage() {
        Ok(Some(s)) => s,
        _ => return,
    };
    let mut repos = get_recent_repos();
    // Dedup by path
    repos.retain(|r| r.path != repo.path);
    // Prepend new entry
    repos.insert(0, repo);
    // Truncate
    repos.truncate(MAX_RECENT);
    // Write back
    if let Ok(json) = serde_json::to_string(&repos) {
        let _ = storage.set_item(STORAGE_KEY, &json);
    }
}

/// Remove a repo from the recent list by path.
pub fn remove_recent_repo(path: &str) {
    let window = match web_sys::window() {
        Some(w) => w,
        None => return,
    };
    let storage = match window.local_storage() {
        Ok(Some(s)) => s,
        _ => return,
    };
    let mut repos = get_recent_repos();
    repos.retain(|r| r.path != path);
    if let Ok(json) = serde_json::to_string(&repos) {
        let _ = storage.set_item(STORAGE_KEY, &json);
    }
}

/// Tier badge label for display.
fn tier_label(tier: u8) -> &'static str {
    match tier {
        1 => "Tier 1",
        2 => "Tier 2",
        3 => "Tier 3",
        4 => "Tier 4",
        _ => "Unknown",
    }
}

/// Tier badge CSS color class.
fn tier_color(tier: u8) -> &'static str {
    match tier {
        1 => "#6b7280", // gray
        2 => "#3b82f6", // blue
        3 => "#8b5cf6", // purple
        4 => "#f59e0b", // amber
        _ => "#6b7280",
    }
}

/// Truncate a path for display, keeping the last N segments.
fn truncate_path(path: &str, max_len: usize) -> String {
    if path.len() <= max_len {
        path.to_string()
    } else {
        format!("...{}", &path[path.len().saturating_sub(max_len - 3)..])
    }
}

/// Recent repositories list component.
///
/// Renders a list of recently opened projects with click-to-open and
/// delete-to-remove functionality. Empty state shows muted text.
///
/// # Props
/// - `on_open`: Callback fired when a recent repo is clicked (receives path).
#[component]
pub fn RecentRepos(
    on_open: Callback<String>,
) -> impl IntoView {
    let repos = RwSignal::new(get_recent_repos());

    view! {
        <div class="recent-repos" style="width: 100%;">
            {move || {
                let current_repos = repos.get();
                if current_repos.is_empty() {
                    view! {
                        <p style="color: #6b7280; font-style: italic; text-align: center; padding: 16px 0;">
                            "No recent projects"
                        </p>
                    }.into_any()
                } else {
                    view! {
                        <div style="display: flex; flex-direction: column; gap: 8px;">
                            {current_repos.into_iter().map(|repo| {
                                let path_for_open = repo.path.clone();
                                let path_for_delete = repo.path.clone();
                                let display_path = truncate_path(&repo.path, 50);
                                let tier_text = tier_label(repo.tier);
                                let tier_bg = tier_color(repo.tier);
                                let repos_signal = repos;
                                let on_open_cb = on_open;

                                view! {
                                    <div
                                        style="display: flex; align-items: center; justify-content: space-between; \
                                               padding: 10px 14px; background: #1e1e2e; border: 1px solid #313244; \
                                               border-radius: 6px; cursor: pointer; transition: border-color 0.15s;"
                                        on:click=move |_| {
                                            on_open_cb.run(path_for_open.clone());
                                        }
                                        on:mouseenter=move |ev| {
                                            if let Some(target) = ev.target() {
                                                if let Ok(el) = target.dyn_into::<web_sys::HtmlElement>() {
                                                    let _ = el.style().set_property("border-color", "#585b70");
                                                }
                                            }
                                        }
                                        on:mouseleave=move |ev| {
                                            if let Some(target) = ev.target() {
                                                if let Ok(el) = target.dyn_into::<web_sys::HtmlElement>() {
                                                    let _ = el.style().set_property("border-color", "#313244");
                                                }
                                            }
                                        }
                                    >
                                        <div style="display: flex; flex-direction: column; gap: 2px; flex: 1; min-width: 0;">
                                            <div style="display: flex; align-items: center; gap: 8px;">
                                                <span style="font-weight: 600; color: #cdd6f4; font-size: 14px;">
                                                    {repo.name.clone()}
                                                </span>
                                                <span style={format!(
                                                    "font-size: 11px; padding: 1px 6px; border-radius: 3px; \
                                                     background: {}; color: #fff; font-weight: 500;",
                                                    tier_bg
                                                )}>
                                                    {tier_text}
                                                </span>
                                            </div>
                                            <span style="font-size: 12px; color: #6c7086; overflow: hidden; \
                                                         text-overflow: ellipsis; white-space: nowrap;">
                                                {display_path}
                                            </span>
                                        </div>
                                        <div style="display: flex; align-items: center; gap: 10px; flex-shrink: 0;">
                                            <span style="font-size: 11px; color: #585b70;">
                                                {repo.last_opened.clone()}
                                            </span>
                                            <button
                                                style="background: none; border: none; color: #585b70; \
                                                       cursor: pointer; font-size: 14px; padding: 2px 6px; \
                                                       border-radius: 3px; transition: color 0.15s, background 0.15s;"
                                                on:click=move |ev| {
                                                    // Prevent the parent click handler from firing
                                                    ev.stop_propagation();
                                                    remove_recent_repo(&path_for_delete);
                                                    repos_signal.set(get_recent_repos());
                                                }
                                                title="Remove from recent"
                                            >
                                                "x"
                                            </button>
                                        </div>
                                    </div>
                                }
                            }).collect::<Vec<_>>()}
                        </div>
                    }.into_any()
                }
            }}
        </div>
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_truncate_path_short() {
        assert_eq!(truncate_path("/home/user/project", 50), "/home/user/project");
    }

    #[test]
    fn test_truncate_path_long() {
        let long = "/home/user/very/deeply/nested/path/to/some/lean4/project";
        let result = truncate_path(long, 30);
        assert!(result.starts_with("..."));
        assert!(result.len() <= 30);
    }

    #[test]
    fn test_tier_label() {
        assert_eq!(tier_label(1), "Tier 1");
        assert_eq!(tier_label(4), "Tier 4");
        assert_eq!(tier_label(99), "Unknown");
    }

    #[test]
    fn test_recent_repo_serialization() {
        let repo = RecentRepo {
            path: "/home/user/project".into(),
            name: "MyProject".into(),
            last_opened: "2026-04-11".into(),
            tier: 2,
        };
        let json = serde_json::to_string(&repo).unwrap();
        let parsed: RecentRepo = serde_json::from_str(&json).unwrap();
        assert_eq!(parsed.path, repo.path);
        assert_eq!(parsed.name, repo.name);
        assert_eq!(parsed.tier, repo.tier);
    }
}
