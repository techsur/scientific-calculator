param(
    [string]$Path = "."
)

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
$venvPythonExe = Join-Path $RepoRoot "venv\Scripts\python.exe"

if (Test-Path $venvPythonExe) {
    & $venvPythonExe .\scripts\windows\graphify\build_initial_graph.py $Path
    exit $LASTEXITCODE
}

python .\scripts\windows\graphify\build_initial_graph.py $Path
exit $LASTEXITCODE
