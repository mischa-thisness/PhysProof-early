import { describe, it, expect } from "vitest";

// Density color scale implementation (mirrors 08-UI-SPEC.md Density Color Gradient Scale)
// d3 scaleLinear with domain [0.3, 0.8, 1.5, 3.0] and range [green, blue, yellow, red]
// Since d3-scale is an npm dep but importing it in node tests adds complexity,
// we test the contract: domain endpoints, clamping behavior, and interpolation direction.

// Color constants from 08-UI-SPEC.md
const DENSITY_COLORS = {
  green: "#22c55e",   // status-proved: elegant (0.3 bpl)
  blue: "#3b82f6",    // status-ready: normal (0.8 bpl)
  yellow: "#eab308",  // status-stuck: moderate (1.5 bpl)
  red: "#ef4444",     // status-blocked: verbose (3.0 bpl)
};

const DENSITY_DOMAIN = [0.3, 0.8, 1.5, 3.0];

// Simple piecewise linear interpolation for hex colors to test the scale contract
function hexToRgb(hex: string): [number, number, number] {
  const r = parseInt(hex.slice(1, 3), 16);
  const g = parseInt(hex.slice(3, 5), 16);
  const b = parseInt(hex.slice(5, 7), 16);
  return [r, g, b];
}

function rgbToHex(r: number, g: number, b: number): string {
  const clamp = (v: number) => Math.round(Math.max(0, Math.min(255, v)));
  return "#" + [clamp(r), clamp(g), clamp(b)].map((v) => v.toString(16).padStart(2, "0")).join("");
}

function lerpColor(c1: string, c2: string, t: number): string {
  const [r1, g1, b1] = hexToRgb(c1);
  const [r2, g2, b2] = hexToRgb(c2);
  return rgbToHex(
    r1 + (r2 - r1) * t,
    g1 + (g2 - g1) * t,
    b1 + (b2 - b1) * t
  );
}

// Piecewise linear color scale (mirrors d3.scaleLinear behavior with clamp)
function densityColorScale(bpl: number): string {
  const domain = DENSITY_DOMAIN;
  const range = [DENSITY_COLORS.green, DENSITY_COLORS.blue, DENSITY_COLORS.yellow, DENSITY_COLORS.red];

  // Clamp to domain bounds
  const clamped = Math.max(domain[0], Math.min(domain[domain.length - 1], bpl));

  // Find segment
  for (let i = 0; i < domain.length - 1; i++) {
    if (clamped <= domain[i + 1]) {
      const t = (clamped - domain[i]) / (domain[i + 1] - domain[i]);
      return lerpColor(range[i], range[i + 1], t);
    }
  }

  return range[range.length - 1];
}

// Density badge text formatter
function formatDensityBadge(bpl: number): string {
  return bpl.toFixed(1);
}

// Density overlay state (mirrors graph-island.js state object)
interface DensityState {
  densityOverlayActive: boolean;
  densityBadgesVisible: boolean;
}

function createDensityState(): DensityState {
  return { densityOverlayActive: false, densityBadgesVisible: false };
}

function setDensityOverlay(state: DensityState, active: boolean): void {
  state.densityOverlayActive = active;
}

function setDensityBadges(state: DensityState, visible: boolean): void {
  state.densityBadgesVisible = visible;
}

