pub mod layout;
pub mod tabs;
pub mod sidebar;
pub mod status_bar;
pub mod placeholder;
pub mod dashboard;  // Phase 2: proof dashboard components
pub mod graph;      // Phase 3: dependency graph components
pub mod editor;     // Phase 5: Lean4 editor components
pub mod agent;      // Phase 7: AI agent chat components
pub mod welcome;    // Phase 9: welcome screen and onboarding

pub use agent::AgentPanel;
pub use welcome::WelcomeScreen;
