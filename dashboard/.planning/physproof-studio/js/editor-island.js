// editor-island.js -- lean4monaco editor bridge for PhysProof Studio
// Implements Monaco + Lean4 LSP integration as an IIFE island.
// Exports 7 interop functions for wasm-bindgen bridge from Leptos.
// Uses lean4monaco for Monaco lifecycle, LSP client, and InfoView.

import { LeanMonaco, LeanMonacoEditor } from "lean4monaco";

// ===// Module-level state
let leanMonaco = null;
let currentEditor = null;
let editorContainer = null;
let onContentChangeCb = null;
let onCursorChangeCb = null;
let onSaveCb = null;
let onDiagnosticsCb = null;
let autoSaveTimer = null;
let cursorDebounceTimer = null;
let currentFilePath = null;

// ===// PhysProof Deep Space theme definition (from UI-SPEC)
const PHYSPROOF_THEME = {
  base: "vs-dark",
  inherit: true,
  rules: [
    { token: "keyword", foreground: "c678dd" },
    { token: "keyword.control", foreground: "c678dd" },
    { token: "type", foreground: "00d4ff" },
    { token: "type.identifier", foreground: "00d4ff" },
    { token: "variable", foreground: "cccccc" },
    { token: "string", foreground: "98c379" },
    { token: "number", foreground: "d19a66" },
    { token: "comment", foreground: "666666" },
    { token: "operator", foreground: "cccccc" },
    { token: "delimiter", foreground: "888888" },
    { token: "namespace", foreground: "61afef" },
    { token: "function", foreground: "61afef" },
    { token: "tactic", foreground: "e5c07b" },
  ],
  colors: {
    "editor.background": "#0a0a0f",
    "editor.foreground": "#cccccc",
    "editor.lineHighlightBackground": "#141420",
    "editor.selectionBackground": "#2a2a4480",
    "editor.inactiveSelectionBackground": "#1e1e3040",
    "editorCursor.foreground": "#00d4ff",
    "editorLineNumber.foreground": "#444444",
    "editorLineNumber.activeForeground": "#666666",
    "editorIndentGuide.background": "#1e1e30",
    "editorIndentGuide.activeBackground": "#2a2a44",
    "editorBracketMatch.background": "#2a2a4440",
    "editorBracketMatch.border": "#00d4ff",
    "editorGutter.background": "#0a0a0f",
    "editorWidget.background": "#141420",
    "editorWidget.border": "#1e1e30",
    "editorSuggestWidget.background": "#141420",
    "editorSuggestWidget.border": "#1e1e30",
    "editorSuggestWidget.selectedBackground": "#1a1a2e",
    "editorHoverWidget.background": "#141420",
    "editorHoverWidget.border": "#2a2a44",
    "minimap.background": "#0a0a0f",
    "scrollbar.shadow": "#00000000",
    "scrollbarSlider.background": "#2a2a4440",
    "scrollbarSlider.hoverBackground": "#2a2a4480",
    "scrollbarSlider.activeBackground": "#2a2a44",
  },
};

// ===// Monaco editor options (from UI-SPEC)
const EDITOR_OPTIONS = {
  fontFamily: "'JetBrains Mono', 'SF Mono', 'Fira Code', monospace",
  fontSize: 13,
  lineHeight: 20,
  fontLigatures: true,
  theme: "physproof-deep-space",
  minimap: { enabled: true, maxColumn: 80, renderCharacters: false },
  scrollbar: { verticalScrollbarSize: 8, horizontalScrollbarSize: 8 },
  lineNumbers: "on",
  renderWhitespace: "selection",
  bracketPairColorization: { enabled: false },
  guides: { indentation: true, bracketPairs: false },
  wordWrap: "off",
  tabSize: 2,
  insertSpaces: true,
  cursorStyle: "line",
  cursorBlinking: "blink",
  smoothScrolling: false,
  readOnly: false,
  domReadOnly: false,
  accessibilitySupport: "auto",
  ariaLabel: "Lean4 Editor",
  automaticLayout: true,
};

// ===// Auto-save debounce delay (D-08: 1 second)
const AUTO_SAVE_DELAY_MS = 1000;

// ===// Cursor change debounce delay (D-09: 200ms)
const CURSOR_DEBOUNCE_MS = 200;

