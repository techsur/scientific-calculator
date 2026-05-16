# Generic AI Agent Repo Setup Guide

Updated to include optional Graphviz setup for rendering DOT dependency graphs into PNG/SVG diagrams.

This document is a reusable, generic setup guide for preparing **any fresh repository** so AI coding agents can understand, continue, review, and maintain the project without depending only on chat history.

It is written for use by humans and AI agents. Copy this file into any new repo, then follow the steps in order.

---

## 0. What This Guide Solves

A fresh repo usually has no durable memory for future AI sessions. After a model switch, account change, machine change, or long time gap, the next agent may not know:

- What the project does.
- What files are important.
- What decisions were already made.
- What work is pending.
- How modules depend on each other.
- Which files are risky to change.
- Which commands verify the project.

This setup gives the repo durable, repo-local memory.

The goal is not to replace reading code. The goal is to let AI agents start from summaries, decisions, graphs, and verified commands before opening many files.

---

## 1. Tools Used

Use these tools only when they make sense for the repo.

```text
Graphify
  Builds architecture and cross-module knowledge at graphify-out/.
  Useful for repo structure, relationships, architecture questions, and module navigation.

code-review-graph
  Builds local review and impact-analysis memory at .code-review-graph/.
  Useful for changed-file review, impact analysis, and local code intelligence.

Dependency Cruiser
  Checks JavaScript and TypeScript import dependencies and circular dependencies.
  Use only for JS/TS repos or repos containing JS/TS apps.

Graphviz
  Optional visual rendering tool for DOT graph files.
  Converts dependency graphs such as graph.dot into PNG, SVG, or PDF diagrams.
  Use when you want humans or AI agents to inspect relationships visually.

lean-ctx
  Optional command-output and context compression tool.
  Use when terminal output is too noisy for AI agents.
```

Core repo files created by this guide:

```text
AGENTS.md
  Always-read instructions for AI agents.

docs/ai-memory/
  Durable project memory: decisions, pending work, handoffs, and session logs.

scripts/
  Optional wrapper scripts for repeatable commands.

graphify-out/GRAPH_REPORT.md
  Human-readable Graphify architecture report.

graph.dot / graph.png / graph.svg
  Optional dependency graph files created by Dependency Cruiser and rendered by Graphviz.

.code-review-graph/
  Local generated database for code-review-graph. Usually not committed.
```

---

## 2. Recommended Operating Mode

Use **manual updates** by default.

Run memory update commands:

- After meaningful code changes.
- Before handing work to another AI agent.
- Before stopping a long coding session.
- Before switching machine, model, account, or chat thread.
- After large refactors, dependency changes, or architecture changes.

Manual mode is recommended because:

- It avoids slow graph updates while coding.
- It keeps the user in control of when memory refreshes.
- It is safer while repo structure is still changing.
- It avoids unexpected automation in early-stage projects.

Optional automation can be added later with Git hooks, watch mode, or agent hooks, but automation should never replace the explicit memory update commands in this guide.

---

## 3. Generic Repo Layout

Use this layout for any new repo.

```text
<REPO_ROOT>/
  AGENTS.md
  .gitignore
  .graphifyignore
  .dependency-cruiser.js                  # Only if repo has JS/TS
  LEAN-CTX.md                             # Only if lean-ctx is used

  .codex/
    hooks.json                            # Optional reminder hooks

    docs/
      ai-agent-repo-setup-guide.md          # This guide
      commands.md                           # Common project commands
      build.md                              # App run/build commands and output locations
      architecture.md                       # Optional human architecture notes
    decisions.md                          # Optional human decisions outside AI memory
    ai-memory/
      README.md
      decisions.md
      pending-work.md
      handoff-template.md
      session-log-template.md
      session-logs/

  scripts/
    windows/
      graphify/
      code-review-graph/
    unix/
      graphify/
      code-review-graph/

  graphify-out/
    GRAPH_REPORT.md
    graph.json
    graph.html

  .code-review-graph/
    graph.db
```

If the repo is small, you may omit wrapper scripts at first and use direct tool commands.

---

## 4. What To Commit

Commit these files when present:

```text
AGENTS.md
.gitignore
.graphifyignore
.dependency-cruiser.js
.codex/hooks.json
LEAN-CTX.md
docs/
docs/ai-memory/
scripts/
graphify-out/GRAPH_REPORT.md
package.json
package-lock.json
pnpm-lock.yaml
yarn.lock
```

