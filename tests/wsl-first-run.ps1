# Run from elevated PowerShell with -NoProfile -NonInteractive.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$logs = New-Item -ItemType Directory -Path (Join-Path $env:TEMP "dotfiles-wsl-$([guid]::NewGuid())")
$distro = "Unregistered-$([guid]::NewGuid())"
$calls = @{ Winget = $false; Wsl = @() }

function winget {
  if ($args.Count -ne 2 -or $args[0] -ne 'configure' -or $args[1] -ne '--enable') { throw "Unexpected winget command: $args" }
  $calls.Winget = $true
  $global:LASTEXITCODE = 1
}
function dism.exe { $global:LASTEXITCODE = 0 }
function wsl.exe {
  $calls.Wsl += "$args"
  if ($args[0] -ne '--install') { throw 'The Windows Subsystem for Linux is not installed.' }
  $global:LASTEXITCODE = 3010
}

try {
  # Leave WSL absent on purpose: only the required Phase 5 check should fail.
  & "$root\install.ps1" -Distro $distro -NonInteractive -SkipWdc -SkipWslComfort -SkipPersonal -LogPath $logs.FullName *> $null
  $code = $LASTEXITCODE
  $file = Get-ChildItem -LiteralPath $logs.FullName -Filter '*.json'
  $ledger = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
  $failed = @($ledger | Where-Object Status -eq 'Failed')
  if (-not $calls.Winget -or $calls.Wsl.Count) { throw 'Preflight invoked the WSL stub or stopped before WinGet.' }
  $preflight = $ledger | Where-Object Task -eq 'winget-configure-enable'
  if ($preflight.Status -ne 'Warning' -or $preflight.ExitCode -ne 1) { throw 'WinGet preflight warning missing from the ledger.' }
  if ($code -ne 1 -or $failed.Count -ne 1 -or $failed[0].Task -ne 'wsl-distro-probe') {
    throw 'An unavailable distro must fail provisioning without running dependent tasks.'
  }

  & "$root\catalog\wsl-bootstrap\script.ps1" -Distro $distro -WarningAction SilentlyContinue
  if ($calls.Wsl.Count -ne 1 -or $calls.Wsl[0] -ne "--install -d $distro --no-launch") {
    throw "Expected an unattended distro install, got: $($calls.Wsl)"
  }
} finally {
  Remove-Item -LiteralPath $logs.FullName -Recurse -Force -Confirm:$false
}
