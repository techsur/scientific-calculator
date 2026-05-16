# AI Agent Graph Tools

## Purpose

This repo is prepared for agent-assisted architecture mapping, review memory, dependency analysis, and compressed shell context.

## Tools

| Tool | Purpose | Output |
| --- | --- | --- |
| Graphify | Builds architecture and cross-module knowledge. | `graphify-out/` |
| code-review-graph | Builds local code-review, changed-file, and impact-analysis memory. | `.code-review-graph/` |
| Dependency Cruiser | Checks JavaScript and TypeScript import dependencies and circular dependencies. | Console output, optional reports |
| Graphviz | Renders DOT files to SVG and other visual graph formats. | `graph.svg`, visual reports |
| lean-ctx | Provides shell-output and MCP context compression. | Console output |

## Standard Workflow

1. Run dependency analysis after adding source files.
2. Run Graphify when module boundaries or architecture meaningfully change.
3. Run code-review graph before larger reviews or PR preparation.
4. Use lean-ctx for noisy shell commands and context-heavy repo inspection.

## Generated Data Policy

Generated reports are ignored by default. Keep only lightweight placeholders and documentation in git unless a report is intentionally captured for review.
