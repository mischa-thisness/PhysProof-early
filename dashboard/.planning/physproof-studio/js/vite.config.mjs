import { defineConfig } from "vite";
import { nodePolyfills } from "vite-plugin-node-polyfills";
import { viteStaticCopy } from "vite-plugin-static-copy";

export default defineConfig({
  plugins: [
    nodePolyfills({
      globals: { process: true, Buffer: true, global: true },
      overrides: {
        fs: "memfs",
      },
      protocolImports: true,
    }),
    viteStaticCopy({
      targets: [
        {
          src: "node_modules/@leanprover/infoview/dist/*",
          dest: "infoview",
        },
      ],
    }),
  ],
  build: {
    lib: {
      entry: "./editor-island.js",
      name: "EditorIsland",
      formats: ["iife"],
      fileName: () => "editor-island.bundle.js",
    },
    outDir: "./dist",
    emptyOutDir: false,
    minify: true,
    sourcemap: false,
    rollupOptions: {
      output: {
        inlineDynamicImports: true,
      },
    },
  },
  define: {
    "process.env.NODE_ENV": JSON.stringify("production"),
  },
});
