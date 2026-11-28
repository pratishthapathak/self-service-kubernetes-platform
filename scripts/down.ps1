$ErrorActionPreference = 'Stop'

if (-not (Get-Command kind -ErrorAction SilentlyContinue)) {
    throw "Required command 'kind' was not found on PATH."
}

kind delete cluster --name paved-road
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to delete the kind cluster named paved-road.'
}
