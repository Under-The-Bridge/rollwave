#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PATH:$HOME/.local/opt/github-cli/usr/bin"
owner=$(gh api user --jq .login)
repo="$owner/rollwave"
if ! git remote get-url origin >/dev/null 2>&1; then
 gh repo create "$repo" --public --source=. --remote=origin
fi
[[ "$(git remote get-url origin)" == *github.com[:/]"$repo"* ]] || exit 1
git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push -u origin main
if ! gh api "repos/$repo/pages" --jq .html_url 2>/dev/null; then
 gh api -X POST "repos/$repo/pages" -f 'source[branch]=main' -f 'source[path]=/' --jq .html_url
fi
