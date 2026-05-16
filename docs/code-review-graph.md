# Code Review Graph

code-review-graph provides local review, changed-file, and impact-analysis memory.

## Commands

```powershell
& .\scripts\windows\code-review-graph\code-review-graph.ps1 --help
& .\scripts\windows\code-review-graph\code-review-graph.ps1 build --repo . --skip-flows
& .\scripts\windows\code-review-graph\code-review-graph.ps1 status --repo .
& .\scripts\windows\code-review-graph\code-review-graph.ps1 update --repo . --skip-flows
```

Use `--skip-flows` during normal development to keep graph refresh fast.

Generated database files under `.code-review-graph/` are local and ignored by git.
