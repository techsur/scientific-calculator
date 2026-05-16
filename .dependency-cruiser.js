/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    {
      name: "no-circular",
      severity: "error",
      comment: "Circular dependencies make agent impact analysis and refactors harder.",
      from: {},
      to: {
        circular: true,
      },
    },
    {
      name: "no-orphans",
      severity: "warn",
      comment: "Orphan modules may be stale or missing from the app entry graph.",
      from: {
        orphan: true,
        pathNot: [
          "(^|/)[.][^/]+[.](?:js|cjs|mjs|ts|cts|mts|json)$",
          "(^|/)tsconfig[.]json$",
          "(^|/)(vite|vitest|eslint|prettier|tailwind|postcss|playwright|webpack|rollup|next|astro|svelte|jest|babel|tsup|tsdown|unocss)[.]config[.]",
          "(^|/)src/(main|index|app)[.]",
          "(^|/)[.]storybook/",
        ],
      },
      to: {},
    },
    {
      name: "not-to-unresolvable",
      severity: "error",
      comment: "Imported modules should resolve from source or package dependencies.",
      from: {},
      to: {
        couldNotResolve: true,
      },
    },
  ],
  options: {
    doNotFollow: {
      path: "node_modules",
    },
    exclude: {
      path: [
        "^node_modules",
        "^dist",
        "^build",
        "^coverage",
        "^graphify-out",
        "^\\.code-review-graph",
        "^venv",
        "^\\.venv",
      ].join("|"),
    },
    tsPreCompilationDeps: true,
    enhancedResolveOptions: {
      exportsFields: ["exports"],
      conditionNames: ["import", "require", "node", "default"],
    },
  },
};
