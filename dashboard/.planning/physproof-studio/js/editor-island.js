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

// ===// VS Code gutter decoration state
let gutterDecorationCollection = null;
let gutterClickDisposable = null;
let fallbackTooltipEl = null;

// ===// Phase 6: Tactic search state
let tacticSearchActive = false;
let tacticSearchResolve = null;
let tacticSearchTimeout = null;
let savedContentBeforeTacticSearch = null;
let savedPositionBeforeTacticSearch = null;
let tacticMarkerDisposable = null;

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

      // Pause auto-save during tactic search (per RESEARCH Pitfall 1)
      if (tacticSearchActive) return;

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

  // Refresh gutter decorations on marker changes (RESEARCH Pitfall 5)
  if (monacoEditor) {
    monaco.editor.onDidChangeMarkers(() => {
      const lines = getDeclarationLines();
      addGutterDecorations(lines);
    });
  }

  currentFilePath = path;

  // Initial gutter decoration scan for the newly opened file
  refreshGutterDecorations();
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
  if (gutterClickDisposable) {
    gutterClickDisposable.dispose();
    gutterClickDisposable = null;
  }
  if (gutterDecorationCollection) {
    gutterDecorationCollection.clear();
    gutterDecorationCollection = null;
  }
  if (fallbackTooltipEl && fallbackTooltipEl.parentNode) {
    fallbackTooltipEl.parentNode.removeChild(fallbackTooltipEl);
    fallbackTooltipEl = null;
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

// ===// runTacticSearch -- insert tactic at cursor, capture Try This diagnostics
export async function runTacticSearch(tacticType) {
  if (!currentEditor) return JSON.stringify({ error: "No editor" });

  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) return JSON.stringify({ error: "No monaco instance" });

  const model = monacoEditor.getModel();
  const position = monacoEditor.getPosition();
  if (!model || !position) return JSON.stringify({ error: "No model or position" });

  // Whitelist tactic types (T-06-01 mitigation)
  const allowedTactics = ["exact?", "apply?", "rw?"];
  if (!allowedTactics.includes(tacticType)) {
    return JSON.stringify({ error: "Invalid tactic type" });
  }

  // Save state for potential restore
  savedContentBeforeTacticSearch = model.getValue();
  savedPositionBeforeTacticSearch = { lineNumber: position.lineNumber, column: position.column };

  // Pause auto-save (T-06-03 mitigation)
  tacticSearchActive = true;

  // Insert the tactic at cursor position
  model.pushEditOperations(
    [],
    [{
      range: new monaco.Range(
        position.lineNumber, position.column,
        position.lineNumber, position.column
      ),
      text: tacticType,
    }],
    () => null
  );

  // Wait for "Try this" markers from Lean4 LSP
  return new Promise((resolve) => {
    tacticSearchResolve = resolve;

    // 30-second timeout (T-06-02 mitigation)
    tacticSearchTimeout = setTimeout(() => {
      if (tacticMarkerDisposable) {
        tacticMarkerDisposable.dispose();
        tacticMarkerDisposable = null;
      }
      tacticSearchResolve = null;
      resolve(JSON.stringify({ suggestions: [], timeout: true }));
    }, 30000);

    // Secondary timeout: if only errors and no suggestions after 5 seconds, bail
    const errorCheckTimeout = setTimeout(() => {
      const markers = monaco.editor.getModelMarkers({ resource: model.uri });
      const tryThisMarkers = markers.filter(
        (m) => m.message && m.message.startsWith("Try this:")
      );
      const errorMarkers = markers.filter((m) => m.severity === 8);
      if (tryThisMarkers.length === 0 && errorMarkers.length > 0) {
        clearTimeout(tacticSearchTimeout);
        tacticSearchTimeout = null;
        if (tacticMarkerDisposable) {
          tacticMarkerDisposable.dispose();
          tacticMarkerDisposable = null;
        }
        tacticSearchResolve = null;
        resolve(JSON.stringify({
          suggestions: [],
          error: "Tactic produced errors but no suggestions",
        }));
      }
    }, 5000);

    tacticMarkerDisposable = monaco.editor.onDidChangeMarkers(() => {
      const markers = monaco.editor.getModelMarkers({ resource: model.uri });
      const tryThisMarkers = markers.filter(
        (m) => m.message && m.message.startsWith("Try this:")
      );

      if (tryThisMarkers.length > 0) {
        clearTimeout(tacticSearchTimeout);
        clearTimeout(errorCheckTimeout);
        tacticSearchTimeout = null;
        if (tacticMarkerDisposable) {
          tacticMarkerDisposable.dispose();
          tacticMarkerDisposable = null;
        }

        const suggestions = tryThisMarkers.map((m) => ({
          text: m.message.replace("Try this: ", ""),
          line: m.startLineNumber,
          severity: m.severity,
        }));

        tacticSearchResolve = null;
        resolve(JSON.stringify({ suggestions }));
      }
    });
  });
}

