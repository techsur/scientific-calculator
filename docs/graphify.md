# Graphify

Graphify provides architecture and cross-module knowledge for this repository.

## Commands

```powershell
& .\scripts\windows\graphify\graphify.ps1 --help
& .\scripts\windows\graphify\graphify.ps1 update .
& .\scripts\windows\graphify\graphify.ps1 query "what are the main modules in this repo" --graph graphify-out\graph.json
& .\scripts\windows\graphify\graphify.ps1 explain "Calculator" --graph graphify-out\graph.json
```

If normal update does not create `graphify-out\GRAPH_REPORT.md`, run:

```powershell
& .\scripts\windows\graphify\build-initial-graph.ps1 -Path .
```

## Outputs

- `graphify-out/GRAPH_REPORT.md`
- `graphify-out/graph.json`
- `graphify-out/graph.html`
- `graphify-out/cache/`
