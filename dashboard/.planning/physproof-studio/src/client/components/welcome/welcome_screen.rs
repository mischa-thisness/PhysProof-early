//! Welcome screen component for first-run onboarding.
//!
//! Per D-02: when no project is configured, displays a welcome screen with:
//! - Open Repository: text input + button to open a Lean4 project by path
//! - Recent Projects: list of previously opened projects (localStorage)
//! - Try PhysProof Demo: one-click clone of the PhysProof repository
//!
//! Per D-03: demo clone triggers POST /api/project/demo, showing progress.
//! Per Pitfall 7: Loading state prevents UI flicker during project scanning.
//! Per T-09-07: all path processing happens server-side; client sends raw input.
//! Per T-09-08: demo clone URL is hardcoded server-side; client only triggers it.

use leptos::prelude::*;
use wasm_bindgen::JsCast;

use crate::client::store::{
    FeatureTierSignal, LakeProjectSignal, ProjectState, ProjectStateSignal,
};
use crate::client::components::welcome::recent_repos::{
    RecentRepos, RecentRepo, add_recent_repo,
};

/// Client-side mirror of ProjectInfo for deserializing API responses.
/// Avoids importing the server module (which is cfg(feature = "server") gated).
#[derive(serde::Deserialize, Debug)]
struct ProjectInfoResponse {
    lake_project: crate::data::lake_project::LakeProject,
    tier: crate::data::lake_project::FeatureTier,
    #[allow(dead_code)]
    generic_sorry_count: usize,
}

/// Perform a POST request to the given URL with a JSON body.
/// Returns the response text on success, or an error string.
async fn post_json(url: &str, body: &str) -> Result<String, String> {
    let window = web_sys::window().ok_or("no global window")?;

    let opts = web_sys::RequestInit::new();
    opts.set_method("POST");
    opts.set_body(&wasm_bindgen::JsValue::from_str(body));

    let headers = web_sys::Headers::new().map_err(|e| format!("Headers error: {:?}", e))?;
    headers
        .set("Content-Type", "application/json")
        .map_err(|e| format!("Header set error: {:?}", e))?;
    opts.set_headers(&headers);

    let request = web_sys::Request::new_with_str_and_init(url, &opts)
        .map_err(|e| format!("Request error: {:?}", e))?;

    let resp_value = wasm_bindgen_futures::JsFuture::from(window.fetch_with_request(&request))
        .await
        .map_err(|e| format!("fetch error: {:?}", e))?;

    let resp: web_sys::Response = resp_value
        .dyn_into()
        .map_err(|_| "response is not a Response object".to_string())?;

    let text = wasm_bindgen_futures::JsFuture::from(
        resp.text().map_err(|e| format!("text() error: {:?}", e))?,
    )
    .await
    .map_err(|e| format!("text() promise error: {:?}", e))?;

    let text_str = text.as_string().ok_or("response text is not a string")?;

    if !resp.ok() {
        // Try to extract error message from JSON response
        if let Ok(err_json) = serde_json::from_str::<serde_json::Value>(&text_str) {
            if let Some(msg) = err_json.get("error").and_then(|v| v.as_str()) {
                return Err(msg.to_string());
            }
        }
        return Err(format!("HTTP error: {}", resp.status()));
    }

    Ok(text_str)
}

/// Handle the response from opening a project (shared between open and demo flows).
fn handle_project_response(
    text: &str,
    project_state: RwSignal<ProjectState>,
    tier_signal: RwSignal<Option<crate::data::lake_project::FeatureTier>>,
    lake_signal: RwSignal<Option<crate::data::lake_project::LakeProject>>,
    path: &str,
) -> Result<(), String> {
    let info: ProjectInfoResponse =
        serde_json::from_str(text).map_err(|e| format!("JSON parse error: {}", e))?;

    let name = info.lake_project.name.clone();
    let tier_level = info.tier.level;

    // Update signals
    tier_signal.set(Some(info.tier));
    lake_signal.set(Some(info.lake_project));
    project_state.set(ProjectState::Loaded {
        name: name.clone(),
        path: path.to_string(),
    });

    // Add to recent repos
    let timestamp = {
        let date = js_sys::Date::new_0();
        format!(
            "{}-{:02}-{:02}",
            date.get_full_year(),
            date.get_month() + 1,
            date.get_date()
        )
    };
    add_recent_repo(RecentRepo {
        path: path.to_string(),
        name,
        last_opened: timestamp,
        tier: tier_level,
    });

    Ok(())
}