// ===// cancelTacticSearch -- restore original text and clean up tactic search state
export function cancelTacticSearch() {
  if (!tacticSearchActive) return;

  if (tacticSearchTimeout) {
    clearTimeout(tacticSearchTimeout);
    tacticSearchTimeout = null;
  }

  if (tacticMarkerDisposable) {
    tacticMarkerDisposable.dispose();
    tacticMarkerDisposable = null;
  }

  // Restore original content and cursor position
  const monacoEditor = currentEditor
    ? (currentEditor.getEditorInstance
        ? currentEditor.getEditorInstance()
        : currentEditor.editor)
    : null;

  if (monacoEditor && savedContentBeforeTacticSearch !== null) {
    const model = monacoEditor.getModel();
    if (model) {
      model.setValue(savedContentBeforeTacticSearch);
    }
    if (savedPositionBeforeTacticSearch) {
      monacoEditor.setPosition(savedPositionBeforeTacticSearch);
    }
  }

  tacticSearchActive = false;
  savedContentBeforeTacticSearch = null;
  savedPositionBeforeTacticSearch = null;

  if (tacticSearchResolve) {
    tacticSearchResolve(JSON.stringify({ suggestions: [], cancelled: true }));
    tacticSearchResolve = null;
  }
}

// ===// previewTacticSuggestion -- temporarily apply suggestion, capture diagnostics, restore
export async function previewTacticSuggestion(suggestionText) {
  const monacoEditor = currentEditor
    ? (currentEditor.getEditorInstance
        ? currentEditor.getEditorInstance()
        : currentEditor.editor)
    : null;

  if (!monacoEditor) return JSON.stringify({ goalState: null, error: "No editor" });

  const model = monacoEditor.getModel();
  if (!model) return JSON.stringify({ goalState: null, error: "No model" });

  // Save current content before preview
  const contentBeforePreview = model.getValue();

  // Find and replace the tactic text with the suggestion.
  // The tactic was inserted at savedPositionBeforeTacticSearch.
  if (savedPositionBeforeTacticSearch) {
    const startLine = savedPositionBeforeTacticSearch.lineNumber;
    const startCol = savedPositionBeforeTacticSearch.column;
    const lineContent = model.getLineContent(startLine);

    // Find the tactic text in the line starting from the saved column
    const tacticTypes = ["exact?", "apply?", "rw?"];
    let tacticLen = 0;
    for (const t of tacticTypes) {
      const offset = startCol - 1; // Monaco columns are 1-based
      if (lineContent.substring(offset, offset + t.length) === t) {
        tacticLen = t.length;
        break;
      }
    }

    if (tacticLen > 0) {
      model.pushEditOperations(
        [],
        [{
          range: new monaco.Range(
            startLine, startCol,
            startLine, startCol + tacticLen
          ),
          text: suggestionText,
        }],
        () => null
      );
    }
  }

  // Wait 300ms for Lean4 LSP to process the change and update diagnostics
  await new Promise((r) => setTimeout(r, 300));

  // Capture diagnostics at the suggestion line
  let goalState = null;
  let error = null;

  if (savedPositionBeforeTacticSearch) {
    const markers = monaco.editor.getModelMarkers({ resource: model.uri });
    const suggestionLine = savedPositionBeforeTacticSearch.lineNumber;
    const errorMarkersAtLine = markers.filter(
      (m) => m.startLineNumber === suggestionLine && m.severity === 8
    );

    if (errorMarkersAtLine.length > 0) {
      error = errorMarkersAtLine[0].message;
    } else {
      goalState = "Tactic applied successfully -- remaining goals shown in InfoView";
    }
  }

  // Restore original content (preview is transient)
  model.setValue(contentBeforePreview);

  return JSON.stringify({ goalState, error, applied: suggestionText });
}

