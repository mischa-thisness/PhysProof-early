// Client-side application state
// Note: The mutable state (appData, NODES, EDGES, selectedNode, currentView, etc.)
// lives in the browser's <script> block inside the SPA HTML template (shell.js).
// This file exists as a reference for the state variables used by the dashboard.
//
// State variables defined in client-side JS:
//   - appData: fetched API response (sorry_db, sessions, events, etc.)
//   - NODES: array of graph node objects (built from API + fallback data)
//   - NODE_MAP: id -> node lookup
//   - EDGES: array of {from, to} edge objects
//   - selectedNode: currently selected graph node id (or null)
//   - currentView: 'graph' | 'live' | 'learn'
//   - searchActive: boolean for search overlay state

export const CLIENT_STATE_DOC = 'See shell.js <script> block for client-side state';
