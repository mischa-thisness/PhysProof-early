import { build } from "esbuild";

const isWatch = process.argv.includes("--watch");

const configs = [
  {
    entryPoints: ["./graph-island.js"],
    bundle: true,
    format: "iife",
    globalName: "GraphIsland",
    outfile: "./dist/graph-island.bundle.js",
    minify: !isWatch,
    sourcemap: isWatch,
  },
  {
    entryPoints: ["./graph-3d-island.js"],
    bundle: true,
    format: "iife",
    globalName: "GraphIsland3D",
    outfile: "./dist/graph-3d-island.bundle.js",
    minify: !isWatch,
    sourcemap: isWatch,
  },
  {
    entryPoints: ["./agent-island.js"],
    bundle: true,
    format: "iife",
    globalName: "AgentIsland",
    outfile: "./dist/agent-island.bundle.js",
    minify: !isWatch,
    sourcemap: isWatch,
  },
  {
    entryPoints: ["./narrative-island.js"],
    bundle: true,
    format: "iife",
    globalName: "NarrativeIsland",
    outfile: "./dist/narrative-island.bundle.js",
    minify: !isWatch,
    sourcemap: isWatch,
  },
];

for (const config of configs) {
  if (isWatch) {
    const ctx = await (await import("esbuild")).context(config);
    await ctx.watch();
  } else {
    await build(config);
  }
}
