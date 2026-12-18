# Run with pwsh -NoProfile -NonInteractive -File .\tests\dotfiles-links.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$task = Join-Path $root 'catalog\dotfiles-links\script.ps1'
$profileDir = New-Item -ItemType Directory -Path (Join-Path $env:TEMP "dotfiles-links-$([guid]::NewGuid())")
$drive, $path, $local = $env:HOMEDRIVE, $env:HOMEPATH, $env:LOCALAPPDATA

try {
  $env:HOMEDRIVE = $profileDir.PSDrive.Root.TrimEnd('\')
  $env:HOMEPATH = $profileDir.FullName.Substring($env:HOMEDRIVE.Length)
  $env:LOCALAPPDATA = Join-Path $profileDir.FullName 'AppData\Local'
  $clink = Join-Path $env:LOCALAPPDATA 'clink'
  $nvim = Join-Path $env:LOCALAPPDATA 'nvim'
  $terminal = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState'
  New-Item -ItemType Directory -Path $clink, $nvim, $terminal -Force | Out-Null
  New-Item -ItemType File -Path "$nvim\init.lua", "$clink\clink_settings", "$terminal\settings.json" | Out-Null
  Set-Content -LiteralPath "$terminal\settings.json.pre-link.bak" -Value 'previous'

  $history = [IO.File]::Open("$clink\clink_history", 'CreateNew', 'ReadWrite', 'None')
  try {
    & $task
    & $task
  } finally {
    $history.Dispose()
  }

  foreach ($file in "$clink\clink_history", "$clink\clink_settings.pre-link.bak", "$nvim.pre-link.bak\init.lua", "$terminal\settings.json.pre-link.bak.1") {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing original file: $file" }
  }
  if ((Get-Content -LiteralPath "$terminal\settings.json.pre-link.bak") -ne 'previous') { throw 'Overwrote earlier backup' }
  if ((Get-Item -LiteralPath "$clink\clink_settings").Target -ne "$root\clink\clink_settings") {
    throw 'Clink settings not linked'
  }
  if ((Get-Item -LiteralPath $nvim).Target -ne "$root\nvim\lazynvim") { throw 'Neovim not linked' }
} finally {
  $env:HOMEDRIVE, $env:HOMEPATH, $env:LOCALAPPDATA = $drive, $path, $local
  Get-ChildItem -LiteralPath $profileDir.FullName -Recurse -Force -Attributes ReparsePoint |
    ForEach-Object { $_.Delete() }
  Remove-Item -LiteralPath $profileDir.FullName -Recurse -Force -Confirm:$false
}