Usually do **not** commit these:

```text
.code-review-graph/
graphify-out/cache/
graphify-out/graph.json
graphify-out/graph.html
graph.dot
node_modules/
dist/
build/
target/
logs/
venv/
.venv/
.env
.env.*
```

Optional:

- Commit `graphify-out/graph.json` only if the repo is private and file size is acceptable.
- Do not commit `.code-review-graph/graph.db`; rebuild it locally.
- Never commit secrets, credentials, private keys, tokens, or personal data.

---

## 5. Placeholder Convention

This guide uses placeholders.

Replace them before running commands:

```text
<REPO_ROOT>       Absolute path to the repository.
<PROJECT_NAME>    Human-readable project name.
<MAIN_SOURCE_DIR> Main source folder, for example src, lib, app, apps/web/src.
<PYTHON>          Python command, usually python or python3.
```

Windows example:

```powershell
$RepoRoot = "C:\Codes\Codex\my-new-repo"
```

macOS/Linux example:

```bash
export REPO_ROOT="$HOME/code/my-new-repo"
```

---

## 6. Prerequisites

Install these first:

- Git
- Python 3.11 or newer
- Node.js LTS and npm
- PowerShell on Windows
- Graphviz, optional, only if you want to render `.dot` graphs into images

Verify:

### Windows PowerShell

```powershell
git --version
python --version
node --version
npm --version
# Optional, only after installing Graphviz
dot -V
```

### macOS/Linux Shell

```bash
git --version
python3 --version
node --version
npm --version
# Optional, only after installing Graphviz
dot -V
```

---

# Part A — Setup From Scratch

Follow this section in order for a fresh repo.

---

## Step 1. Create Or Open The Repo

### Windows PowerShell

```powershell
$RepoRoot = "C:\Codes\Codex\NEW_REPO"
New-Item -ItemType Directory -Force -Path $RepoRoot | Out-Null
Set-Location $RepoRoot

if (-not (Test-Path ".git")) {
  git init
}
```

### macOS/Linux Shell

```bash
export REPO_ROOT="$HOME/code/NEW_REPO"
mkdir -p "$REPO_ROOT"
cd "$REPO_ROOT"

if [ ! -d ".git" ]; then
  git init
fi
```

`code-review-graph` works best when the repo has a `.git` folder because it uses Git file discovery.

---

## Step 2. Create Python Virtual Environment

### Windows PowerShell

```powershell
Set-Location $RepoRoot
python -m venv "$RepoRoot\venv"
& "$RepoRoot\venv\Scripts\Activate.ps1"
python -m pip install --upgrade pip
```

