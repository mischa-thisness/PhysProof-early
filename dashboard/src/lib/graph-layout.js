// Client-side graph layout and node building
// Note: Graph layout functions run in the browser's <script> block (shell.js).
//
// Data and functions defined in client-side JS:
//   - NODE_LAYOUT: {id: {x, y}} coordinate map for graph node positions
//   - FALLBACK_NODES: array of planned/default nodes not yet in API data
//   - buildNodes(apiNodes, sorrys): merge API data with fallbacks, build edges
//   - mergeApiData(sorrys): update node sorry counts from API
//   - getNodeStyle(node): return fill/stroke colors for a node based on status
//   - CRITICAL_PATH: array of node ids on the main critical path
//   - CRITICAL_PATH_ITFROMBIT: array of node ids on the It-from-Bit path

export const CLIENT_GRAPH_LAYOUT_DOC = 'See shell.js <script> block for client-side graph layout';
