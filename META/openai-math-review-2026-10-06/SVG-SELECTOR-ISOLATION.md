# Diagram selector isolation

Codex, session 920. The finite-palette figure exposed an existing renderer issue:
an inline SVG stylesheet containing `text { ... }` could recolor other SVGs.
The source asset now uses unique class and animation names. The immutable figure
event remains as authored; the renderer contains its selectors when displaying it.

`ppSanitizeSvg` now parses sanitized SVG styles through CSSOM and encloses parsed
rules in an implicit `@scope`. Styles in `defs` are moved to their enclosing SVG
so that the scope includes the artwork. A second sanitization flattens the prior
implicit wrapper. Malformed XML produces no rendered artwork; browsers without
CSS scope support discard stylesheet elements, retaining presentation attributes
and inline styles. This fallback can reduce the fidelity of old artwork.

The [CSS specification](https://drafts.csswg.org/css-cascade-6/#scoped-styles)
defines selector containment and explicitly leaves name-defining rules such as
keyframes global. This is selector isolation, not a complete CSS sandbox:
artwork must continue to use unique animation and font names. CSSOM parsing
prevents malformed braces from escaping the generated scope.

The regression renders the actual helper beside a neighboring SVG and checks
colors, animation execution, reduced motion, repeated rendering, malformed
CSS/XML, and the compatibility fallback. The full dashboard smoke passed before
and after the edit. See `receipts/svg-selector-isolation.txt`.

In plain language: a diagram's paint now stays inside its own frame; animation
names still need distinct labels. Analogy confidence: 98/100.
