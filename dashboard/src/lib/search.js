// Client-side search — NAVIGATION MAP.
// Lives in ../html/shell.js HTML_BODY <script> (stringified, not modules).
//
// Two independent search systems:
//   1. Graph control-bar filter-search (dim-not-hide):
//        onGraphSearchInput(v)        ~11877 — 90ms debounce -> GRAPH_SEARCH
//        _applyGraphFilterOpacity()   ~11803 — substring match over
//                                     label+id+file+cluster+ref; fades non-matches;
//                                     also integrates filters + hover fisheye
//        clearGraphSearch()           ~11884
//   2. Semantic server search (detail-panel, /api/search):
//        performSearch(query)         ~10496
//        showSearchResults(results)   ~10427
//        navigateToSearchFile(...)    ~10470
//        openCommandPalette()         ~10525 — Cmd-K palette

export const CLIENT_SEARCH_DOC = 'Navigation map only — search lives in shell.js HTML_BODY <script>.';
