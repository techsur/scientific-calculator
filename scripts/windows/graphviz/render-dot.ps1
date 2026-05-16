param(
    [Parameter(Mandatory = $true)]
    [string] $InputPath,

    [string] $OutputPath
)

$ErrorActionPreference = "Stop"

$dot = Get-Command dot -ErrorAction SilentlyContinue
if (-not $dot) {
    throw "Graphviz dot was not found on PATH. Install Graphviz, then rerun this wrapper."
}

$ResolvedInput = Resolve-Path -LiteralPath $InputPath

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = [System.IO.Path]::ChangeExtension($ResolvedInput.Path, ".svg")
}

$OutputParent = Split-Path -Parent $OutputPath
if (-not [string]::IsNullOrWhiteSpace($OutputParent)) {
    New-Item -ItemType Directory -Force -Path $OutputParent | Out-Null
}

& $dot.Source "-Tsvg" $ResolvedInput.Path "-o" $OutputPath
exit $LASTEXITCODE
