import { build } from "esbuild";

const isWatch = process.argv.includes("--watch");

const config = {
  entryPoints: ["./graph-island.js"],
  bundle: true,
  format: "iife",
  globalName: "GraphIsland",
  outfile: "./dist/graph-island.bundle.js",
  minify: !isWatch,
  sourcemap: isWatch,
};

if (isWatch) {
  const ctx = await (await import("esbuild")).context(config);
  await ctx.watch();
} else {
  await build(config);
}
