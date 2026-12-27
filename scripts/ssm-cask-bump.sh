#!/usr/bin/env bash
# Bring Casks/ssm.rb up to ssm-app's latest release through ssm-app's own tap-cask.sh.
# Usage: ssm-cask-bump.sh <ssm-app checkout>. GH_TOKEN needs contents and PR write.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
app="${1:?usage: ssm-cask-bump.sh <ssm-app checkout>}"

latest="$(gh release view --repo coilyco/ssm-app --json tagName --jq .tagName)"
latest="${latest#v}"
cask="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$root/Casks/ssm.rb")"
[ -n "$cask" ] || { echo "ssm-cask-bump: no version in Casks/ssm.rb" >&2; exit 1; }

if [ "$(printf '%s\n%s\n' "$cask" "$latest" | sort -V | tail -1)" = "$cask" ]; then
  echo "the cask carries $cask, ssm-app's latest release is $latest"
  exit 0
fi
branch="ssm-cask-$latest"
if git -C "$root" ls-remote --exit-code --heads origin "$branch" > /dev/null 2>&1; then
  echo "$branch is already pushed, merge or close its pull request first"
  exit 0
fi
gh auth setup-git
bash "$app/scripts/tap-cask.sh" "$latest"