If PowerShell blocks activation:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
& "$RepoRoot\venv\Scripts\Activate.ps1"
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
python3 -m venv "$REPO_ROOT/venv"
. "$REPO_ROOT/venv/bin/activate"
python -m pip install --upgrade pip
```

---

## Step 3. Install Graphify

The Python package name is `graphifyy`.
The command/module name is `graphify`.

### Windows PowerShell

```powershell
Set-Location $RepoRoot
& "$RepoRoot\venv\Scripts\python.exe" -m pip install graphifyy
& "$RepoRoot\venv\Scripts\python.exe" -m graphify --help
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
"$REPO_ROOT/venv/bin/python" -m pip install graphifyy
"$REPO_ROOT/venv/bin/python" -m graphify --help
```

---

## Step 4. Install code-review-graph

### Windows PowerShell

```powershell
Set-Location $RepoRoot
& "$RepoRoot\venv\Scripts\python.exe" -m pip install code-review-graph
& "$RepoRoot\venv\Scripts\code-review-graph.exe" --help
& "$RepoRoot\venv\Scripts\code-review-graph.exe" --version
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
"$REPO_ROOT/venv/bin/python" -m pip install code-review-graph
"$REPO_ROOT/venv/bin/code-review-graph" --help
"$REPO_ROOT/venv/bin/code-review-graph" --version
```

Good output should include a version such as:

```text
code-review-graph 2.x.x
```

---

## Step 5. Optional: Install lean-ctx

Install only if noisy terminal output is a problem.

```bash
npm install -g lean-ctx-bin
lean-ctx --version
lean-ctx doctor
```

Initialize for Codex if the repo will be used with Codex:

### Windows PowerShell

```powershell
Set-Location $RepoRoot
lean-ctx init --agent codex
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
lean-ctx init --agent codex
```

Expected project files may include:

```text
LEAN-CTX.md
.cursorrules
.claude/rules/lean-ctx.md
```

Do not install multiple output-compression tools at once unless needed. Start with one.

---

## Step 6. Optional: Install Dependency Cruiser For JS/TS Repos

Use this only if the repo contains JavaScript or TypeScript.

If `package.json` already exists:

```bash
npm install --save-dev dependency-cruiser
npx depcruise --version
```

If `package.json` does not exist:

```bash
npm init -y
npm install --save-dev dependency-cruiser
npx depcruise --version
```

Initialize config if needed:

```bash
npx depcruise --init
```

---

## Step 6A. Optional: Install Graphviz For Visual Graph Rendering

Use this only when you want to convert `.dot` graph files into visual diagrams.

Graph tools create relationship data. Graphviz renders that data into images. For example:

```text
Dependency Cruiser -> graph.dot
Graphviz dot command -> graph.png or graph.svg
```

Install on Windows with winget:

```powershell
winget install Graphviz.Graphviz
```

If winget cannot find the package, install Graphviz from your normal Windows package manager or from the official installer, then restart the terminal so `dot` is available on PATH.

Install on macOS:

```bash
brew install graphviz
```

Install on Ubuntu/Debian Linux:

```bash
sudo apt-get update
sudo apt-get install -y graphviz
```

Verify:

```bash
dot -V
```

Render a DOT file to PNG or SVG:

```bash
dot -Tpng graph.dot -o graph.png
dot -Tsvg graph.dot -o graph.svg
```

Recommended use:

- Use SVG for large dependency graphs because it is zoomable.
- Use PNG for quick sharing in chats or documents.
- Do not commit huge rendered images unless the repo intentionally keeps architecture diagrams.

---

## Step 7. Add `.gitignore`


Create or update `<REPO_ROOT>/.gitignore`.

Recommended generic content:

```gitignore
# AI graph/generated memory
.code-review-graph/
graph.dot
graph.png
graph.svg
graph.pdf
graphify-out/*
!graphify-out/
!graphify-out/GRAPH_REPORT.md

# Python local env
venv/
.venv/
__pycache__/
*.pyc

# Node and frontend output
node_modules/
dist/
.next/
out/
coverage/

# Java/Maven/Gradle output
target/
.gradle/

# Flutter/mobile output
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
build/
android/.gradle/
android/local.properties
ios/Flutter/Generated.xcconfig
ios/Flutter/flutter_export_environment.sh
ios/Flutter/ephemeral/
linux/flutter/ephemeral/
macos/Flutter/ephemeral/
windows/flutter/ephemeral/

# Logs and local runtime
logs/
*.log
pids/
*.pid
tmp/
*.tmp

# Secrets and local environment
.env
.env.*
!.env.example
*.pem
*.key
```

If you intentionally want to commit `graphify-out/graph.json`, remove:

```gitignore
graphify-out/*
```

Then ignore only:

```gitignore
graphify-out/cache/
graphify-out/graph.html
```

---

## Step 8. Add `.graphifyignore`

Create `<REPO_ROOT>/.graphifyignore`.

Recommended content:

```gitignore
node_modules/
dist/
build/
target/
.dart_tool/
.gradle/
.git/
.claude/
.codex/
venv/
.venv/
logs/
coverage/
graphify-out/
.code-review-graph/
```

This prevents Graphify from scanning dependencies, generated outputs, and previous graph files.

---

## Step 9. Create AI Memory Folder

### Windows PowerShell

```powershell
Set-Location $RepoRoot
New-Item -ItemType Directory -Force -Path "$RepoRoot\docs\ai-memory\session-logs" | Out-Null
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
mkdir -p docs/ai-memory/session-logs
```

Create `docs/ai-memory/README.md`:

```markdown
# AI Memory

This folder stores durable, repo-local memory for AI agents.

Use it to preserve:

- Important decisions.
- Pending work.
- Session summaries.
- Handoff notes.
- Verification commands and results.

Do not store secrets, credentials, tokens, private keys, or personal data.
```

Create `docs/ai-memory/decisions.md`:

```markdown
# Decisions

Record durable project decisions here.

Format:

## YYYY-MM-DD — Decision title

Decision:
- What was decided.

Reason:
- Why it was decided.

Impact:
- What future agents should know.
```

Create `docs/ai-memory/pending-work.md`:

```markdown
# Pending Work

Keep this short and current.

## Now

- No pending work recorded yet.

## Next

- Add project-specific next steps.

## Blockers

- None recorded.
```

Create `docs/ai-memory/handoff-template.md`:

```markdown
# Handoff Template

Date:
Agent/session:
Branch:

## Goal

## What changed

## Files changed

## Commands run

## Verification result

## Known issues

## Next safe step
```

Create `docs/ai-memory/session-log-template.md`:

```markdown
# Session Log — YYYY-MM-DD

## Goal

## Context read

## Changes made

## Files touched

## Commands run

## Verification

## Decisions added

## Pending work updated

## Next safe step
```

---

## Step 10. Create `AGENTS.md`

Create `<REPO_ROOT>/AGENTS.md`.

Use this generic content:

```markdown
# AGENTS.md

This file contains always-read instructions for AI agents working in this repository.

## First actions for every new agent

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

## Graphify

This project may have a Graphify knowledge graph at `graphify-out/`.

Rules:

- Before answering architecture or cross-module questions, read `graphify-out/GRAPH_REPORT.md` if it exists.
- If `graphify-out/wiki/index.md` exists, use it for navigation.
- For relationship questions, prefer Graphify query/path/explain commands over broad grep.
- After meaningful code changes, update the graph.

Generic commands:

```bash
python -m graphify update .
python -m graphify query "what are the main modules in this repo" --graph graphify-out/graph.json
python -m graphify explain "<concept>" --graph graphify-out/graph.json
python -m graphify path "<source>" "<target>" --graph graphify-out/graph.json
```

## code-review-graph

This project may maintain a local code-review graph at `.code-review-graph/`.

Rules:

- Use it for changed-file impact analysis and focused review context.
- Build or update with `--skip-flows` during normal development to keep refresh fast.
- If status shows zero files, rebuild the graph.

Generic commands:

```bash
code-review-graph status --repo .
code-review-graph build --repo . --skip-flows
code-review-graph update --repo . --skip-flows
```

## AI memory

This project keeps durable AI handoff memory at `docs/ai-memory/`.

Rules:

- Before substantial work, read `pending-work.md` and the most recent session logs.
- After substantial work, create or update a dated session log.
- Add durable decisions to `decisions.md`.
- Keep memory short and practical: changed files, commands, verification, decisions, blockers, next steps.

## `/resume` behavior

When the user says `/resume` or asks to continue work:

1. Read `AGENTS.md`.
2. Read `graphify-out/GRAPH_REPORT.md`, if available.
3. Read `docs/ai-memory/pending-work.md`.
4. Read the latest 1-3 session logs.
5. Check `git status --short`.
6. Summarize the current state and next safe step before editing.

## `/save` behavior

When the user says `/save` or asks to save progress:

1. Run appropriate tests or checks when possible.
2. Update `docs/ai-memory/pending-work.md`.
3. Add durable decisions to `docs/ai-memory/decisions.md`.
4. Create a dated session log under `docs/ai-memory/session-logs/`.
5. Update Graphify and code-review-graph if code changed.
```

---

## Step 11. Create `docs/commands.md`

Create `<REPO_ROOT>/docs/commands.md`.

Use this template:

```markdown
# Project Commands

Replace placeholders with real commands as the project evolves.

## Setup

```bash
# Add setup commands here
```

## Development

```bash
# Add dev server / run commands here
```

## Test

```bash
# Add test commands here
```

## Lint / Analyze

```bash
# Add lint/analyze commands here
```

## Build

```bash
# Add build commands here
```

## AI Memory Update

```bash
python -m graphify update .
code-review-graph update --repo . --skip-flows
```
```

---

## Step 12. Optional: Create Codex Hook Reminder

Create `<REPO_ROOT>/.codex/hooks.json` only if the agent environment supports it.

```json
{
  "reminders": [
    "Read AGENTS.md before substantial work.",
    "Read docs/ai-memory/pending-work.md and recent session logs before continuing work.",
    "Use graphify-out/GRAPH_REPORT.md for architecture context when available.",
    "After meaningful code changes, update Graphify and code-review-graph memory."
  ]
}
```

This is only a reminder. It does not replace the manual update commands.

---

## Step 13. Build Graphify For The First Time

### Windows PowerShell

```powershell
Set-Location $RepoRoot
& "$RepoRoot\venv\Scripts\python.exe" -m graphify update "$RepoRoot"
```

If the direct module command does not create `graphify-out\GRAPH_REPORT.md`, check the tool help:

```powershell
& "$RepoRoot\venv\Scripts\python.exe" -m graphify --help
```

Check outputs:

```powershell
Get-ChildItem -Path "$RepoRoot\graphify-out"
Get-Content "$RepoRoot\graphify-out\GRAPH_REPORT.md" -TotalCount 120
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
"$REPO_ROOT/venv/bin/python" -m graphify update "$REPO_ROOT"
```

Check outputs:

```bash
ls -la "$REPO_ROOT/graphify-out"
sed -n '1,120p' "$REPO_ROOT/graphify-out/GRAPH_REPORT.md"
```

Expected files may include:

```text
graphify-out/GRAPH_REPORT.md
graphify-out/graph.json
graphify-out/graph.html
```

Query test:

```bash
python -m graphify query "what are the main modules in this repo" --graph graphify-out/graph.json
```

---

## Step 14. Build code-review-graph For The First Time

### Windows PowerShell

```powershell
Set-Location $RepoRoot
& "$RepoRoot\venv\Scripts\code-review-graph.exe" build --repo "$RepoRoot" --skip-flows
& "$RepoRoot\venv\Scripts\code-review-graph.exe" status --repo "$RepoRoot"
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
"$REPO_ROOT/venv/bin/code-review-graph" build --repo "$REPO_ROOT" --skip-flows
"$REPO_ROOT/venv/bin/code-review-graph" status --repo "$REPO_ROOT"
```

Good output should show non-zero counts after the repo contains files:

```text
Files: 1+
Nodes: 1+
Edges: 0+
Languages: ...
```

If it shows zero files:

```bash
git status --short
git status --ignored --short
```

Then check `.gitignore`, `.graphifyignore`, and whether source files exist.

---

## Step 15. Dependency Cruiser Commands For JS/TS Repos

For a simple JS/TS repo with `src`:

```bash
npx depcruise --config .dependency-cruiser.js --output-type err src
```

For a repo where the source folder is different:

```bash
npx depcruise --config .dependency-cruiser.js --output-type err <MAIN_SOURCE_DIR>
```

For a monorepo, run one command per app/package source folder:

```bash
npx depcruise --config .dependency-cruiser.js --output-type err apps/<app-name>/src
npx depcruise --config .dependency-cruiser.js --output-type err packages/<package-name>/src
```

Optional DOT graph:

```bash
npx depcruise --config .dependency-cruiser.js --output-type dot <MAIN_SOURCE_DIR> > graph.dot
```

If Graphviz is installed, render the DOT graph into images:

```bash
dot -Tsvg graph.dot -o graph.svg
dot -Tpng graph.dot -o graph.png
```

Use `graph.svg` for large graphs because SVG is easier to zoom and inspect. Use `graph.png` for quick sharing.

---

# Part B — Daily Agent Workflow


Use this section every time an AI agent starts or finishes work.

---

## Before Starting Work

Run this at the start of a new session.

### Windows PowerShell

```powershell
Set-Location $RepoRoot
Get-Content "$RepoRoot\AGENTS.md"
Get-Content "$RepoRoot\docs\ai-memory\pending-work.md"

if (Test-Path "$RepoRoot\graphify-out\GRAPH_REPORT.md") {
  Get-Content "$RepoRoot\graphify-out\GRAPH_REPORT.md" -TotalCount 140
}

if (Test-Path "$RepoRoot\docs\ai-memory\session-logs") {
  Get-ChildItem "$RepoRoot\docs\ai-memory\session-logs" -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 3 |
    ForEach-Object { "`n# $($_.Name)"; Get-Content $_.FullName }
}

git status --short
& "$RepoRoot\venv\Scripts\code-review-graph.exe" status --repo "$RepoRoot"
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
cat AGENTS.md
cat docs/ai-memory/pending-work.md

if [ -f graphify-out/GRAPH_REPORT.md ]; then
  sed -n '1,140p' graphify-out/GRAPH_REPORT.md
fi

if [ -d docs/ai-memory/session-logs ]; then
  find docs/ai-memory/session-logs -type f -printf '%T@ %p\n' 2>/dev/null |
    sort -nr |
    head -3 |
    cut -d' ' -f2- |
    while read file; do echo "\n# $file"; cat "$file"; done
fi

git status --short
"$REPO_ROOT/venv/bin/code-review-graph" status --repo "$REPO_ROOT"
```

If Graphify output is missing, build it:

```bash
python -m graphify update .
```

If code-review-graph status shows zero files after the repo has source files, rebuild it:

```bash
code-review-graph build --repo . --skip-flows
```

---

## During Work

AI agents should follow these rules:

- Prefer targeted file reads over reading the whole repo.
- Use `graphify-out/GRAPH_REPORT.md` to understand architecture first.
- Use Graphify query/path/explain for relationship questions.
- Use code-review-graph for changed-file impact analysis.
- Keep changes small and verifiable.
- Update docs when architecture, commands, or decisions change.
- Do not add secrets or personal data to memory files.

Useful commands:

```bash
git status --short
git diff --stat
git diff
```

Graphify examples:

```bash
python -m graphify query "what are the main modules in this repo" --graph graphify-out/graph.json
python -m graphify explain "<concept>" --graph graphify-out/graph.json
python -m graphify path "<source>" "<target>" --graph graphify-out/graph.json
```

code-review-graph examples:

```bash
code-review-graph status --repo .
code-review-graph update --repo . --skip-flows
```

---

## After Finishing Work

Run this after meaningful code or documentation changes.

### Windows PowerShell

```powershell
Set-Location $RepoRoot
& "$RepoRoot\venv\Scripts\python.exe" -m graphify update "$RepoRoot"
& "$RepoRoot\venv\Scripts\code-review-graph.exe" update --repo "$RepoRoot" --skip-flows
git status --short
```

### macOS/Linux Shell

```bash
cd "$REPO_ROOT"
"$REPO_ROOT/venv/bin/python" -m graphify update "$REPO_ROOT"
"$REPO_ROOT/venv/bin/code-review-graph" update --repo "$REPO_ROOT" --skip-flows
git status --short
```

If JS/TS imports changed:

```bash
npx depcruise --config .dependency-cruiser.js --output-type err <MAIN_SOURCE_DIR>
```

Then update AI memory:

1. Create a dated session log in `docs/ai-memory/session-logs/`.
2. Update `docs/ai-memory/pending-work.md`.
3. Add durable decisions to `docs/ai-memory/decisions.md`.
4. Update `docs/commands.md` if commands changed.

---

# Part C — Memory Writing Rules

## What Belongs In AI Memory

Save durable, useful information:

- Architecture decisions.
- Module boundaries.
- Known risks.
- Commands that worked.
- Commands that failed and why.
- Current blockers.
- Next safe steps.
- Important files and why they matter.

## What Does Not Belong In AI Memory

Do not save:

- Secrets.
- API keys.
- Passwords.
- Private keys.
- Personal user data.
- Temporary thoughts that will not matter later.
- Long pasted logs unless summarized.

## Good Session Log Example

```markdown
# Session Log — 2026-05-02

## Goal

Set up generic AI repo memory.

## Context read

- AGENTS.md
- docs/ai-memory/pending-work.md
- graphify-out/GRAPH_REPORT.md

## Changes made

- Added docs/ai-memory templates.
- Added .graphifyignore.
- Added Graphify and code-review-graph setup commands.

## Files touched

- AGENTS.md
- docs/ai-memory/pending-work.md
- docs/commands.md

## Commands run

```bash
python -m graphify update .
code-review-graph update --repo . --skip-flows
```

## Verification

Graphify report generated successfully.
code-review-graph status showed non-zero files.

## Decisions added

Manual memory updates are preferred over automatic hooks.

## Pending work updated

Next step: add project-specific test/build commands.

## Next safe step

Run the project test command and document the result.
```

---

# Part D — One-Time Copy-Paste Setup Blocks

Use one of these blocks for a new repo.

---

## Windows PowerShell Setup Block

```powershell
$RepoRoot = "C:\Codes\Codex\NEW_REPO"
New-Item -ItemType Directory -Force -Path $RepoRoot | Out-Null
Set-Location $RepoRoot

if (-not (Test-Path ".git")) {
  git init
}

python -m venv "$RepoRoot\venv"
& "$RepoRoot\venv\Scripts\Activate.ps1"
python -m pip install --upgrade pip
python -m pip install graphifyy code-review-graph

New-Item -ItemType Directory -Force -Path "$RepoRoot\docs\ai-memory\session-logs" | Out-Null
New-Item -ItemType Directory -Force -Path "$RepoRoot\.codex" | Out-Null

@'
# Pending Work

## Now

- No pending work recorded yet.

## Next

- Add project-specific next steps.

## Blockers

- None recorded.
'@ | Set-Content -Encoding UTF8 "$RepoRoot\docs\ai-memory\pending-work.md"

@'
# Decisions

Record durable project decisions here.
'@ | Set-Content -Encoding UTF8 "$RepoRoot\docs\ai-memory\decisions.md"

@'
# AI Memory

This folder stores durable, repo-local memory for AI agents.

Do not store secrets, credentials, tokens, private keys, or personal data.
'@ | Set-Content -Encoding UTF8 "$RepoRoot\docs\ai-memory\README.md"

@'
node_modules/
dist/
build/
target/
.dart_tool/
.gradle/
.git/
.claude/
.codex/
venv/
.venv/
logs/
coverage/
graphify-out/
.code-review-graph/
'@ | Set-Content -Encoding UTF8 "$RepoRoot\.graphifyignore"

@'
# AI graph/generated memory
.code-review-graph/
graph.dot
graphify-out/*
!graphify-out/
!graphify-out/GRAPH_REPORT.md

# Python local env
venv/
.venv/
__pycache__/
*.pyc

# Node and frontend output
node_modules/
dist/
.next/
out/
coverage/

# Java/Maven/Gradle output
target/
.gradle/

# Flutter/mobile output
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
build/
android/.gradle/
android/local.properties
ios/Flutter/Generated.xcconfig
ios/Flutter/flutter_export_environment.sh
ios/Flutter/ephemeral/
linux/flutter/ephemeral/
macos/Flutter/ephemeral/
windows/flutter/ephemeral/

# Logs and local runtime
logs/
*.log
pids/
*.pid
tmp/
*.tmp

# Secrets and local environment
.env
.env.*
!.env.example
*.pem
*.key
'@ | Set-Content -Encoding UTF8 "$RepoRoot\.gitignore"

& "$RepoRoot\venv\Scripts\python.exe" -m graphify update "$RepoRoot"
& "$RepoRoot\venv\Scripts\code-review-graph.exe" build --repo "$RepoRoot" --skip-flows

if (Test-Path "$RepoRoot\graphify-out\GRAPH_REPORT.md") {
  Get-Content "$RepoRoot\graphify-out\GRAPH_REPORT.md" -TotalCount 80
}

& "$RepoRoot\venv\Scripts\code-review-graph.exe" status --repo "$RepoRoot"
```

After this block, create `AGENTS.md` using the template in Step 10.

---

## macOS/Linux Setup Block

```bash
export REPO_ROOT="$HOME/code/NEW_REPO"
mkdir -p "$REPO_ROOT"
cd "$REPO_ROOT"

if [ ! -d ".git" ]; then
  git init
fi

python3 -m venv "$REPO_ROOT/venv"
. "$REPO_ROOT/venv/bin/activate"
python -m pip install --upgrade pip
python -m pip install graphifyy code-review-graph

mkdir -p docs/ai-memory/session-logs .codex

cat > docs/ai-memory/pending-work.md <<'MARKDOWN'
# Pending Work

## Now

- No pending work recorded yet.

## Next

- Add project-specific next steps.

## Blockers

- None recorded.
MARKDOWN

cat > docs/ai-memory/decisions.md <<'MARKDOWN'
# Decisions

Record durable project decisions here.
MARKDOWN

cat > docs/ai-memory/README.md <<'MARKDOWN'
# AI Memory

This folder stores durable, repo-local memory for AI agents.

Do not store secrets, credentials, tokens, private keys, or personal data.
MARKDOWN

cat > .graphifyignore <<'EOF_IGNORE'
node_modules/
dist/
build/
target/
.dart_tool/
.gradle/
.git/
.claude/
.codex/
venv/
.venv/
logs/
coverage/
graphify-out/
.code-review-graph/
EOF_IGNORE

cat > .gitignore <<'EOF_IGNORE'
# AI graph/generated memory
.code-review-graph/
graph.dot
graphify-out/*
!graphify-out/
!graphify-out/GRAPH_REPORT.md

# Python local env
venv/
.venv/
__pycache__/
*.pyc

# Node and frontend output
node_modules/
dist/
.next/
out/
coverage/

# Java/Maven/Gradle output
target/
.gradle/

# Flutter/mobile output
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
build/
android/.gradle/
android/local.properties
ios/Flutter/Generated.xcconfig
ios/Flutter/flutter_export_environment.sh
ios/Flutter/ephemeral/
linux/flutter/ephemeral/
macos/Flutter/ephemeral/
windows/flutter/ephemeral/

# Logs and local runtime
logs/
*.log
pids/
*.pid
tmp/
*.tmp

# Secrets and local environment
.env
.env.*
!.env.example
*.pem
*.key
EOF_IGNORE

"$REPO_ROOT/venv/bin/python" -m graphify update "$REPO_ROOT"
"$REPO_ROOT/venv/bin/code-review-graph" build --repo "$REPO_ROOT" --skip-flows

if [ -f graphify-out/GRAPH_REPORT.md ]; then
  sed -n '1,80p' graphify-out/GRAPH_REPORT.md
fi

"$REPO_ROOT/venv/bin/code-review-graph" status --repo "$REPO_ROOT"
```

After this block, create `AGENTS.md` using the template in Step 10.

---

# Part E — Troubleshooting

## Graphify command not found

Use the virtual environment Python module form:

```bash
python -m graphify --help
```

If still missing:

```bash
python -m pip install graphifyy
```

## Graphify report missing

Run:

```bash
python -m graphify update .
```

Then check:

```bash
ls graphify-out
```

If still missing, inspect help:

```bash
python -m graphify --help
```

The installed version may have slightly different command syntax.

## code-review-graph command not found

Use the executable inside the virtual environment or reinstall:

```bash
python -m pip install code-review-graph
code-review-graph --help
```

## code-review-graph status shows zero files

Check:

```bash
git status --short
git status --ignored --short
```

Common causes:

- Repo has no committed or tracked source files yet.
- Source files are ignored by `.gitignore`.
- The command is being run from the wrong folder.
- The repo has no `.git` folder.

Rebuild:

```bash
code-review-graph build --repo . --skip-flows
```

## code-review-graph build is slow

Use:

```bash
code-review-graph build --repo . --skip-flows
```

Use full flow analysis only when needed.

## Dependency Cruiser cannot resolve imports

Run:

```bash
npm install
npx depcruise --config .dependency-cruiser.js --output-type err <MAIN_SOURCE_DIR>
```

If the repo uses TypeScript path aliases, update `.dependency-cruiser.js` to reference the correct `tsconfig.json`.

## Graphviz `dot` command not found

Check whether Graphviz is installed and available on PATH:

```bash
dot -V
```

If the command is missing, install Graphviz and restart the terminal.

Windows:

```powershell
winget install Graphviz.Graphviz
```

macOS:

```bash
brew install graphviz
```

Ubuntu/Debian Linux:

```bash
sudo apt-get update
sudo apt-get install -y graphviz
```

Then render again:

```bash
dot -Tsvg graph.dot -o graph.svg
```

## PowerShell script execution is blocked


Run:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Then retry the command.

---

# Part F — Handoff Message For Any New AI Agent

Give this instruction to a new AI agent:

```text
You are working in a repo that uses durable AI memory.

First:
1. Read AGENTS.md.
2. Read docs/ai-memory/pending-work.md.
3. Read the latest 1-3 session logs in docs/ai-memory/session-logs/.
4. Read graphify-out/GRAPH_REPORT.md if it exists.
5. Check git status --short.

Use Graphify for architecture and relationship questions.
Use code-review-graph for changed-file impact analysis and review context.
Use docs/commands.md for project-specific commands.
Do not read the whole repo unless targeted memory/search is insufficient.
Do not store secrets or personal data in memory files.
After meaningful changes, update the graph memory and write a short session log.
```

---

## Final Checklist

A repo is ready for AI-agent continuity when these exist:

```text
[ ] AGENTS.md
[ ] .gitignore
[ ] .graphifyignore
[ ] docs/commands.md
[ ] docs/ai-memory/README.md
[ ] docs/ai-memory/decisions.md
[ ] docs/ai-memory/pending-work.md
[ ] docs/ai-memory/session-log-template.md
[ ] docs/ai-memory/handoff-template.md
[ ] graphify-out/GRAPH_REPORT.md, if Graphify is installed successfully
[ ] code-review-graph status returns useful file information
[ ] Project setup/test/build commands are documented
[ ] No secrets are stored in AI memory files
```
