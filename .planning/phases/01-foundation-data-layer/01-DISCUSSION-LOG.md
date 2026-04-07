# Phase 1: Foundation & Data Layer - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-04-07
**Phase:** 01-foundation-data-layer
**Areas discussed:** Workspace layout, Navigation model, Data refresh, Theme references, Docker topology, Data persistence, Repo structure, Dev workflow

---

## Workspace Layout

| Option | Description | Selected |
|--------|-------------|----------|
| IDE-style panels | Resizable panels: sidebar + main + bottom + right. Like VS Code. | ✓ |
| Dashboard grid | Configurable widget grid like Grafana | |
| Cinematic splits | Full-bleed main with collapsible sidebars like Bloomberg | |

**User's choice:** IDE-style panels
**Notes:** None

| Option | Description | Selected |
|--------|-------------|----------|
| Dependency graph | Graph front and center, everything else secondary | |
| Dashboard overview | Metrics summary as landing, graph one click away | |
| Split view | Graph + metrics both visible simultaneously | ✓ |

**User's choice:** Split view — graph and metrics both visible on first load

| Option | Description | Selected |
|--------|-------------|----------|
| Drag to resize | Draggable dividers, positions remembered | |
| Preset layouts | 2-3 fixed layouts to switch between | |
| Both | Presets as starting points, then drag to customize | ✓ |

**User's choice:** Both — presets + drag customization

---

## Navigation Model

| Option | Description | Selected |
|--------|-------------|----------|
| Tabbed workspace | Tabs across top of main panel | ✓ |
| Panel swapping | Any panel slot holds any view, drag-based | |
| Sidebar nav + routes | VS Code activity bar style | |

**User's choice:** Tabbed workspace

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, deep-linkable | URL paths per view, bookmarkable | |
| No, SPA state | Single URL, all state in memory | ✓ |

**User's choice:** SPA state, no URL routing

---

## Data Refresh

| Option | Description | Selected |
|--------|-------------|----------|
| Real-time (<1s) | File system watcher, immediate re-parse | ✓ |
| Near-real-time (5s) | Poll every 5 seconds | |
| On-demand | Manual refresh button | |

**User's choice:** Real-time (<1s)

| Option | Description | Selected |
|--------|-------------|----------|
| Read-only | Studio reads existing DB files only | |
| Auto-regenerate | Studio triggers DB regeneration on .lean changes | ✓ |
| Both (toggle) | Default read-only with manual regenerate button | |

**User's choice:** Auto-regenerate

---

## Theme References

| Option | Description | Selected |
|--------|-------------|----------|
| Deep space | Dark backgrounds (#0a0a0f), neon accents (cyan, magenta, green) | ✓ |
| Warm terminal | Dark gray, warm amber/gold accents | |
| Cool professional | Slate/charcoal, blue/teal accents | |

**User's choice:** Deep space

| Option | Description | Selected |
|--------|-------------|----------|
| NASA/SpaceX mission control | Dense data, status boards, live telemetry | ✓ |
| Grafana dashboards | Clean metric panels, organized grid | |
| Bloomberg terminal | Maximally dense, every pixel has data | |

**User's choice:** NASA/SpaceX mission control

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, existing scheme | Green/blue/red/yellow/gray from PhysProof | ✓ |
| Neon variant | Same states with deep-space neon colors | |

**User's choice:** Existing PhysProof 5-state scheme

---

## Docker Topology

| Option | Description | Selected |
|--------|-------------|----------|
| Shared volume | All 3 services mount same host directory | ✓ |
| Axum owns files | Only Axum mounts host, others use API | |

**User's choice:** Shared volume

| Option | Description | Selected |
|--------|-------------|----------|
| Single compose | One docker-compose.yml with env vars | ✓ |
| Compose override | Base + dev override files | |

**User's choice:** Single compose

---

## Data Persistence

| Option | Description | Selected |
|--------|-------------|----------|
| SQLite | Single .db file | |
| JSON files | Match PhysProof pattern | |
| Both | JSON for PhysProof data, SQLite for Studio state | ✓ |

**User's choice:** Both

| Option | Description | Selected |
|--------|-------------|----------|
| In project dir | .physproof-studio.db alongside Lean project | ✓ |
| XDG data dir | ~/.local/share/physproof-studio/ | |
| Docker volume | Named Docker volume | |

**User's choice:** In project dir

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, import | Parse session journals for historical data | ✓ |
| No, fresh start | Track only new activity | |
| Future phase | Defer import | |

**User's choice:** Yes, import existing journals

| Option | Description | Selected |
|--------|-------------|----------|
| Gitignored | Local-only | |
| Tracked | Travels with repo | ✓ |
| Selective | Track prefs, gitignore cache | |

**User's choice:** Tracked in git

| Option | Description | Selected |
|--------|-------------|----------|
| Shell out | Call existing Python/Make scripts | |
| Rewrite in Rust | Reimplement DB generation natively | ✓ |
| Shell out now, Rust later | Phased approach | |

**User's choice:** Rewrite in Rust — no Python dependency

---

## Repo Structure

| Option | Description | Selected |
|--------|-------------|----------|
| Multi-crate workspace | Separate crates per concern | |
| Two crates | Server + web | |
| Single crate | Feature flags for server/client | ✓ |

**User's choice:** Single crate with feature flags

| Option | Description | Selected |
|--------|-------------|----------|
| npm workspace | Separate js/ directory | |
| CDN imports | Load at runtime from CDN | |
| Vendored | Check into repo | |
| You decide | Claude's discretion | ✓ |

**User's choice:** Claude's discretion on JS dependency management

---

## Dev Workflow

| Option | Description | Selected |
|--------|-------------|----------|
| Trunk | Standard Leptos CSR build tool | ✓ |
| cargo-leptos | Official tool, supports SSR+CSR | |

**User's choice:** Trunk

| Option | Description | Selected |
|--------|-------------|----------|
| Docker always | Even dev uses Docker Compose | ✓ |
| Cargo for UI, Docker for services | Native UI iteration | |

**User's choice:** Docker always

---

## Claude's Discretion

- Exact panel dimensions and default split ratios
- CSS approach (Tailwind, custom, utility classes)
- File watcher implementation details
- JS dependency management strategy
- Trunk configuration details
- Health check configuration for Docker services

## Deferred Ideas

None — discussion stayed within phase scope
