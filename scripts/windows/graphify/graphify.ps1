$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
$venvGraphifyExe = Join-Path $RepoRoot "venv\Scripts\graphify.exe"
$venvPythonExe = Join-Path $RepoRoot "venv\Scripts\python.exe"
$graphifyExe = Join-Path $env:APPDATA "Python\Python313\Scripts\graphify.exe"

if (Test-Path $venvGraphifyExe) {
    & $venvGraphifyExe @args
    exit $LASTEXITCODE
}

if (Test-Path $venvPythonExe) {
    & $venvPythonExe -m graphify @args
    exit $LASTEXITCODE
}

if (Test-Path $graphifyExe) {
    & $graphifyExe @args
    exit $LASTEXITCODE
}

python -m graphify @args
exit $LASTEXITCODE
