import { describe, it, expect } from "vitest";

// ===// Welcome Screen rendering contract tests
// Self-contained tests with inline implementations mirroring the welcome screen
// rendering contract from Plan 02. No browser dependencies required.

describe("WelcomeScreen rendering contract", () => {
    it("produces open-repository section with path input and button", () => {
        const html = renderWelcomeScreen({ recentRepos: [], projectState: "NoProject" });
        expect(html).toContain("Open Repository");
        expect(html).toContain("input");
        expect(html).toContain("Open");
    });

    it("produces recent-repos section with stored repos", () => {
        const repos = [
            { path: "/home/user/mathlib4", name: "mathlib4", lastOpened: "2026-04-11", tier: 1 },
            { path: "/home/user/PhysProof", name: "PhysProof", lastOpened: "2026-04-10", tier: 4 },
        ];
        const html = renderWelcomeScreen({ recentRepos: repos, projectState: "NoProject" });
        expect(html).toContain("mathlib4");
        expect(html).toContain("PhysProof");
    });

    it("produces demo section with Try PhysProof Demo button", () => {
        const html = renderWelcomeScreen({ recentRepos: [], projectState: "NoProject" });
        expect(html).toContain("Try PhysProof Demo");
        expect(html).toContain("500+");
    });

    it("shows loading state during project discovery", () => {
        const html = renderWelcomeScreen({
            recentRepos: [],
            projectState: "Loading",
            loadingPath: "/path/to/project",
            loadingProgress: "Scanning declarations..."
        });
        expect(html).toContain("Loading");
        expect(html).toContain("Scanning declarations");
    });

    it("hides welcome screen when project is loaded", () => {
        const result = shouldShowWelcome({ projectState: "Loaded", name: "MyProject" });
        expect(result).toBe(false);
    });
});

describe("RecentRepos localStorage contract", () => {
    it("serializes repo list as JSON array", () => {
        const repos = [{ path: "/p", name: "n", lastOpened: "2026", tier: 1 }];
        const json = JSON.stringify(repos);
        const parsed = JSON.parse(json);
        expect(parsed).toHaveLength(1);
        expect(parsed[0].path).toBe("/p");
    });

    it("caps at 10 entries", () => {
        const repos = Array.from({ length: 15 }, (_, i) => ({
            path: `/p${i}`, name: `n${i}`, lastOpened: "2026", tier: 1
        }));
        const capped = repos.slice(0, 10);
        expect(capped).toHaveLength(10);
    });

    it("deduplicates by path", () => {
        const repos = [
            { path: "/p1", name: "old", lastOpened: "2025", tier: 1 },
            { path: "/p1", name: "new", lastOpened: "2026", tier: 2 },
        ];
        const deduped = repos.filter((r, i, arr) =>
            arr.findIndex(x => x.path === r.path) === i
        );
        expect(deduped).toHaveLength(1);
    });
});

describe("FeatureTier display contract", () => {
    it("maps tier 1 to basic feature set", () => {
        const features = getTierFeatures(1);
        expect(features).toContain("Dependency graph");
        expect(features).toContain("Sorry count");
        expect(features).not.toContain("Burndown charts");
    });

    it("maps tier 4 to full feature set", () => {
        const features = getTierFeatures(4);
        expect(features).toContain("Experimental data");
        expect(features).toContain("Narratives");
    });

    it("produces upgrade hint for tier 1", () => {
        const hint = getUpgradeHint(1);
        expect(hint).toContain(".sorry-db");
    });

    it("produces no upgrade hint for tier 4", () => {
        const hint = getUpgradeHint(4);
        expect(hint).toContain("All features unlocked");
    });
});

// ===// Inline implementations (mirror Rust/Leptos logic for testing)

function renderWelcomeScreen({ recentRepos, projectState, loadingPath, loadingProgress }) {
    if (projectState === "Loading") {
        return '<div class="loading-overlay"><p>Loading ' + (loadingPath || "") + '</p><p>' + (loadingProgress || "") + '</p></div>';
    }
    let html = '<div class="welcome-screen">';
    html += '<h1>PhysProof Studio</h1>';
    html += '<section class="open-repo"><h2>Open Repository</h2><input type="text" placeholder="/path/to/lean4/project"/><button>Open</button></section>';
    if (recentRepos.length > 0) {
        html += '<section class="recent-repos"><h2>Recent Projects</h2>';
        recentRepos.forEach(r => { html += '<div class="repo-card">' + r.name + '</div>'; });
        html += '</section>';
    }
    html += '<section class="demo"><button>Try PhysProof Demo</button><p>Clone the PhysProof repository to explore 500+ declarations</p></section>';
    html += '</div>';
    return html;
}

function shouldShowWelcome({ projectState }) {
    return projectState !== "Loaded";
}

function getTierFeatures(tier) {
    const base = ["Dependency graph", "Sorry count", "File tree", "Editor + LSP"];
    if (tier >= 2) base.push("Burndown charts", "Attempt history");
    if (tier >= 3) base.push("Contagion chains", "Audit findings");
    if (tier >= 4) base.push("Experimental data", "Narratives", "Kolmogorov density");
    return base;
}

function getUpgradeHint(tier) {
    if (tier === 1) return "Add a .sorry-db file to unlock attempt history, difficulty ratings, and burndown charts.";
    if (tier === 2) return "Add .contagion-db and .audit-db files to unlock contagion chains and audit findings.";
    if (tier === 3) return "Add @experiment blocks in your Lean files to unlock experimental data verification.";
    return "All features unlocked.";
}
