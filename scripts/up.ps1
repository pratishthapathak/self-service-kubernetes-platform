param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('\Ahttps://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(?:\.git)?\z')]
    [string]$RepositoryUrl,
    [ValidatePattern('\A[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\z')]
    [string]$ApplicationName = 'paved-road-api',
    [ValidatePattern('\A[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\z')]
    [string]$TargetNamespace = 'paved-road'
)

$ErrorActionPreference = 'Stop'

foreach ($commandName in @('kind', 'kubectl')) {
    if (-not (Get-Command $commandName -ErrorAction SilentlyContinue)) {
        throw "Required command '$commandName' was not found on PATH."
    }
}

$clusterConfig = Join-Path $PSScriptRoot '..\kind\cluster.yaml'
$applicationPath = Join-Path $PSScriptRoot '..\platform\argocd\application.yaml'

kind create cluster --name paved-road --config $clusterConfig
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to create the kind cluster.'
}

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to create the Argo CD namespace.'
}

kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to install Argo CD.'
}

kubectl wait --namespace argocd --for=condition=Established crd/applications.argoproj.io --timeout=180s
if ($LASTEXITCODE -ne 0) {
    throw 'Argo CD Application CRD did not become ready.'
}

kubectl wait --namespace argocd --for=condition=available deployment/argocd-server --timeout=180s
if ($LASTEXITCODE -ne 0) {
    throw 'Argo CD server did not become available.'
}

$application = Get-Content -LiteralPath $applicationPath -Raw
$application = $application.Replace('__REPOSITORY_URL__', $RepositoryUrl)
$application = $application.Replace('__APPLICATION_NAME__', $ApplicationName)
$application = $application.Replace('__TARGET_NAMESPACE__', $TargetNamespace)
$application | kubectl apply -f -
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to apply the Argo CD Application.'
}

Write-Output 'Argo CD is watching the supplied repository. Check the Application with:'
Write-Output 'kubectl -n argocd get applications'
