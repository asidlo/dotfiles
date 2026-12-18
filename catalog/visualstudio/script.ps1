param(
  [string]$VsInstallPath,
  [string]$VsConfigPath,
  [string]$NfvRepoPath = 'Q:\src\Networking-nfv',
  [switch]$AllowMissingRepo
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\..\scripts\nfv-toolchain.ps1"

$setup = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\setup.exe'
$successCodes = @(0, 1641, 3010)
if ($VsConfigPath -and -not $PSBoundParameters.ContainsKey('NfvRepoPath')) {
  $NfvRepoPath = Split-Path -Parent (Resolve-Path -LiteralPath $VsConfigPath).ProviderPath
}
$toolchain = Get-NfvToolchain -RepoPath $NfvRepoPath -VsConfigPath $VsConfigPath -AllowMissingRepo:$AllowMissingRepo

function Install-ToolPackage([string]$Id, [string[]]$Options) {
  Write-Host "[vs] installing $Id via winget"
  & winget install --id $Id --exact --source winget --accept-source-agreements --accept-package-agreements --disable-interactivity --silent @Options
  if ($LASTEXITCODE -notin $successCodes) {
    throw "[vs] winget install $Id failed with exit code $LASTEXITCODE"
  }
}

if ($toolchain.Sdk) {
  $sdk = Get-NfvSdkVersion $toolchain
  if (-not $sdk) {
    $major = ([version]$toolchain.Sdk).Major
    Install-ToolPackage "Microsoft.DotNet.SDK.$major"
    $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
    $sdk = Get-NfvSdkVersion $toolchain
    if (-not $sdk) { throw "[vs] dotnet --version in '$NfvRepoPath' still cannot resolve SDK $($toolchain.Sdk) from global.json." }
  }
  Write-Host "[vs] NFV selected .NET SDK $sdk (global.json: $($toolchain.Sdk))"
}

# On a fresh machine the Visual Studio Installer supplies vswhere during setup.
Write-Host "[vs] Looking for Enterprise $($toolchain.Range)"
$instance = Get-NfvVisualStudio $toolchain.Range $VsInstallPath
if (-not $instance) {
  $options = @()
  if ($VsInstallPath) {
    if (Test-Path -LiteralPath (Join-Path $VsInstallPath 'Common7\IDE\devenv.exe')) {
      throw "[vs] '$VsInstallPath' does not match Enterprise $($toolchain.Range). Update that instance or omit -VsInstallPath."
    }
    $options = @('--location', $VsInstallPath)
  }
  Install-ToolPackage $toolchain.Package $options
  $instance = Get-NfvVisualStudio $toolchain.Range $VsInstallPath
  if (-not $instance) { throw "[vs] vswhere could not confirm Enterprise $($toolchain.Range) after install. Check -VsInstallPath and reboot requirements." }
}
$resolvedPath = $instance.installationPath
$VsConfigPath = $toolchain.ConfigPath
if ($instance.isRebootRequired) {
  Write-Warning "[vs] Restart Windows before making further changes to $resolvedPath, then rerun setup."
  return
}
if (-not $VsConfigPath) {
  Write-Host "[vs] Found $resolvedPath; no NFV checkout requested."
  return
}
if (-not (Get-MissingNfvComponents $toolchain $instance)) {
  Write-Host "[vs] All requested components already present in $resolvedPath"
  return
}

if (-not (Test-Path $setup)) {
  throw "[vs] Visual Studio Installer setup.exe not found at $setup"
}

Write-Host "[vs] applying config $VsConfigPath to $resolvedPath"
# setup.exe modify --config is additive only; it adds missing components and never removes components.
#
# Every value is quoted explicitly: Start-Process -ArgumentList joins the array
# with plain spaces and performs no quoting of its own, so an unquoted
# "C:\Program Files\Microsoft Visual Studio\...\Enterprise" reaches setup.exe as
# --installPath C:\Program, which it rejects with exit code 1.
$setupArgs = @(
  'modify',
  '--installPath', ('"{0}"' -f $resolvedPath),
  '--config', ('"{0}"' -f $VsConfigPath),
  '--quiet',
  '--norestart',
  '--nocache'
)
$process = Start-Process -FilePath $setup -ArgumentList $setupArgs -Wait -PassThru
if ($successCodes -notcontains $process.ExitCode) {
  $installerLog = Get-ChildItem $env:TEMP -Filter 'dd_installer_*.log' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime | Select-Object -Last 1
  $logHint = if ($installerLog) { " See $($installerLog.FullName) for details." } else { '' }
  throw "[vs] setup.exe modify failed with exit code $($process.ExitCode).$logHint"
}

Write-Host "[vs] config applied; setup.exe exit code $($process.ExitCode)"
if (@(1641, 3010) -contains $process.ExitCode) {
  Write-Host '[vs] a reboot is required to finalise the workload changes (the instance reports isComplete=0 until then)'
}
$instance = Get-NfvVisualStudio $toolchain.Range $resolvedPath
if (-not $instance) { throw "[vs] Could not verify $resolvedPath after importing $VsConfigPath." }
$missing = @(Get-MissingNfvComponents $toolchain $instance)
if ($missing.Count) {
  throw "[vs] $($missing.Count) requested components missing from $resolvedPath after import. Check architecture support and the installer log: $($missing -join ', ')"
}
Write-Host "[vs] Verified all $($toolchain.Components.Count) requested components."
