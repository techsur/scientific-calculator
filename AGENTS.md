## First actions

1. Read this file.
2. Read `docs/ai-memory/pending-work.md`.
3. Read the latest 1-3 files in `docs/ai-memory/session-logs/`, if present.
4. Read `graphify-out/GRAPH_REPORT.md`, if present.
5. Run or inspect the project-specific commands in `docs/commands.md`, if present.
6. Check `git status --short` before making changes.

## Core rules

- Do not store secrets, credentials, private keys, tokens, or personal data in repo memory files.
- Prefer small, verifiable changes.
- Keep architecture, commands, and decisions documented.
- When unsure, inspect files and run verification commands instead of guessing.
- Do not read the whole repo into context unless graph memory and targeted search are insufficient.

## graphify

This project has a graphify knowledge graph at `graphify-out/`.

Rules:
- Before answering architecture or codebase questions, read `graphify-out/GRAPH_REPORT.md` for god nodes and community structure when it exists.
- If `graphify-out/wiki/index.md` exists, navigate it before reading raw files.
- For cross-module questions, prefer `scripts/windows/graphify/graphify.ps1 query`, `path`, or `explain` over broad text searches.
- After modifying code files in this session, run `scripts/windows/graphify/graphify.ps1 update .` when Graphify is available.

## code-review-graph

This project can maintain a code-review graph at `.code-review-graph/`.

Rules:
- Use `scripts/windows/code-review-graph/code-review-graph.ps1` instead of calling `code-review-graph` directly in PowerShell.
- Build/update with `--skip-flows` during normal development to keep graph refresh fast.
- Use code-review-graph for changed-file impact analysis and focused code review context.

## AI memory

This project keeps durable AI handoff memory at `docs/ai-memory/`.

Rules:
- Before substantial work, read `docs/ai-memory/pending-work.md` and the most recent session log in `docs/ai-memory/session-logs/`.
- Treat `/resume` as: read `AGENTS.md`, `graphify-out/GRAPH_REPORT.md`, `docs/ai-memory/pending-work.md`, and the three most recent session logs, then summarize current state and next safe step.
- Treat `/save` as: run appropriate checks when possible, create or update a dated session log under `docs/ai-memory/session-logs/`, update `docs/ai-memory/pending-work.md`, add durable decisions to `docs/ai-memory/decisions.md`, and refresh graph memory if code changed.
- Keep AI memory short and practical: changed files, commands, verification, decisions, blockers, next steps.
- Do not store secrets, credentials, private keys, tokens, or personal data in AI memory files.

@LEAN-CTX.md
