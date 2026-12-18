$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

function SafeLink($target, $link) {
  if (-not (Test-Path -LiteralPath $target)) { throw "Missing link target: $target" }
  $existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
  if ($existing) {
    if ($existing.LinkType -eq 'SymbolicLink' -and $existing.Target -eq $target) { return }
    if ($existing.LinkType -in 'SymbolicLink','Junction') {
      # Delete only the link, never the files in its target.
      $existing.Delete()
    } else {
      # terminal-profiles refreshes its own .dotfiles.bak after this step.
      $backup = "$link.pre-link.bak"
      for ($i = 1; Test-Path -LiteralPath $backup; $i++) { $backup = "$link.pre-link.bak.$i" }
      Rename-Item -LiteralPath $link -NewName (Split-Path -Leaf $backup) -Confirm:$false
      Write-Host "[links] backed up $link to $backup"
    }
  } else {
    $parent = Split-Path -Parent $link
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
  }
  New-Item -ItemType SymbolicLink -Path $link -Target $target -Confirm:$false | Out-Null
}

$terminalSettings = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
SafeLink "$root\powershell\settings.json" $terminalSettings
SafeLink "$root\powershell\icons" "$env:HOMEDRIVE$env:HOMEPATH\Pictures\icons"
SafeLink "$root\git\gitconfig.win.work" "$env:HOMEDRIVE$env:HOMEPATH\.gitconfig"
SafeLink "$root\zsh\starship.windows.toml" "$env:HOMEDRIVE$env:HOMEPATH\.config\starship.toml"
SafeLink "$root\nvim\lazynvim" "$env:LOCALAPPDATA\nvim"

# A running Clink holds its history open. Leave that directory and its state alone.
$clinkDir = Join-Path $env:LOCALAPPDATA 'clink'
$clink = Get-Item -LiteralPath $clinkDir -Force -ErrorAction SilentlyContinue
if ($clink -and -not $clink.LinkType -and $clink.PSIsContainer) {
  Get-ChildItem -LiteralPath "$root\clink" -Force |
    Where-Object { $_.Name -in 'modules','spec','clink_settings','clink_start.cmd' -or $_.Extension -eq '.lua' } |
    ForEach-Object { SafeLink $_.FullName (Join-Path $clinkDir $_.Name) }
} else {
  SafeLink "$root\clink" $clinkDir
}
