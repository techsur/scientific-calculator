# AI Agent Graph Tools: New Repo Installation

This repository follows the standard AI-agent graph tooling layout.

## Installed Tools

```text
Graphify
  Architecture and cross-module knowledge at graphify-out/.

code-review-graph
  Local code-review, changed-file, and impact-analysis memory at .code-review-graph/.

Dependency Cruiser
  JavaScript and TypeScript import dependency and circular dependency checks.

Graphviz
  DOT graph rendering for Dependency Cruiser and other graph outputs.

lean-ctx
  Shell-output and MCP context compression layer.
```

## Layout

```text
AGENTS.md
.gitignore
.graphifyignore
.dependency-cruiser.js
LEAN-CTX.md
.codex/hooks.json
  docs/
    build.md
    commands.md
    ai-agent-graph-tools-new-repo-installation.md
  graphify.md
  code-review-graph.md
  lean-ctx.md
  ai-memory/
scripts/windows/
  graphify/
  code-review-graph/
  graphviz/
graphify-out/GRAPH_REPORT.md
.code-review-graph/
```

## Manual Update Workflow

Run these after meaningful code changes and before handing the repo to another agent:

```powershell
& .\scripts\windows\graphify\graphify.ps1 update .
& .\scripts\windows\code-review-graph\code-review-graph.ps1 update --repo . --skip-flows
npm run deps:cruise
npm run deps:dot
npm run deps:svg
```

## First Build

After source files exist:

```powershell
& .\scripts\windows\graphify\graphify.ps1 update .
& .\scripts\windows\code-review-graph\code-review-graph.ps1 build --repo . --skip-flows
```

If Graphify does not create a report:

```powershell
& .\scripts\windows\graphify\build-initial-graph.ps1 -Path .
```