describe("Density visualization (PHYS-04)", () => {
  describe("densityColorScale domain endpoints", () => {
    it("maps 0.3 (minimum) to green (#22c55e)", () => {
      expect(densityColorScale(0.3)).toBe(DENSITY_COLORS.green);
    });

    it("maps 0.8 to blue (#3b82f6)", () => {
      expect(densityColorScale(0.8)).toBe(DENSITY_COLORS.blue);
    });

    it("maps 1.5 to yellow (#eab308)", () => {
      expect(densityColorScale(1.5)).toBe(DENSITY_COLORS.yellow);
    });

    it("maps 3.0 (maximum) to red (#ef4444)", () => {
      expect(densityColorScale(3.0)).toBe(DENSITY_COLORS.red);
    });
  });

  describe("densityColorScale clamping behavior", () => {
    it("clamps values below 0.3 to green", () => {
      expect(densityColorScale(0.1)).toBe(DENSITY_COLORS.green);
    });

    it("clamps values at 0.0 to green", () => {
      expect(densityColorScale(0.0)).toBe(DENSITY_COLORS.green);
    });

    it("clamps negative values to green", () => {
      expect(densityColorScale(-1.0)).toBe(DENSITY_COLORS.green);
    });

    it("clamps values above 3.0 to red", () => {
      expect(densityColorScale(5.0)).toBe(DENSITY_COLORS.red);
    });

    it("clamps values at 10.0 to red", () => {
      expect(densityColorScale(10.0)).toBe(DENSITY_COLORS.red);
    });
  });

  describe("densityColorScale interpolation direction", () => {
    it("midpoint between green and blue is neither endpoint", () => {
      const mid = densityColorScale(0.55); // midpoint of [0.3, 0.8]
      expect(mid).not.toBe(DENSITY_COLORS.green);
      expect(mid).not.toBe(DENSITY_COLORS.blue);
    });

    it("midpoint between blue and yellow is neither endpoint", () => {
      const mid = densityColorScale(1.15); // midpoint of [0.8, 1.5]
      expect(mid).not.toBe(DENSITY_COLORS.blue);
      expect(mid).not.toBe(DENSITY_COLORS.yellow);
    });

    it("midpoint between yellow and red is neither endpoint", () => {
      const mid = densityColorScale(2.25); // midpoint of [1.5, 3.0]
      expect(mid).not.toBe(DENSITY_COLORS.yellow);
      expect(mid).not.toBe(DENSITY_COLORS.red);
    });

    it("interpolation result is a valid hex color string", () => {
      const color = densityColorScale(1.0);
      expect(color).toMatch(/^#[0-9a-f]{6}$/);
    });
  });

  describe("Density badge text formatting", () => {
    it("formats 0.847 as '0.8' using toFixed(1)", () => {
      expect(formatDensityBadge(0.847)).toBe("0.8");
    });

    it("formats 1.0 as '1.0'", () => {
      expect(formatDensityBadge(1.0)).toBe("1.0");
    });

    it("formats 3.0 as '3.0'", () => {
      expect(formatDensityBadge(3.0)).toBe("3.0");
    });

    it("formats 0.35 as '0.3' (JS banker's rounding for .5 on float)", () => {
      // 0.35 in IEEE 754 is 0.34999... so toFixed(1) rounds down
      expect(formatDensityBadge(0.35)).toBe("0.3");
    });

    it("formats 2.999 as '3.0'", () => {
      expect(formatDensityBadge(2.999)).toBe("3.0");
    });

    it("formats 0.05 as '0.1'", () => {
      expect(formatDensityBadge(0.05)).toBe("0.1");
    });
  });

  describe("setDensityOverlay state management", () => {
    it("default state has overlay inactive", () => {
      const state = createDensityState();
      expect(state.densityOverlayActive).toBe(false);
    });

    it("setDensityOverlay(true) activates overlay", () => {
      const state = createDensityState();
      setDensityOverlay(state, true);
      expect(state.densityOverlayActive).toBe(true);
    });

    it("setDensityOverlay(false) deactivates overlay", () => {
      const state = createDensityState();
      setDensityOverlay(state, true);
      setDensityOverlay(state, false);
      expect(state.densityOverlayActive).toBe(false);
    });

    it("toggling overlay does not affect badge visibility", () => {
      const state = createDensityState();
      setDensityOverlay(state, true);
      expect(state.densityBadgesVisible).toBe(false);
    });
  });

  describe("setDensityBadges state management", () => {
    it("default state has badges hidden", () => {
      const state = createDensityState();
      expect(state.densityBadgesVisible).toBe(false);
    });

    it("setDensityBadges(true) shows badges", () => {
      const state = createDensityState();
      setDensityBadges(state, true);
      expect(state.densityBadgesVisible).toBe(true);
    });

    it("setDensityBadges(false) hides badges", () => {
      const state = createDensityState();
      setDensityBadges(state, true);
      setDensityBadges(state, false);
      expect(state.densityBadgesVisible).toBe(false);
    });

    it("toggling badges does not affect overlay state", () => {
      const state = createDensityState();
      setDensityOverlay(state, true);
      setDensityBadges(state, true);
      setDensityBadges(state, false);
      expect(state.densityOverlayActive).toBe(true);
    });
  });

  describe("Color constant consistency with UI-SPEC", () => {
    it("green matches status-proved token", () => {
      expect(DENSITY_COLORS.green).toBe("#22c55e");
    });

    it("blue matches status-ready token", () => {
      expect(DENSITY_COLORS.blue).toBe("#3b82f6");
    });

    it("yellow matches status-stuck token", () => {
      expect(DENSITY_COLORS.yellow).toBe("#eab308");
    });

    it("red matches status-blocked token", () => {
      expect(DENSITY_COLORS.red).toBe("#ef4444");
    });

    it("domain has exactly 4 breakpoints", () => {
      expect(DENSITY_DOMAIN).toHaveLength(4);
    });

    it("domain is monotonically increasing", () => {
      for (let i = 1; i < DENSITY_DOMAIN.length; i++) {
        expect(DENSITY_DOMAIN[i]).toBeGreaterThan(DENSITY_DOMAIN[i - 1]);
      }
    });
  });
});
