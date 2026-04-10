//! Wasm-bindgen bridge to the agent-island.js JS island.
//!
//! Declares extern functions that Leptos components call to render chat
//! messages with KaTeX math and markdown formatting. The JS island handles
//! DOM manipulation directly (same pattern as editor-island.js for Monaco).

use wasm_bindgen::prelude::*;

#[wasm_bindgen(module = "/js/agent-island.js")]
extern "C" {
    /// Render a chat message into the given container element.
    ///
    /// Splits content into text/math segments, renders markdown as HTML,
    /// and renders LaTeX math via KaTeX with `throwOnError: false`.
    /// Role affects styling (ToolCall/ToolResult get left border).
    #[wasm_bindgen(js_name = "renderChatMessage")]
    pub fn render_chat_message(container: &web_sys::HtmlElement, content: &str, role: &str);

    /// Clear a chat message container, removing all rendered content.
    #[wasm_bindgen(js_name = "destroyChatMessage")]
    pub fn destroy_chat_message(container: &web_sys::HtmlElement);
}
