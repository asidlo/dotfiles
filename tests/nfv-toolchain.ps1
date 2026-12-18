# Run with -NoProfile -NonInteractive. No VS installation or NFV checkout required.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$root\scripts\nfv-toolchain.ps1"
$task = Join-Path $root 'catalog\visualstudio\script.ps1'
$repo = (New-Item -ItemType Directory -Path (Join-Path $env:TEMP "nfv fixture $([guid]::NewGuid())")).FullName
$oldPrograms, $oldPath = ${env:ProgramFiles(x86)}, $env:Path
$state = @{ Sdk = ''; Installed = @(); Imports = @(); Missing = $false; Reboot = $false }

function Get-Command {
  param($Name, $CommandType, $ErrorAction)
  if ($Name -ne 'dotnet.exe') { throw "Unexpected command lookup: $Name" }
  @{ Source = 'Test-Dotnet' }
}
function Test-Dotnet {
  if ($PWD.Path -ne $repo -or $args[0] -ne '--version') { throw "SDK probe outside checkout: $PWD" }
  $global:LASTEXITCODE = if ($state.Sdk) { 0 } else { 1 }
  $state.Sdk
}
function winget {
  if ($args -notcontains '--silent' -or $args -notcontains '--disable-interactivity') { throw "Interactive install: $args" }
  $state.Installed += $args[2]
  if ($args[2] -eq 'Microsoft.DotNet.SDK.8') { $state.Sdk = '8.0.428' }
  $global:LASTEXITCODE = 0
}
function Start-Process {
  param($FilePath, $ArgumentList, [switch]$Wait, [switch]$PassThru)
  if ($ArgumentList -notcontains '--quiet' -or $ArgumentList -notcontains '--norestart') { throw 'Interactive VS modify' }
  $state.Imports += $ArgumentList[2]
  @{ ExitCode = 0 }
}

try {
  ${env:ProgramFiles(x86)} = $repo
  $installer = "$repo\Microsoft Visual Studio\Installer"
  $vswhere = "$installer\vswhere.exe"
  New-Item -ItemType File -Path $vswhere, "$installer\setup.exe", "$repo\17\Common7\IDE\devenv.exe", "$repo\18\Common7\IDE\devenv.exe" -Force | Out-Null
  Set-Item -Path "Function:\$vswhere" -Value {
    $global:LASTEXITCODE = 0
    if ($args -notcontains 'Microsoft.VisualStudio.Product.Enterprise') { throw 'Unscoped product search' }
    if ($args -contains '[17.14,18.0)') { $major = 17 }
    elseif ($args -contains '[18.10,19.0)') { $major = 18 }
    else { throw "Unexpected VS range: $args" }
    if ($major -eq 18 -and $state.Installed -notcontains 'Microsoft.VisualStudio.Enterprise') { return '[]' }
    if ($state.Reboot -and $args -notcontains '-all') { return '[]' }
    $packages = @(@{ id = 'MSBuild' })
    if (-not $state.Missing) { $packages += @{ id = "Tools$major" } }
    @{ installationPath = "$repo\$major"; packages = $packages; isRebootRequired = $state.Reboot } | ConvertTo-Json
  }

  Set-Content "$repo\CloudBuild.json" '{"BuildTool":{"Name":"VisualStudio","Version":"17.14"}}'
  Set-Content "$repo\global.json" '{"sdk":{"version":"8.0.420","RollForward":"latestMajor"}}'
  Set-Content "$repo\NFV.vsconfig" '{"components":["MSBuild","Tools17"]}'
  Set-Content "$repo\.vsconfig" '{"components":["MSBuild","Tools18"]}'
  & $task -NfvRepoPath $repo
  if ("$($state.Installed)" -ne 'Microsoft.DotNet.SDK.8' -or $state.Imports.Count) { throw 'Did not repair only the absent SDK' }

  Set-Content "$repo\CloudBuild.json" '{"BuildTool":{"Name":"VisualStudio","Version":"18.10"}}'
  Set-Content "$repo\global.json" '{"sdk":{"version":"10.0.405","rollForward":"latestMajor"}}'
  $state.Sdk = '10.0.405'
  & $task -NfvRepoPath $repo
  if ("$($state.Installed)" -ne 'Microsoft.DotNet.SDK.8 Microsoft.VisualStudio.Enterprise' -or $state.Imports.Count) {
    throw 'Migration did not install the matching release alongside VS 2022'
  }
  $state.Missing = $true
  try {
    & $task -NfvRepoPath $repo
    throw 'Accepted an incomplete workload import'
  } catch { if ($_.Exception.Message -notmatch 'missing .*Tools18') { throw } }
  if ("$($state.Imports)" -ne "`"$repo\18`"") { throw 'Modified the wrong instance or lost install path quoting' }

  $state.Reboot = $true
  $tc = Get-NfvToolchain $repo
  $instance = Get-NfvVisualStudio $tc.Range
  if (-not $instance.isRebootRequired -or (Get-NfvVisualStudio $tc.Range -ReadyOnly)) { throw 'Pending restart not handled' }
  $project = "$repo\src\Packaging\TenantPackages\ApplicationGateway\Package\ApplicationGatewayTenant.ccproj"
  New-Item -ItemType File -Path $project -Force | Out-Null
  Set-Content $project '<Import Project="$(CloudExtensionsDir)Microsoft.WindowsAzure.targets" />'
  $target = Get-NfvAzureTarget $tc $instance
  if ($target -notlike "$repo\18\MSBuild\*\v18.0\*\Microsoft.WindowsAzure.targets" -or (Test-Path -LiteralPath $target)) {
    throw 'Missing Azure target not identified for the selected instance'
  }
  Remove-Item -LiteralPath "$repo\.vsconfig"
  try {
    Get-NfvToolchain $repo
    throw 'Accepted stale legacy config on the migrated branch'
  } catch [System.Management.Automation.ItemNotFoundException] {}
} finally {
  ${env:ProgramFiles(x86)}, $env:Path = $oldPrograms, $oldPath
  Remove-Item -LiteralPath $repo -Recurse -Force -Confirm:$false
}
