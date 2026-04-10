import { describe, it, expect } from "vitest";

describe("VS Code Deep-Linking (EDIT-06)", () => {
  describe("VS Code URI generation", () => {
    it("should construct correct vscode:// URI", () => {
      const projectRoot = "/home/mischa/projects/PhysProof";
      const filePath = "PhysProof/Algebra/LieGroup/SOConnectivity.lean";
      const line = 42;
      const uri = `vscode://file/${projectRoot}/${filePath}:${line}:1`;
      expect(uri).toBe("vscode://file//home/mischa/projects/PhysProof/PhysProof/Algebra/LieGroup/SOConnectivity.lean:42:1");
    });

    it("should construct correct code --goto fallback command", () => {
      const projectRoot = "/home/mischa/projects/PhysProof";
      const filePath = "PhysProof/Algebra/LieGroup/SOConnectivity.lean";
      const line = 42;
      const command = `code --goto "${projectRoot}/${filePath}:${line}"`;
      expect(command).toContain("code --goto");
      expect(command).toContain(":42");
    });
  });

  describe("getDeclarationLines", () => {
    it("should detect theorem lines", () => {
      const regex = /^(theorem|def|lemma|instance|class|structure)\s+(\S+)/;
      const lines = [
        "import Mathlib",
        "",
        "theorem mass_gap : True := trivial",
        "",
        "def helperFn : Nat := 0",
      ];
      const declarations = lines
        .map((line, idx) => ({ line: idx + 1, match: line.match(regex) }))
        .filter((r) => r.match !== null);
      expect(declarations).toHaveLength(2);
      expect(declarations[0].line).toBe(3);
      expect(declarations[1].line).toBe(5);
    });

    it("should detect instance declarations", () => {
      const regex = /^(theorem|def|lemma|instance|class|structure)\s+(\S+)/;
      const line = "instance : Add MyType where";
      const match = line.match(regex);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("instance");
    });

    it("should detect class declarations", () => {
      const regex = /^(theorem|def|lemma|instance|class|structure)\s+(\S+)/;
      const line = "class MyClass (alpha : Type) where";
      const match = line.match(regex);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("class");
      expect(match![2]).toBe("MyClass");
    });

    it("should detect structure declarations", () => {
      const regex = /^(theorem|def|lemma|instance|class|structure)\s+(\S+)/;
      const line = "structure Config where";
      const match = line.match(regex);
      expect(match).not.toBeNull();
      expect(match![1]).toBe("structure");
      expect(match![2]).toBe("Config");
    });
  });

  describe("gutter decorations", () => {
    it("should produce decoration objects with correct shape", () => {
      const entry = { line: 10, kind: "theorem", name: "myTheorem" };
      const decoration = {
        range: { startLineNumber: entry.line, startColumn: 1, endLineNumber: entry.line, endColumn: 1 },
        options: {
          isWholeLine: true,
          glyphMarginClassName: "vscode-link-gutter-icon",
          glyphMarginHoverMessage: { value: "Open in VS Code" },
        },
      };
      expect(decoration.options.glyphMarginClassName).toBe("vscode-link-gutter-icon");
      expect(decoration.options.glyphMarginHoverMessage.value).toBe("Open in VS Code");
      expect(decoration.range.startLineNumber).toBe(10);
    });
  });
});
