param([string]$NodePath = 'node')

$ErrorActionPreference = 'Stop'
$repoPath = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
Push-Location $repoPath
try {
    & $NodePath 'web/scripts/mobile-config.cjs'
    if ($LASTEXITCODE -ne 0) { throw 'Mobile configuration failed' }
    & (Join-Path $PSScriptRoot 'build-client-web.ps1')
    & $NodePath 'web/scripts/sync-flutter-web.cjs'
    if ($LASTEXITCODE -ne 0) { throw 'Mobile demo sync failed' }
    & $NodePath 'web/scripts/check-public-artifacts.cjs'
    if ($LASTEXITCODE -ne 0) { throw 'Public artifact check failed' }
    Write-Output 'Mobile demo updated. Open /demo on the Next.js server. Include web/public/app when pushing to Vercel.'
} finally { Pop-Location }