// ===// initEditor -- initialize lean4monaco and connect to LSP WebSocket
export async function initEditor(container, wsUrl) {
  editorContainer = container;

  leanMonaco = new LeanMonaco();

  // Attach InfoView to its DOM container (rendered by InfoViewIsland in right panel)
  const infoviewEl = document.getElementById("infoview-container");
  if (infoviewEl) {
    leanMonaco.setInfoviewElement(infoviewEl);
  }

  // Register the PhysProof deep space theme before starting
  // monaco global is available after lean4monaco initializes, so we
  // register it in the start callback
  await leanMonaco.start({
    websocket: { url: wsUrl },
  });

  // Register custom theme and apply it after monaco is available
  if (typeof monaco !== "undefined") {
    monaco.editor.defineTheme("physproof-deep-space", PHYSPROOF_THEME);
    monaco.editor.setTheme("physproof-deep-space");
  }
}

// ===// openFile -- open a Lean4 file in the editor
export async function openFile(path, content) {
  // Dispose previous editor if one exists
  if (currentEditor) {
    currentEditor.dispose();
    currentEditor = null;
  }

  currentEditor = new LeanMonacoEditor();

  // Wait for lean4monaco to be fully initialized
  if (leanMonaco && leanMonaco.whenReady) {
    await leanMonaco.whenReady;
  }

  // Start the editor with the file
  await currentEditor.start(editorContainer, path, content);

  // Apply editor options from UI-SPEC
  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (monacoEditor && monacoEditor.updateOptions) {
    monacoEditor.updateOptions(EDITOR_OPTIONS);
  }

  // Register content change listener with auto-save debounce (D-08)
  if (monacoEditor && monacoEditor.onDidChangeModelContent) {
    monacoEditor.onDidChangeModelContent(() => {
      const model = monacoEditor.getModel();
      if (!model) return;
      const value = model.getValue();

      // Notify content change callback immediately
      if (onContentChangeCb) {
        onContentChangeCb(value);
      }

      // Clear existing auto-save timer and set new one (1s debounce)
      if (autoSaveTimer) {
        clearTimeout(autoSaveTimer);
      }
      autoSaveTimer = setTimeout(() => {
        if (onSaveCb && currentFilePath) {
          const currentModel = monacoEditor.getModel();
          const currentValue = currentModel ? currentModel.getValue() : value;
          onSaveCb(currentFilePath, currentValue);
        }
        autoSaveTimer = null;
      }, AUTO_SAVE_DELAY_MS);
    });
  }

  // Register cursor position change listener with 200ms debounce (D-09)
  if (monacoEditor && monacoEditor.onDidChangeCursorPosition) {
    monacoEditor.onDidChangeCursorPosition((e) => {
      if (cursorDebounceTimer) {
        clearTimeout(cursorDebounceTimer);
      }
      cursorDebounceTimer = setTimeout(() => {
        if (onCursorChangeCb) {
          onCursorChangeCb(e.position.lineNumber, e.position.column);
        }
        cursorDebounceTimer = null;
      }, CURSOR_DEBOUNCE_MS);
    });
  }

  currentFilePath = path;
}

// ===// getContent -- return current editor content
export function getContent() {
  if (!currentEditor) return "";
  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) return "";
  const model = monacoEditor.getModel();
  return model ? model.getValue() : "";
}

// ===// setCursorPosition -- move cursor and reveal line
export function setCursorPosition(line, column) {
  if (!currentEditor) return;
  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) return;
  monacoEditor.setPosition({ lineNumber: line, column: column });
  monacoEditor.revealLineInCenter(line);
}

// ===// dispose -- clean up editor and lean4monaco
export function dispose() {
  if (autoSaveTimer) {
    clearTimeout(autoSaveTimer);
    autoSaveTimer = null;
  }
  if (cursorDebounceTimer) {
    clearTimeout(cursorDebounceTimer);
    cursorDebounceTimer = null;
  }
  if (currentEditor) {
    currentEditor.dispose();
    currentEditor = null;
  }
  if (leanMonaco) {
    leanMonaco.dispose();
    leanMonaco = null;
  }
  editorContainer = null;
  onContentChangeCb = null;
  onCursorChangeCb = null;
  onSaveCb = null;
  onDiagnosticsCb = null;
  currentFilePath = null;
}

// ===// registerCallbacks -- store callback functions for Monaco events
export function registerCallbacks(onContentChange, onCursor, onSave, onDiagnostics) {
  onContentChangeCb = onContentChange;
  onCursorChangeCb = onCursor;
  onSaveCb = onSave;
  onDiagnosticsCb = onDiagnostics;
}

// ===// getEditorInstance -- return raw Monaco editor for advanced operations
export function getEditorInstance() {
  if (!currentEditor) return null;
  return currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor || null;
}
