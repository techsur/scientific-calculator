# Lean Context Instructions

This repository uses lean-ctx as the default context and shell-compression layer for agents.

## Read Order

1. Read this file first through `AGENTS.md`.
2. Review `docs/ai-agent-graph-tools.md` for graph-tool workflow and output locations.
3. Use `docs/commands.md` for copy-paste-safe Windows commands.

## Tooling Rules

- Prefer `lean-ctx -c "<command>"` for shell commands whose output can be compressed.
- Keep generated architecture output in `graphify-out/`.
- Keep local code-review graph memory in `.code-review-graph/`.
- Use `scripts/windows/` wrappers for repeatable local runs.
- Do not commit bulky generated reports unless the user explicitly asks for a snapshot.

## Repository Shape

```text
AGENTS.md
LEAN-CTX.md
docs/
scripts/windows/
graphify-out/
.code-review-graph/
```
