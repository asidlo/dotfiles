# Prints an Entra access token for Microsoft Foundry. Copilot CLI runs this as the
# `apiKeyCommand` of the "foundry" provider in ~/.copilot/providers.json (see
# catalog/copilot-providers), so no API key is ever written to disk in plain text.
#
# Copilot runs the command before *every* model request, and `az` takes 2-3s, so
# the token is cached until 5 minutes before it expires (a cached call is <1s).
$ErrorActionPreference = 'Stop'

$cacheDir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'copilot-foundry'
$cache = Join-Path $cacheDir 'token.json'

if (Test-Path $cache) {
  try {
    $cached = Get-Content -Raw $cache | ConvertFrom-Json
    if ([DateTimeOffset]::FromUnixTimeSeconds([int64]$cached.expires_on) -gt [DateTimeOffset]::UtcNow.AddMinutes(5)) {
      $cached.accessToken
      exit 0
    }
  } catch {
    # Corrupt or old-format cache: fall through and fetch a new token.
  }
}

# Point az at an empty extension dir. Token issuance only needs core az, and a
# broken installed extension (e.g. an access-denied azure-devops folder) would
# otherwise crash every az command before it gets to the token.
$env:AZURE_EXTENSION_DIR = Join-Path ([IO.Path]::GetTempPath()) 'az-noext'
New-Item -ItemType Directory -Force $env:AZURE_EXTENSION_DIR | Out-Null

$raw = & az account get-access-token --resource https://cognitiveservices.azure.com -o json
if ($LASTEXITCODE -ne 0) { throw "az account get-access-token failed (exit $LASTEXITCODE); run 'az login'." }
$token = ($raw | Out-String) | ConvertFrom-Json

New-Item -ItemType Directory -Force $cacheDir | Out-Null
[pscustomobject]@{ accessToken = $token.accessToken; expires_on = $token.expires_on } |
  ConvertTo-Json | Set-Content -Path $cache
$token.accessToken