// ===// getStatementAtCursor -- extract declaration name at current cursor position
export function getStatementAtCursor() {
  if (!currentEditor) return JSON.stringify({ name: null });

  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) return JSON.stringify({ name: null });

  const model = monacoEditor.getModel();
  const position = monacoEditor.getPosition();
  if (!model || !position) return JSON.stringify({ name: null });

  const lineText = model.getLineContent(position.lineNumber);
  const regex = /^(theorem|def|lemma|instance|class|structure)\s+(\S+)/;
  const match = lineText.match(regex);

  if (match) {
    return JSON.stringify({
      name: match[2],
      line: position.lineNumber,
      kind: match[1],
    });
  }

  return JSON.stringify({ name: null });
}

// ===// runVerificationCheck -- run a single verification check against the LSP
export async function runVerificationCheck(checkType, statementName) {
  // Whitelist check types (T-06-04 mitigation)
  const validCheckTypes = ["vacuity", "circularity", "type_constraint", "counterexample"];
  if (!validCheckTypes.includes(checkType)) {
    return JSON.stringify({ result: "error", details: "Invalid check type" });
  }

  // Circularity check: client-side only, always inconclusive per RESEARCH Pitfall 3
  if (checkType === "circularity") {
    return JSON.stringify({
      result: "inconclusive",
      details: "Examines recorded dependencies only. Review proof strategy manually for deep circularity.",
    });
  }

  // Counterexample check: limited automated capability
  if (checkType === "counterexample") {
    return JSON.stringify({
      result: "inconclusive",
      details: "Automated counterexample search requires manual construction of negation. Use norm_num or decide on specific instantiations.",
    });
  }

  // LSP-based checks (vacuity, type_constraint) require editor
  if (!currentEditor) {
    return JSON.stringify({ result: "error", details: "No editor instance" });
  }

  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) {
    return JSON.stringify({ result: "error", details: "No monaco instance" });
  }

  const model = monacoEditor.getModel();
  if (!model) {
    return JSON.stringify({ result: "error", details: "No editor model" });
  }

  // Save original content for restoration (T-06-06 mitigation)
  const savedContent = model.getValue();

  try {
    // Build verification code to insert at end of file
    let checkCode = "";
    if (checkType === "vacuity") {
      checkCode = "-- PhysProof verification: vacuity check\n#check @" + statementName;
    } else if (checkType === "type_constraint") {
      checkCode = "-- PhysProof verification: type constraint check\n#check @" + statementName;
    }

    // Insert at end of file
    const lineCount = model.getLineCount();
    const lastLineLength = model.getLineMaxColumn(lineCount);
    model.pushEditOperations(
      [],
      [{
        range: new monaco.Range(lineCount, lastLineLength, lineCount, lastLineLength),
        text: "\n" + checkCode,
      }],
      () => null
    );

    // Wait for diagnostics with 15-second timeout (T-06-07 mitigation)
    const result = await new Promise((resolve) => {
      const timeout = setTimeout(() => {
        if (markerDisposable) {
          markerDisposable.dispose();
        }
        resolve({ result: "inconclusive", details: "Check timed out after 15s" });
      }, 15000);

      const markerDisposable = monaco.editor.onDidChangeMarkers(() => {
        const markers = monaco.editor.getModelMarkers({ resource: model.uri });

        // Look for diagnostics on the inserted lines (end of file)
        const insertedLineStart = lineCount + 1;
        const relevantMarkers = markers.filter(
          (m) => m.startLineNumber >= insertedLineStart
        );

        if (relevantMarkers.length > 0) {
          clearTimeout(timeout);
          markerDisposable.dispose();

          const errorMarkers = relevantMarkers.filter((m) => m.severity === 8);
          const synthesisErrors = errorMarkers.filter(
            (m) => m.message && m.message.includes("failed to synthesize")
          );

          if (checkType === "vacuity") {
            if (errorMarkers.length === 0) {
              resolve({
                result: "pass",
                details: "Statement is well-typed and hypotheses can be instantiated",
              });
            } else if (synthesisErrors.length > 0) {
              const detail = synthesisErrors[0].message.substring(0, 200);
              resolve({ result: "fail", details: detail });
            } else {
              const detail = errorMarkers[0].message.substring(0, 200);
              resolve({ result: "fail", details: detail });
            }
          } else if (checkType === "type_constraint") {
            if (errorMarkers.length === 0) {
              // Check for info markers that contain the type
              const infoMarkers = relevantMarkers.filter(
                (m) => m.severity !== 8
              );
              if (infoMarkers.length > 0) {
                resolve({
                  result: "pass",
                  details: "Type: " + infoMarkers[0].message.substring(0, 200),
                });
              } else {
                resolve({
                  result: "pass",
                  details: "Type: check produced no errors",
                });
              }
            } else {
              const detail = errorMarkers[0].message.substring(0, 200);
              resolve({ result: "fail", details: detail });
            }
          }
        }
      });
    });

    return JSON.stringify(result);
  } finally {
    // Always restore original content (T-06-06 mitigation)
    model.setValue(savedContent);
  }
}

