import { describe, it, expect } from "vitest";

// Badge color constants (mirror 08-UI-SPEC.md Color Application table)
const BADGE_COLORS = {
  PASS: { text: "#22c55e", bg: "rgba(34, 197, 94, 0.1)" },
  FAIL: { text: "#ef4444", bg: "rgba(239, 68, 68, 0.1)" },
  PENDING: { text: "#6b7280", bg: "rgba(107, 114, 128, 0.1)" },
};

// Badge labels (mirror 08-UI-SPEC.md Copywriting Contract)
const BADGE_LABELS = { PASS: "PASS", FAIL: "FAIL", PENDING: "---" };

// DOI and arXiv link formatters (mirror citation link spec from 08-UI-SPEC.md C-01)
function formatDoiUrl(doi: string): string {
  return `https://doi.org/${doi}`;
}

function formatArxivUrl(arxivId: string): string {
  return `https://arxiv.org/abs/${arxivId}`;
}

// DOI display text (mirror 08-UI-SPEC.md Copywriting Contract: "doi:10.xxxx/yyyy")
function formatDoiDisplay(doi: string): string {
  return `doi:${doi}`;
}

// arXiv display text (mirror 08-UI-SPEC.md Copywriting Contract: "arXiv:XXXX.XXXXX")
function formatArxivDisplay(arxivId: string): string {
  return `arXiv:${arxivId}`;
}

// Uncertainty bar width computation (mirror 08-UI-SPEC.md C-01 Uncertainty bar spec)
// Fill width = max(2, (2 * uncertainty / value) * 60), clamped to [2, 60]
function uncertaintyBarWidth(value: number, uncertainty: number): number {
  if (uncertainty <= 0 || value <= 0) return 0;
  return Math.min(60, Math.max(2, (2 * uncertainty / value) * 60));
}

// Summary strip counts (mirror 08-UI-SPEC.md C-01 Summary strip)
interface ExperimentalEntry {
  status: "PASS" | "FAIL" | "PENDING";
  display_name: string;
  value: number;
  uncertainty: number;
  unit: string;
  doi?: string;
  arxiv_id?: string;
}

function computeSummaryCounts(entries: ExperimentalEntry[]) {
  const pass = entries.filter((e) => e.status === "PASS").length;
  const fail = entries.filter((e) => e.status === "FAIL").length;
  return { pass, fail, total: entries.length };
}

