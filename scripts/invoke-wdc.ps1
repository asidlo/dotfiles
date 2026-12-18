param(
    [Parameter(Mandatory)][string]$ConfigFile,
    [Parameter(Mandatory)][string]$ArtifactRoot
)
$ErrorActionPreference = 'Stop'

function Confirm-DscAlias($Package) {
    # A Store update can leave WinGet's package-specific alias pointing at a removed version.
    $dsc = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps\$($Package.PackageFamilyName)\dsc.exe"
    for ($attempt = 1; $attempt -le 2; $attempt++) {
        try {
            $version = & $dsc --version
            if ($LASTEXITCODE -ne 0) { throw "dsc --version exited with code $LASTEXITCODE" }
            Write-Host "[wdc] $version"
            return
        } catch {
            if ($attempt -eq 2) { throw "Cannot start '$dsc' after re-registering DSC: $($_.Exception.Message)" }
            Write-Warning "[wdc] Cannot start '$dsc': $($_.Exception.Message) Re-registering DSC $($Package.Version)."
            Add-AppxPackage -Register -Path (Join-Path $Package.InstallLocation 'AppxManifest.xml') -DisableDevelopmentMode
        }
    }
}

function Expand-CompatibleDsc($Destination) {
    $nativeArch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    $arch = switch ($nativeArch) {
        'ARM64' { 'aarch64' }
        'AMD64' { 'x86_64' }
        default { throw "No DSC 3.2.3 build for $_" }
    }
    $hashes = @{
        aarch64 = '55560a41f1e2d2bc3c89347921a2bccbf22da7464e02365a568386df1d1ae9f2'
        x86_64  = 'e1e48218014c166bbbe0ee6364d1e9c2ab20ab5515ceda4eabd529a4bfd49881'
    }
    $cache = New-Item -ItemType Directory -Path (Join-Path $ArtifactRoot 'wdc') -Force
    $zip = Join-Path $cache.FullName "dsc-3.2.3-$arch.zip"
    $archive = $zip
    if (-not (Test-Path -LiteralPath $zip)) {
        $url = "https://github.com/PowerShell/DSC/releases/download/v3.2.3/DSC-3.2.3-$arch-pc-windows-msvc.zip"
        $archive = Join-Path $Destination 'download.zip'
        Invoke-WebRequest -Uri $url -OutFile $archive -UseBasicParsing
    }
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $hashes[$arch]) {
        throw "DSC archive failed SHA-256 verification: '$archive'."
    }
    if ($archive -ne $zip) { Move-Item -LiteralPath $archive -Destination $zip }
    Expand-Archive -LiteralPath $zip -DestinationPath $Destination
}

$package = Get-AppxPackage -Name Microsoft.DesiredStateConfiguration
if ($package) { Confirm-DscAlias $package }

$processorArgs = @()
$restoreSetting = $false
$temp = New-Item -ItemType Directory -Path (Join-Path $env:TEMP "wdc-$([guid]::NewGuid())")
try {
    # On reruns these units would rewrite the repo's settings.json through its symlink.
    $settingsPath = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
    if ((Get-Item -LiteralPath $settingsPath -Force -ErrorAction SilentlyContinue).LinkType -eq 'SymbolicLink') {
        Write-Host '[wdc] Keeping the linked Terminal font and default profile.'
        $config = Get-Content -LiteralPath $ConfigFile -Raw -Encoding UTF8
        $units = $config -split '(?m)(?=^- )'
        $ConfigFile = Join-Path $temp.FullName 'dev-config.winget'
        [IO.File]::WriteAllText($ConfigFile, (($units -notmatch '(?m)^  name: (SetCascadiaNfAsDefault|ps7default)\s*$') -join ''))
    }

    # WDC reboots before the registry units if vmcompute is absent. Don't leave
    # a machine-wide override enabled across that reboot: finally may never run.
    # microsoft/winget-cli#6770: WinGet 1.30 cannot deserialize DSC 3.3's registry capabilities.
    if ($package -and [version]$package.Version -ge [version]'3.3.0.0' -and
        [version](Get-AppxPackage -Name Microsoft.DesktopAppInstaller).Version -lt [version]'1.31.0.0' -and
        (Get-Service -Name vmcompute -ErrorAction SilentlyContinue)) {
        Write-Host '[wdc] Using DSC 3.2.3 for this configuration only.'
        Expand-CompatibleDsc $temp.FullName
        $processorArgs = @('--processor-path', (Join-Path $temp.FullName 'dsc.exe'))
        $settings = winget settings export --disable-interactivity | ConvertFrom-Json
        $enabled = $settings.adminSettings.ConfigurationProcessorPath
        if ($LASTEXITCODE -ne 0 -or $enabled -isnot [bool]) { throw 'Cannot read WinGet ConfigurationProcessorPath setting.' }
        if (-not $enabled) {
            winget settings --enable ConfigurationProcessorPath --disable-interactivity
            if ($LASTEXITCODE -ne 0) { throw "Cannot enable ConfigurationProcessorPath (exit $LASTEXITCODE)." }
            $restoreSetting = $true
        }
    }
    # Let the caller capture native stderr, including on Windows PowerShell.
    $ErrorActionPreference = 'Continue'
    winget configure --file $ConfigFile @processorArgs --accept-configuration-agreements --disable-interactivity
    $configureExit = $LASTEXITCODE
} finally {
    $ErrorActionPreference = 'Stop'
    try {
        if ($restoreSetting) {
            winget settings --disable ConfigurationProcessorPath --disable-interactivity
            if ($LASTEXITCODE -ne 0) { throw 'Failed to restore WinGet setting. Run: winget settings --disable ConfigurationProcessorPath' }
        }
    } finally {
        # Windows can hold the executable briefly after the processor exits.
        for ($attempt = 1; $attempt -le 3; $attempt++) {
            try {
                Remove-Item -LiteralPath $temp.FullName -Recurse -Force -Confirm:$false
                break
            } catch [System.IO.IOException] {
                if ($attempt -eq 3) { Write-Warning "[wdc] Could not clean up '$($temp.FullName)': $($_.Exception.Message)" }
                else { Start-Sleep -Seconds 1 }
            }
        }
    }
}
$global:LASTEXITCODE = $configureExit
