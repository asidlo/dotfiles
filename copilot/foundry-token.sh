#!/bin/bash
# Prints an Entra access token for Microsoft Foundry. Copilot CLI runs this as the
# `apiKeyCommand` of the "foundry" provider in ~/.copilot/providers.json (written
# by bin/copilot-providers-merge from install.sh), so no API key is stored on disk.
# Linux/WSL counterpart of foundry-token.ps1.
#
# Copilot runs the command before *every* model request, and `az` takes 2-3s, so
# the token is cached until 5 minutes before it expires.

set -euo pipefail

cache="${XDG_CACHE_HOME:-$HOME/.cache}/copilot-foundry/token"

token=""
expires_on=0
if [ -r "$cache" ]; then
  { IFS= read -r token && IFS= read -r expires_on; } <"$cache" || true
  if [ -n "$token" ] && [[ "$expires_on" =~ ^[0-9]+$ ]] && [ "$expires_on" -gt $(($(date +%s) + 300)) ]; then
    printf '%s\n' "$token"
    exit 0
  fi
fi

if ! out=$(az account get-access-token --resource https://cognitiveservices.azure.com --query '[accessToken, expires_on]' -o tsv); then
  echo "foundry-token: az account get-access-token failed; run 'az login'." >&2
  exit 1
fi
# tsv puts the two values on separate lines (or one tab-separated line); handle both.
read -r token expires_on <<<"$(printf '%s' "$out" | tr '\n\t' '  ')"
if [ -z "$token" ]; then
  echo "foundry-token: az returned no token." >&2
  exit 1
fi

# Older az builds don't return expires_on; caching is then skipped, not broken.
[[ "${expires_on:-}" =~ ^[0-9]+$ ]] || expires_on=0
mkdir -p "$(dirname "$cache")"
(umask 077 && printf '%s\n%s\n' "$token" "$expires_on" >"$cache")
printf '%s\n' "$token"
