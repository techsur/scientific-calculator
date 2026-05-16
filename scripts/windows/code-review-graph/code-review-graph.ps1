param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]] $CodeReviewGraphArgs
)

$ErrorActionPreference = "Stop"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
$CodeReviewGraphExe = Join-Path $RepoRoot "venv\Scripts\code-review-graph.exe"

if (-not (Test-Path -LiteralPath $CodeReviewGraphExe)) {
    $Command = Get-Command code-review-graph -ErrorAction SilentlyContinue
    if (-not $Command) {
        throw "code-review-graph was not found. Use the project venv or install code-review-graph first."
    }
    $CodeReviewGraphExe = $Command.Source
}

if ($CodeReviewGraphArgs.Count -eq 0) {
    & $CodeReviewGraphExe --help
    exit $LASTEXITCODE
}

$TempIndex = Join-Path ([System.IO.Path]::GetTempPath()) ("code-review-graph-index-" + [guid]::NewGuid().ToString("N"))
$PreviousGitIndex = $env:GIT_INDEX_FILE

$GraphPaths = @(
    ".dependency-cruiser.js",
    ".codex",
    ".gitignore",
    ".graphifyignore",
    "AGENTS.md",
    "LEAN-CTX.md",
    "README.md",
    "android",
    "config",
    "docs",
    "ios",
    "lib",
    "package.json",
    "public",
    "pubspec.yaml",
    "scripts",
    "src",
    "test",
    "tests"
)

Push-Location $RepoRoot
try {
    $env:GIT_INDEX_FILE = $TempIndex
    git read-tree --empty | Out-Null

    $ExistingPaths = @()
    foreach ($Path in $GraphPaths) {
        if (Test-Path -LiteralPath (Join-Path $RepoRoot $Path)) {
            $ExistingPaths += $Path
        }
    }

    if ($ExistingPaths.Count -gt 0) {
        git add -N -- $ExistingPaths | Out-Null
    }

    & $CodeReviewGraphExe @CodeReviewGraphArgs
    $ExitCode = $LASTEXITCODE
}
finally {
    if ([string]::IsNullOrEmpty($PreviousGitIndex)) {
        Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue
    }
    else {
        $env:GIT_INDEX_FILE = $PreviousGitIndex
    }

    if (Test-Path -LiteralPath $TempIndex) {
        Remove-Item -LiteralPath $TempIndex -Force
    }

    Pop-Location
}

exit $ExitCode
