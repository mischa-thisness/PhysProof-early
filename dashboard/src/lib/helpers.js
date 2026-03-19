// Client-side helper functions
// Note: These functions run in the browser's <script> block (shell.js).
// This file documents them for developer reference.
//
// Functions defined in client-side JS:
//   - relTime(iso): relative time formatting ("2h 15m ago")
//   - esc(s): HTML entity escaping
//   - renderInline(s): inline markdown rendering (bold, links)
//   - fmtDuration(ms): format milliseconds as human-readable duration
//   - toggleJournal(sid): toggle journal entry open/closed
//   - showSessionModal(idx): open session detail modal

export const CLIENT_HELPERS_DOC = 'See shell.js <script> block for client-side helpers';
