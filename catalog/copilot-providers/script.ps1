param(
  [string]$ProvidersPath = (Join-Path $HOME '.copilot\providers.json')
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

# Merged, never symlinked: Copilot CLI writes models you add from /model into
# providers.json, API keys included, and this repo is public. A symlink would put
# those keys in the working tree. Only this repo's providers (and their models)
# are replaced; everything else in the file is kept.
$fragment = Get-Content -Raw (Join-Path $root 'copilot\providers.foundry.json') | ConvertFrom-Json
$tokenScript = Join-Path $root 'copilot\foundry-token.ps1'
$shell = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
$apiKeyCommand = "$shell -NoProfile -ExecutionPolicy Bypass -File `"$tokenScript`""
foreach ($p in $fragment.providers) {
  $p | Add-Member -NotePropertyName apiKeyCommand -NotePropertyValue $apiKeyCommand -Force
}
$ours = @($fragment.providers | ForEach-Object { $_.name })

$config = $null
if (Test-Path $ProvidersPath) {
  # Throws on invalid JSON, so a hand-broken file is reported instead of overwritten.
  $config = Get-Content -Raw $ProvidersPath | ConvertFrom-Json
}
if (-not $config) { $config = [pscustomobject]@{} }

$providers = @(@($config.providers) | Where-Object { $_ -and $ours -notcontains $_.name }) + @($fragment.providers)
$models = @(@($config.models) | Where-Object { $_ -and $ours -notcontains $_.provider }) + @($fragment.models)
$config | Add-Member -NotePropertyName providers -NotePropertyValue $providers -Force
$config | Add-Member -NotePropertyName models -NotePropertyValue $models -Force

New-Item -ItemType Directory -Force (Split-Path -Parent $ProvidersPath) | Out-Null
# No BOM: Windows PowerShell's -Encoding UTF8 writes one, and providers.json must be plain JSON.
[IO.File]::WriteAllText($ProvidersPath, ($config | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding $false))

$modelIds = ($fragment.models | ForEach-Object { "$($_.provider)/$($_.id)" }) -join ', '
Write-Host "[copilot-providers] wrote $ProvidersPath ($modelIds)"
Write-Host '[copilot-providers] restart Copilot CLI, then pick a model with /model. Needs az login.'
