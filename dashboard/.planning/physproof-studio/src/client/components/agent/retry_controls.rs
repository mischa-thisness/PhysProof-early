//! Retry control bar component (per D-07).
//!
//! Shows "Attempt N/max" counter, a 4px progress bar, and a cancel button.
//! Visible when AgentStatus is Thinking or UsingTool.
//! Per UI-SPEC: 28px height, space-dark bg, accent-cyan fill, 200ms transition.
//!
//! Accessibility: role="progressbar" with aria-valuenow/min/max.

use leptos::prelude::*;

use crate::client::store::{AgentStatusSignal, AgentCurrentRetry, AgentRetryLimit};
use crate::data::agent_types::AgentStatus;

/// Retry progress bar and cancel button.
#[component]
pub fn RetryControls() -> impl IntoView {
    let status_signal = expect_context::<AgentStatusSignal>().0;
    let current_retry = expect_context::<AgentCurrentRetry>().0;
    let retry_limit = expect_context::<AgentRetryLimit>().0;

    // Progress bar width as percentage
    let progress_pct = move || {
        let limit = retry_limit.get();
        if limit == 0 {
            return 0.0;
        }
        (current_retry.get() as f64 / limit as f64 * 100.0).min(100.0)
    };

    // Cancel handler: set status to Idle
    let on_cancel = move |_: web_sys::MouseEvent| {
        status_signal.set(AgentStatus::Idle);
        // POST to /api/agent/cancel will be wired in Plan 04
    };

    view! {
        <div
            class="h-[28px] flex items-center gap-3 px-4 bg-[#0d0d14] border-b border-[#1e1e30] flex-shrink-0"
            aria-label=move || format!("Proof attempt {} of {}", current_retry.get(), retry_limit.get())
        >
            // Attempt counter
            <span class="text-[11px] font-semibold text-[#666666] flex-shrink-0">
                {move || format!("Attempt {}/{}", current_retry.get(), retry_limit.get())}
            </span>

            // Progress bar
            <div
                class="flex-1 h-[4px] bg-[#1e1e30] rounded-full overflow-hidden"
                role="progressbar"
                aria-valuenow=move || current_retry.get().to_string()
                aria-valuemin="0"
                aria-valuemax=move || retry_limit.get().to_string()
            >
                <div
                    class="h-full bg-[#00d4ff] rounded-full"
                    style=move || format!("width: {:.1}%; transition: width 200ms ease-out;", progress_pct())
                ></div>
            </div>

            // Cancel button
            <button
                class="text-[11px] font-semibold text-[#ef4444] bg-transparent border-none cursor-pointer outline-none hover:text-[#ff6666] transition-colors duration-150 flex-shrink-0"
                on:click=on_cancel
                aria-label="Cancel proof attempt"
            >
                "Cancel"
            </button>
        </div>
    }
}
