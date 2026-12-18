function Get-NfvToolchain {
  param([string]$RepoPath, [string]$VsConfigPath, [switch]$AllowMissingRepo)

  $cloudBuild = Join-Path $RepoPath 'CloudBuild.json'
  $globalJson = Join-Path $RepoPath 'global.json'
  $sdk = $null
  $components = @()
  if ($AllowMissingRepo -and -not (Test-Path -LiteralPath $cloudBuild) -and
      -not (Test-Path -LiteralPath (Join-Path $RepoPath '.git'))) {
    # -SkipNfvClone without a checkout retains the standalone Enterprise install.
    $minimum = [version]'17.0'
  } else {
    $tool = (Get-Content -LiteralPath $cloudBuild -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop).BuildTool
    $minimum = $tool.Version -as [version]
    if ($tool.Name -ne 'VisualStudio' -or -not $minimum) { throw "Invalid Visual Studio BuildTool in '$cloudBuild'." }
    $sdk = (Get-Content -LiteralPath $globalJson -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop).sdk.version
    if ($sdk -notmatch '^\d+\.\d+\.\d+$' -or -not ($sdk -as [version])) { throw "Invalid SDK version in '$globalJson'." }
    if (-not $VsConfigPath) {
      $legacy = Join-Path $RepoPath 'NFV.vsconfig'
      $VsConfigPath = if ($minimum.Major -eq 17 -and (Test-Path -LiteralPath $legacy -PathType Leaf)) {
        $legacy
      } else { Join-Path $RepoPath '.vsconfig' }
    }
  }

  $package = switch ($minimum.Major) {
    17 { 'Microsoft.VisualStudio.2022.Enterprise' }
    18 { 'Microsoft.VisualStudio.Enterprise' }
    default { throw "Unsupported NFV Visual Studio version '$minimum' in '$cloudBuild'." }
  }
  if ($VsConfigPath) {
    $VsConfigPath = (Resolve-Path -LiteralPath $VsConfigPath -ErrorAction Stop).ProviderPath
    $config = Get-Content -LiteralPath $VsConfigPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    if (-not $config.components -or $config.components -isnot [array]) { throw "No component list in '$VsConfigPath'." }
    foreach ($id in $config.components) {
      if ($id -isnot [string] -or [string]::IsNullOrWhiteSpace($id)) { throw "Invalid component ID in '$VsConfigPath'." }
    }
    $components = $config.components
  }
  [pscustomobject]@{
    RepoPath = $RepoPath
    Minimum = $minimum
    Range = "[$minimum,$($minimum.Major + 1).0)"
    Package = $package
    ConfigPath = $VsConfigPath
    Components = $components
    Sdk = $sdk
  }
}

function Get-NfvVisualStudio {
  param([string]$VersionRange, [string]$VsInstallPath, [switch]$ReadyOnly)

  $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
  if (-not (Test-Path -LiteralPath $vswhere)) { return }
  # The shell needs a launchable instance. Setup must also see pending restarts (3010).
  $options = if ($ReadyOnly) { @('-requires', 'Microsoft.Component.MSBuild') } else { @('-all', '-include', 'packages') }
  $raw = & $vswhere -sort -products Microsoft.VisualStudio.Product.Enterprise -version $VersionRange -format json @options
  if ($LASTEXITCODE) { throw "vswhere failed with exit code $LASTEXITCODE." }
  $instances = ($raw -join "`n") | ConvertFrom-Json -ErrorAction Stop
  foreach ($instance in $instances) {
    if ($VsInstallPath -and $instance.installationPath.TrimEnd('\') -ne $VsInstallPath.TrimEnd('\')) { continue }
    if (Test-Path -LiteralPath (Join-Path $instance.installationPath 'Common7\IDE\devenv.exe')) { return $instance }
  }
}

function Get-NfvSdkVersion($Toolchain) {
  $dotnet = Get-Command dotnet.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $dotnet) { return }
  # Use the SDK resolver in the checkout, not a runtime or a machine-wide SDK list.
  Push-Location -LiteralPath $Toolchain.RepoPath -ErrorAction Stop
  try {
    $ErrorActionPreference = 'Continue'
    $result = & $dotnet.Source --version 2>$null
    if ($LASTEXITCODE -eq 0) {
      $selected = "$($result | Select-Object -Last 1)".Trim()
      if (($selected -split '-', 2)[0] -as [version] -ge [version]$Toolchain.Sdk) { return $selected }
    }
  } finally {
    Pop-Location
  }
}

function Get-MissingNfvComponents($Toolchain, $Instance) {
  $installed = $Instance.packages.id
  $Toolchain.Components | Where-Object { $_ -notin $installed }
}

function Get-NfvAzureTarget($Toolchain, $Instance) {
  $project = Join-Path $Toolchain.RepoPath 'src\Packaging\TenantPackages\ApplicationGateway\Package\ApplicationGatewayTenant.ccproj'
  if (-not (Test-Path -LiteralPath $project -PathType Leaf)) { return }
  if (-not (Select-String -LiteralPath $project -SimpleMatch '$(CloudExtensionsDir)Microsoft.WindowsAzure.targets' -Quiet -ErrorAction Stop)) { return }
  Join-Path $Instance.installationPath "MSBuild\Microsoft\VisualStudio\v$($Toolchain.Minimum.Major).0\Windows Azure Tools\2.9\Microsoft.WindowsAzure.targets"
}