/// Welcome screen component. Shows when ProjectState is NoProject.
///
/// Three sections: Open Repository, Recent Projects, Try PhysProof Demo.
/// Dark theme with observatory aesthetic, centered layout.
#[component]
pub fn WelcomeScreen() -> impl IntoView {
    let project_state_signal = expect_context::<ProjectStateSignal>().0;
    let tier_signal = expect_context::<FeatureTierSignal>().0;
    let lake_signal = expect_context::<LakeProjectSignal>().0;

    // Local state for the path input and error display
    let path_input = RwSignal::new(String::new());
    let error_message = RwSignal::new(Option::<String>::None);
    let open_loading = RwSignal::new(false);
    let demo_loading = RwSignal::new(false);

    // Handler for opening a project by path
    let open_project = move |path: String| {
        if path.trim().is_empty() {
            error_message.set(Some("Please enter a project path".into()));
            return;
        }
        error_message.set(None);
        open_loading.set(true);

        let path_clone = path.clone();
        let ps = project_state_signal;
        let ts = tier_signal;
        let ls = lake_signal;

        // Set loading state
        ps.set(ProjectState::Loading {
            path: path.clone(),
            progress: "Discovering project structure...".into(),
        });

        wasm_bindgen_futures::spawn_local(async move {
            let body = serde_json::json!({ "path": path_clone }).to_string();
            match post_json("/api/project/open", &body).await {
                Ok(text) => {
                    if let Err(e) = handle_project_response(&text, ps, ts, ls, &path_clone) {
                        log::error!("Failed to process project response: {}", e);
                        error_message.set(Some(e));
                        ps.set(ProjectState::NoProject);
                    }
                }
                Err(e) => {
                    log::error!("Failed to open project: {}", e);
                    error_message.set(Some(e));
                    ps.set(ProjectState::NoProject);
                }
            }
            open_loading.set(false);
        });
    };

    // Clone the handler for use in the recent repos callback
    let open_project_for_recent = open_project.clone();

    // Handler for demo clone
    let start_demo = move |_| {
        error_message.set(None);
        demo_loading.set(true);

        let ps = project_state_signal;
        let ts = tier_signal;
        let ls = lake_signal;

        ps.set(ProjectState::Loading {
            path: "~/.physproof-studio/demo/PhysProof".into(),
            progress: "Cloning PhysProof repository...".into(),
        });

        wasm_bindgen_futures::spawn_local(async move {
            match post_json("/api/project/demo", "{}").await {
                Ok(text) => {
                    let demo_path = "~/.physproof-studio/demo/PhysProof";
                    if let Err(e) = handle_project_response(&text, ps, ts, ls, demo_path) {
                        log::error!("Failed to process demo response: {}", e);
                        error_message.set(Some(e));
                        ps.set(ProjectState::NoProject);
                    }
                }
                Err(e) => {
                    log::error!("Failed to clone demo: {}", e);
                    error_message.set(Some(e));
                    ps.set(ProjectState::NoProject);
                }
            }
            demo_loading.set(false);
        });
    };

    view! {
        <div style="display: flex; flex-direction: column; align-items: center; \
                    justify-content: center; min-height: 100vh; \
                    background: #11111b; color: #cdd6f4; padding: 32px; \
                    font-family: 'Inter', 'SF Pro', -apple-system, sans-serif;">

            // Header
            <div style="text-align: center; margin-bottom: 48px;">
                <h1 style="font-size: 36px; font-weight: 700; color: #cdd6f4; \
                           margin: 0 0 8px 0; letter-spacing: -0.5px;">
                    "PhysProof Studio"
                </h1>
                <p style="font-size: 16px; color: #6c7086; margin: 0; font-weight: 400;">
                    "Lean4 Proof Observatory"
                </p>
            </div>

            // Main content card
            <div style="width: 100%; max-width: 560px; display: flex; flex-direction: column; gap: 32px;">

                // Error message
                {move || error_message.get().map(|msg| view! {
                    <div style="padding: 10px 14px; background: #1e1e2e; border: 1px solid #f38ba8; \
                                border-radius: 6px; color: #f38ba8; font-size: 13px;">
                        {msg}
                    </div>
                })}

                // Section 1: Open Repository
                <div style="display: flex; flex-direction: column; gap: 12px;">
                    <h2 style="font-size: 15px; font-weight: 600; color: #a6adc8; \
                               margin: 0; text-transform: uppercase; letter-spacing: 0.5px;">
                        "Open Repository"
                    </h2>
                    <div style="display: flex; gap: 8px;">
                        <input
                            type="text"
                            placeholder="/path/to/your/lean4/project"
                            prop:value=move || path_input.get()
                            on:input=move |ev| {
                                let val = event_target_value(&ev);
                                path_input.set(val);
                            }
                            on:keydown=move |ev| {
                                if ev.key() == "Enter" {
                                    let val = path_input.get();
                                    open_project.clone()(val);
                                }
                            }
                            style="flex: 1; padding: 10px 14px; background: #1e1e2e; \
                                   border: 1px solid #313244; border-radius: 6px; \
                                   color: #cdd6f4; font-size: 14px; outline: none; \
                                   font-family: 'JetBrains Mono', 'Fira Code', monospace;"
                        />
                        <button
                            on:click={
                                let open_fn = open_project.clone();
                                move |_| {
                                    let val = path_input.get();
                                    open_fn.clone()(val);
                                }
                            }
                            disabled=move || open_loading.get()
                            style="padding: 10px 20px; background: #89b4fa; color: #1e1e2e; \
                                   border: none; border-radius: 6px; font-weight: 600; \
                                   font-size: 14px; cursor: pointer; white-space: nowrap; \
                                   transition: background 0.15s;"
                        >
                            {move || if open_loading.get() { "Opening..." } else { "Open" }}
                        </button>
                    </div>
                </div>

                // Section 2: Recent Projects
                <div style="display: flex; flex-direction: column; gap: 12px;">
                    <h2 style="font-size: 15px; font-weight: 600; color: #a6adc8; \
                               margin: 0; text-transform: uppercase; letter-spacing: 0.5px;">
                        "Recent Projects"
                    </h2>
                    <RecentRepos on_open=Callback::new(move |path: String| {
                        open_project_for_recent.clone()(path);
                    }) />
                </div>

                // Section 3: Try the Demo
                <div style="display: flex; flex-direction: column; gap: 12px; \
                            padding: 20px; background: #1e1e2e; border: 1px solid #313244; \
                            border-radius: 8px;">
                    <h2 style="font-size: 15px; font-weight: 600; color: #a6adc8; \
                               margin: 0; text-transform: uppercase; letter-spacing: 0.5px;">
                        "Try the Demo"
                    </h2>
                    <p style="font-size: 13px; color: #6c7086; margin: 0; line-height: 1.5;">
                        "Clone the PhysProof repository to explore 500+ declarations, \
                         111 sorrys, and 541 proofs"
                    </p>
                    <button
                        on:click=start_demo
                        disabled=move || demo_loading.get()
                        style="padding: 12px 24px; background: #a6e3a1; color: #1e1e2e; \
                               border: none; border-radius: 6px; font-weight: 600; \
                               font-size: 14px; cursor: pointer; align-self: flex-start; \
                               transition: background 0.15s;"
                    >
                        {move || if demo_loading.get() {
                            "Cloning PhysProof..."
                        } else {
                            "Try PhysProof Demo"
                        }}
                    </button>
                </div>

                // Footer
                <p style="text-align: center; font-size: 12px; color: #45475a; margin-top: 16px;">
                    "Set PROJECT_DIR env var to skip this screen in CI/headless mode"
                </p>
            </div>
        </div>
    }
}
