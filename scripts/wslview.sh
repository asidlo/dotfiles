#!/bin/bash
# Single-target wslview fallback for bin/open and the WSL browser bridge.
set -eu

target=${1:?Usage: wslview <file-or-url>}
if [ -e "$target" ]; then
	target=$(wslpath -w "$target")
fi

# Pass the target as data: cmd.exe parses '&' in URLs as a command separator.
export DOTFILES_OPEN_TARGET="$target"
export WSLENV="DOTFILES_OPEN_TARGET/w${WSLENV:+:$WSLENV}"
exec powershell.exe -NoProfile -NonInteractive -Command 'Start-Process -FilePath $env:DOTFILES_OPEN_TARGET -ErrorAction Stop'