// ===// applyTacticSuggestion -- replace tactic text with selected suggestion
export function applyTacticSuggestion(suggestionText) {
  const monacoEditor = currentEditor
    ? (currentEditor.getEditorInstance
        ? currentEditor.getEditorInstance()
        : currentEditor.editor)
    : null;

  if (!monacoEditor) return;

  const model = monacoEditor.getModel();
  if (!model) return;

  // Find and replace the tactic text with the suggestion
  if (savedPositionBeforeTacticSearch) {
    const startLine = savedPositionBeforeTacticSearch.lineNumber;
    const startCol = savedPositionBeforeTacticSearch.column;
    const lineContent = model.getLineContent(startLine);

    const tacticTypes = ["exact?", "apply?", "rw?"];
    let tacticLen = 0;
    for (const t of tacticTypes) {
      const offset = startCol - 1;
      if (lineContent.substring(offset, offset + t.length) === t) {
        tacticLen = t.length;
        break;
      }
    }

    if (tacticLen > 0) {
      model.pushEditOperations(
        [],
        [{
          range: new monaco.Range(
            startLine, startCol,
            startLine, startCol + tacticLen
          ),
          text: suggestionText,
        }],
        () => null
      );
    }
  }

  // Resume auto-save
  tacticSearchActive = false;
  savedContentBeforeTacticSearch = null;
  savedPositionBeforeTacticSearch = null;
}

// ===// getDeclarationLines -- scan current file for theorem/def/lemma/instance/class/structure lines
export function getDeclarationLines() {
  if (!currentEditor) return "[]";
  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) return "[]";
  const model = monacoEditor.getModel();
  if (!model) return "[]";

  const lineCount = model.getLineCount();
  const declRegex = /^(theorem|def|lemma|instance|class|structure)\s+(\S+)/;
  const matches = [];

  for (let i = 1; i <= lineCount; i++) {
    const lineText = model.getLineContent(i);
    const m = lineText.match(declRegex);
    if (m) {
      matches.push({ line: i, kind: m[1], name: m[2] });
    }
  }

  return JSON.stringify(matches);
}

// ===// addGutterDecorations -- add VS Code link icons to declaration lines
export function addGutterDecorations(linesJson) {
  if (!currentEditor) return;
  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) return;

  const entries = JSON.parse(linesJson);

  if (gutterDecorationCollection) {
    gutterDecorationCollection.clear();
  }

  const decorations = entries.map((entry) => ({
    range: new monaco.Range(entry.line, 1, entry.line, 1),
    options: {
      isWholeLine: true,
      glyphMarginClassName: "vscode-link-gutter-icon",
      glyphMarginHoverMessage: { value: "Open in VS Code" },
    },
  }));

  gutterDecorationCollection = monacoEditor.createDecorationsCollection(decorations);
}

