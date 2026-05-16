# lean-ctx

lean-ctx is the optional shell-output and MCP context compression layer for this repo.

## Commands

```powershell
lean-ctx --version
lean-ctx doctor
lean-ctx -c "git status --short"
lean-ctx -c "Get-ChildItem -Recurse -File"
```

Use lean-ctx when command output is noisy or repeated file reads would waste context.

Do not install overlapping output compressors unless lean-ctx is not enough.