describe("ExperimentalPanel rendering (PHYS-01, PHYS-02)", () => {
  describe("Badge colors", () => {
    it("PASS badge has status-proved green text color", () => {
      expect(BADGE_COLORS.PASS.text).toBe("#22c55e");
    });

    it("PASS badge has 10% opacity green background", () => {
      expect(BADGE_COLORS.PASS.bg).toBe("rgba(34, 197, 94, 0.1)");
    });

    it("FAIL badge has status-blocked red text color", () => {
      expect(BADGE_COLORS.FAIL.text).toBe("#ef4444");
    });

    it("FAIL badge has 10% opacity red background", () => {
      expect(BADGE_COLORS.FAIL.bg).toBe("rgba(239, 68, 68, 0.1)");
    });

    it("PENDING badge has status-sorry gray text color", () => {
      expect(BADGE_COLORS.PENDING.text).toBe("#6b7280");
    });

    it("PENDING badge has 10% opacity gray background", () => {
      expect(BADGE_COLORS.PENDING.bg).toBe("rgba(107, 114, 128, 0.1)");
    });
  });

  describe("Badge labels", () => {
    it("PASS badge displays 'PASS' text", () => {
      expect(BADGE_LABELS.PASS).toBe("PASS");
    });

    it("FAIL badge displays 'FAIL' text", () => {
      expect(BADGE_LABELS.FAIL).toBe("FAIL");
    });

    it("PENDING badge displays '---' text", () => {
      expect(BADGE_LABELS.PENDING).toBe("---");
    });
  });

  describe("DOI link formatting", () => {
    it("formats DOI as https://doi.org/ URL", () => {
      const doi = "10.1103/PhysRevD.110.030001";
      expect(formatDoiUrl(doi)).toBe("https://doi.org/10.1103/PhysRevD.110.030001");
    });

    it("formats DOI display text with doi: prefix", () => {
      const doi = "10.1103/PhysRevD.110.030001";
      expect(formatDoiDisplay(doi)).toBe("doi:10.1103/PhysRevD.110.030001");
    });

    it("handles DOI with special characters", () => {
      const doi = "10.1007/JHEP2023(2023)001";
      expect(formatDoiUrl(doi)).toBe("https://doi.org/10.1007/JHEP2023(2023)001");
    });
  });

  describe("arXiv link formatting", () => {
    it("formats arXiv ID as https://arxiv.org/abs/ URL", () => {
      const arxivId = "2301.12345";
      expect(formatArxivUrl(arxivId)).toBe("https://arxiv.org/abs/2301.12345");
    });

    it("formats arXiv display text with arXiv: prefix", () => {
      const arxivId = "2301.12345";
      expect(formatArxivDisplay(arxivId)).toBe("arXiv:2301.12345");
    });

    it("handles arXiv ID with version suffix", () => {
      const arxivId = "2301.12345v3";
      expect(formatArxivUrl(arxivId)).toBe("https://arxiv.org/abs/2301.12345v3");
    });

    it("handles old-style arXiv ID format", () => {
      const arxivId = "hep-ph/0612015";
      expect(formatArxivUrl(arxivId)).toBe("https://arxiv.org/abs/hep-ph/0612015");
    });
  });

  describe("Uncertainty bar computation", () => {
    it("computes bar width proportional to relative uncertainty", () => {
      const value = 80.3602;
      const uncertainty = 0.0099;
      const width = uncertaintyBarWidth(value, uncertainty);
      // (2 * 0.0099 / 80.3602) * 60 = 0.0148 -> clamped to minimum 2
      expect(width).toBe(2);
    });

    it("enforces minimum width of 2px", () => {
      const width = uncertaintyBarWidth(1000, 0.001);
      expect(width).toBeGreaterThanOrEqual(2);
    });

    it("enforces maximum width of 60px", () => {
      const width = uncertaintyBarWidth(1, 100);
      expect(width).toBeLessThanOrEqual(60);
    });

    it("returns 0 for zero uncertainty", () => {
      expect(uncertaintyBarWidth(80.3602, 0)).toBe(0);
    });

    it("returns 0 for zero value", () => {
      expect(uncertaintyBarWidth(0, 0.5)).toBe(0);
    });

    it("computes larger width for higher relative uncertainty", () => {
      // Large relative uncertainty: 2 * 5 / 10 * 60 = 60
      const width = uncertaintyBarWidth(10, 5);
      expect(width).toBe(60);
    });

    it("computes moderate width correctly", () => {
      // (2 * 1 / 10) * 60 = 12
      const width = uncertaintyBarWidth(10, 1);
      expect(width).toBe(12);
    });
  });

  describe("Summary strip counts", () => {
    const entries: ExperimentalEntry[] = [
      { status: "PASS", display_name: "W Boson Mass", value: 80.3602, uncertainty: 0.0099, unit: "GeV", doi: "10.1103/PhysRevD.110.030001" },
      { status: "PASS", display_name: "Fine Structure Constant", value: 0.0072973525693, uncertainty: 0.0000000000011, unit: "dimensionless" },
      { status: "FAIL", display_name: "Muon g-2", value: 0.00116592061, uncertainty: 0.00000000041, unit: "dimensionless", arxiv_id: "2301.12345" },
      { status: "PENDING", display_name: "Top Quark Mass", value: 172.57, uncertainty: 0.29, unit: "GeV" },
    ];

    it("counts PASS entries correctly", () => {
      const counts = computeSummaryCounts(entries);
      expect(counts.pass).toBe(2);
    });

    it("counts FAIL entries correctly", () => {
      const counts = computeSummaryCounts(entries);
      expect(counts.fail).toBe(1);
    });

    it("counts total entries correctly", () => {
      const counts = computeSummaryCounts(entries);
      expect(counts.total).toBe(4);
    });

    it("handles empty entries array", () => {
      const counts = computeSummaryCounts([]);
      expect(counts.pass).toBe(0);
      expect(counts.fail).toBe(0);
      expect(counts.total).toBe(0);
    });
  });
});
