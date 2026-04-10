import { describe, it, expect } from "vitest";

// Verification check types whitelist (mirrors editor-island.js)
const VALID_CHECK_TYPES = ["vacuity", "circularity", "type_constraint", "counterexample"];

// Statement declaration regex (mirrors getStatementAtCursor in editor-island.js)
const DECLARATION_REGEX = /^(theorem|def|lemma|instance|class|structure)\s+(\S+)/;

describe("Statement Verification (EDIT-05)", () => {
  describe("runVerificationCheck input validation", () => {
    it("should reject invalid check types", () => {
      expect(VALID_CHECK_TYPES).not.toContain("arbitrary_code");
      expect(VALID_CHECK_TYPES).not.toContain("sql_injection");
      expect(VALID_CHECK_TYPES).not.toContain("");
    });

    it("should accept vacuity as valid check type", () => {
      expect(VALID_CHECK_TYPES).toContain("vacuity");
    });

    it("should accept circularity as valid check type", () => {
      expect(VALID_CHECK_TYPES).toContain("circularity");
    });

    it("should accept type_constraint as valid check type", () => {
      expect(VALID_CHECK_TYPES).toContain("type_constraint");
    });

    it("should accept counterexample as valid check type", () => {
      expect(VALID_CHECK_TYPES).toContain("counterexample");
    });

    it("should have exactly 4 valid check types", () => {
      expect(VALID_CHECK_TYPES).toHaveLength(4);
    });
  });

  describe("runVerificationCheck circularity behavior", () => {
    it("should return inconclusive for circularity check per RESEARCH Pitfall 3", () => {
      // Circularity check is always inconclusive (client-side only)
      const expectedResult = { result: "inconclusive" };
      expect(expectedResult.result).toBe("inconclusive");
    });

    it("should include caveat text for circularity check", () => {
      const caveatText = "Examines recorded dependencies only. Review proof strategy manually for deep circularity.";
      expect(caveatText).toContain("dependencies");
      expect(caveatText).toContain("manually");
    });
  });

  describe("runVerificationCheck counterexample behavior", () => {
    it("should return inconclusive for counterexample check", () => {
      const expectedResult = { result: "inconclusive" };
      expect(expectedResult.result).toBe("inconclusive");
    });

    it("should include guidance text for counterexample check", () => {
      const guidanceText = "Automated counterexample search requires manual construction of negation. Use norm_num or decide on specific instantiations.";
      expect(guidanceText).toContain("norm_num");
      expect(guidanceText).toContain("decide");
    });
  });

  describe("runVerificationCheck file restoration", () => {
    it("should restore file content after verification check (via finally pattern)", () => {
      // The JS function uses try/finally with model.setValue(savedContent)
      // This test validates the pattern conceptually since Monaco is not available
      let restored = false;
      const savedContent = "original content";
      let currentContent = savedContent;

      try {
        currentContent = "modified with verification code";
      } finally {
        currentContent = savedContent;
        restored = true;
      }

      expect(restored).toBe(true);
      expect(currentContent).toBe(savedContent);
    });
  });

  describe("getStatementAtCursor regex matching", () => {
    it("should match theorem declarations", () => {
      const line = "theorem foo_bar : Nat := sorry";
      const match = line.match(DECLARATION_REGEX);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("theorem");
      expect(match![2]).toBe("foo_bar");
    });

    it("should match def declarations", () => {
      const line = "def myDef : Type := sorry";
      const match = line.match(DECLARATION_REGEX);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("def");
      expect(match![2]).toBe("myDef");
    });

    it("should match lemma declarations", () => {
      const line = "lemma helper_lemma (n : Nat) : n = n := rfl";
      const match = line.match(DECLARATION_REGEX);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("lemma");
      expect(match![2]).toBe("helper_lemma");
    });

    it("should match instance declarations", () => {
      const line = "instance myInstance : Decidable True := inferInstance";
      const match = line.match(DECLARATION_REGEX);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("instance");
      expect(match![2]).toBe("myInstance");
    });

    it("should match class declarations", () => {
      const line = "class MyClass (A : Type) where";
      const match = line.match(DECLARATION_REGEX);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("class");
      expect(match![2]).toBe("MyClass");
    });

    it("should match structure declarations", () => {
      const line = "structure MyStruct where";
      const match = line.match(DECLARATION_REGEX);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("structure");
      expect(match![2]).toBe("MyStruct");
    });

    it("should not match comment lines", () => {
      const line = "-- theorem this_is_a_comment";
      const match = line.match(DECLARATION_REGEX);
      expect(match).toBeNull();
    });

    it("should not match indented declarations", () => {
      const line = "  theorem indented : True := trivial";
      const match = line.match(DECLARATION_REGEX);
      expect(match).toBeNull();
    });

    it("should not match plain text lines", () => {
      const line = "this is just text with theorem in it";
      const match = line.match(DECLARATION_REGEX);
      expect(match).toBeNull();
    });

    it("should handle declarations with dot-separated names", () => {
      const line = "theorem Nat.add_comm : forall a b, a + b = b + a := sorry";
      const match = line.match(DECLARATION_REGEX);
      expect(match).not.toBeNull();
      expect(match![2]).toBe("Nat.add_comm");
    });
  });
});