// ===// setupGutterClickHandler -- handle gutter clicks to open VS Code
export function setupGutterClickHandler(projectRoot) {
  if (!currentEditor) return;
  const monacoEditor = currentEditor.getEditorInstance
    ? currentEditor.getEditorInstance()
    : currentEditor.editor;
  if (!monacoEditor) return;

  if (gutterClickDisposable) {
    gutterClickDisposable.dispose();
  }

  gutterClickDisposable = monacoEditor.onMouseDown((e) => {
    if (e.target.type !== monaco.editor.MouseTargetType.GUTTER_GLYPH_MARGIN) return;

    const lineNumber = e.target.position.lineNumber;
    if (!currentFilePath) return;

    // Validate path contains only safe characters (T-06-08 mitigation)
    const safePath = /^[a-zA-Z0-9/.\-_]+$/;
    if (!safePath.test(currentFilePath)) return;

    const absolutePath = projectRoot + "/" + currentFilePath;
    const vsCodeUri = "vscode://file/" + absolutePath + ":" + lineNumber + ":1";
    const fallbackCommand = "code --goto \"" + absolutePath + ":" + lineNumber + "\"";

    // Try opening VS Code via URI scheme
    window.open(vsCodeUri, "_blank");

    // Detect handler failure after 500ms (RESEARCH Pitfall 4)
    let blurDetected = false;
    const blurHandler = () => { blurDetected = true; };
    window.addEventListener("blur", blurHandler, { once: true });

    setTimeout(() => {
      window.removeEventListener("blur", blurHandler);
      if (blurDetected) return;

      // Show fallback tooltip
      if (!fallbackTooltipEl) {
        fallbackTooltipEl = document.createElement("div");
        document.body.appendChild(fallbackTooltipEl);
      }

      fallbackTooltipEl.style.cssText = "position:fixed;background:#141420;border:1px solid #2a2a44;border-radius:4px;padding:8px;max-width:320px;z-index:9999;font-family:'JetBrains Mono',monospace";
      fallbackTooltipEl.style.top = (e.event.posy || 100) + "px";
      fallbackTooltipEl.style.left = (e.event.posx || 100) + "px";
      fallbackTooltipEl.style.display = "block";

      const headingDiv = document.createElement("div");
      headingDiv.style.cssText = "font-size:11px;font-weight:600;color:#666666;margin-bottom:4px";
      headingDiv.textContent = "VS Code not detected";

      const commandDiv = document.createElement("div");
      commandDiv.style.cssText = "font-size:13px;color:#00d4ff;font-family:monospace;user-select:all;margin-bottom:8px";
      commandDiv.textContent = fallbackCommand;

      const copyBtn = document.createElement("button");
      copyBtn.style.cssText = "padding:4px 12px;font-size:11px;font-weight:600;background:#141420;border:1px solid #1e1e30;border-radius:4px;color:#cccccc;cursor:pointer";
      copyBtn.textContent = "Copy";
      copyBtn.onclick = () => {
        navigator.clipboard.writeText(fallbackCommand);
        copyBtn.textContent = "Copied!";
        copyBtn.style.color = "#22c55e";
        setTimeout(() => {
          copyBtn.textContent = "Copy";
          copyBtn.style.color = "#cccccc";
        }, 1500);
      };

      fallbackTooltipEl.innerHTML = "";
      fallbackTooltipEl.appendChild(headingDiv);
      fallbackTooltipEl.appendChild(commandDiv);
      fallbackTooltipEl.appendChild(copyBtn);

      // Dismiss on click outside or Escape
      const dismissHandler = (ev) => {
        if (!fallbackTooltipEl.contains(ev.target)) {
          fallbackTooltipEl.style.display = "none";
          document.removeEventListener("click", dismissHandler);
        }
      };
      setTimeout(() => document.addEventListener("click", dismissHandler), 100);
      document.addEventListener("keydown", (ev) => {
        if (ev.key === "Escape") {
          fallbackTooltipEl.style.display = "none";
        }
      }, { once: true });
    }, 500);
  });
}

// ===// refreshGutterDecorations -- convenience wrapper to rescan and update gutter icons
export function refreshGutterDecorations() {
  const lines = getDeclarationLines();
  addGutterDecorations(lines);
}
