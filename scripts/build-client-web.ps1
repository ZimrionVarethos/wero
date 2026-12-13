$ErrorActionPreference = 'Stop'
$repoPath = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
& node (Join-Path $repoPath 'web/scripts/sync-learning-content.cjs')
if ($LASTEXITCODE -ne 0) { throw 'Learning content sync failed' }
$stagePath = Join-Path $repoPath '.temp\flutter-client'
if (Test-Path -LiteralPath $stagePath) {
    $resolvedStage = (Resolve-Path -LiteralPath $stagePath).Path
    if ($resolvedStage -ne $stagePath -or ((Get-Item -LiteralPath $stagePath).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unexpected staging directory' }
    Remove-Item -LiteralPath $stagePath -Recurse -Force
}
New-Item -ItemType Directory -Path $stagePath -Force | Out-Null
foreach ($folder in @('lib', 'assets')) {
    Copy-Item -LiteralPath (Join-Path $repoPath $folder) -Destination (Join-Path $stagePath $folder) -Recurse
}
foreach ($name in @('pubspec.yaml', 'pubspec.lock', 'analysis_options.yaml', '.metadata')) {
    Copy-Item -LiteralPath (Join-Path $repoPath $name) -Destination (Join-Path $stagePath $name)
}
Get-ChildItem -LiteralPath $repoPath -Filter '*.png' -File | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $stagePath $_.Name)
}
$stageWeb = Join-Path $stagePath 'web'
New-Item -ItemType Directory -Path $stageWeb -Force | Out-Null
foreach ($name in @('index.html', 'manifest.json', 'favicon.png', 'mobile-shell.js')) {
    Copy-Item -LiteralPath (Join-Path $repoPath ('web\' + $name)) -Destination (Join-Path $stageWeb $name)
}
Copy-Item -LiteralPath (Join-Path $repoPath 'web\icons') -Destination (Join-Path $stageWeb 'icons') -Recurse
$defines = Join-Path $repoPath '.temp\flutter-defines.json'
if (-not (Test-Path -LiteralPath $defines)) { throw 'Run node web/scripts/mobile-config.cjs first.' }
Push-Location $stagePath
try {
    & flutter pub get --offline
    if ($LASTEXITCODE -ne 0) { throw 'Staging dependency resolution failed' }
    & flutter build web --base-href=/app/ --dart-define-from-file=$defines --no-pub --no-tree-shake-icons --no-wasm-dry-run
    if ($LASTEXITCODE -ne 0) { throw 'Flutter web build failed' }
} finally { Pop-Location }
$artifact = Join-Path $stagePath 'build\web'
$forbidden = Get-ChildItem -LiteralPath $artifact -Recurse -Force | Where-Object { $_.Name -match '^\.env' -or $_.Name -in @('node_modules','.next','src') }
if ($forbidden) { throw 'Unexpected backend files in Flutter build' }
Write-Output ('Isolated Flutter web build ready: ' + $artifact)
