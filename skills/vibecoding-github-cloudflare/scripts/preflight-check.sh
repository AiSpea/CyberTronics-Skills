#!/usr/bin/env bash
set -euo pipefail

DEFAULT_ORG="AiSpea"

status_of() {
  if command -v "$1" >/dev/null 2>&1; then
    echo "ok"
  else
    echo "missing"
  fi
}

missing_commands=()
for cmd in git gh node npm; do
  if [[ "$(status_of "$cmd")" == "missing" ]]; then
    missing_commands+=("$cmd")
  fi
done

WRANGLER_CMD=()
wrangler_login_hint="wrangler login"
if command -v wrangler >/dev/null 2>&1; then
  WRANGLER_CMD=(wrangler)
elif command -v npx >/dev/null 2>&1; then
  WRANGLER_CMD=(npx --yes wrangler)
  wrangler_login_hint="npx wrangler login"
else
  missing_commands+=("wrangler")
fi

github_auth="logged_out"
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  github_auth="logged_in"
fi

cloudflare_auth="logged_out"
if ((${#WRANGLER_CMD[@]} > 0)) && "${WRANGLER_CMD[@]}" whoami >/dev/null 2>&1; then
  cloudflare_auth="logged_in"
fi

echo "default_github_org=${DEFAULT_ORG}"
echo "tool_git=$(status_of git)"
echo "tool_gh=$(status_of gh)"
echo "tool_node=$(status_of node)"
echo "tool_npm=$(status_of npm)"
if ((${#WRANGLER_CMD[@]} > 0)); then
  echo "tool_wrangler=ok"
else
  echo "tool_wrangler=missing"
fi

echo "github_auth=${github_auth}"
echo "cloudflare_auth=${cloudflare_auth}"

if [[ "${github_auth}" != "logged_in" ]]; then
  echo "next_github_login=gh auth login"
fi
if [[ "${cloudflare_auth}" != "logged_in" ]]; then
  echo "next_cloudflare_login=${wrangler_login_hint}"
fi

if ((${#missing_commands[@]} > 0)); then
  printf 'missing_commands=%s\n' "$(IFS=,; echo "${missing_commands[*]}")"
fi

exit_code=0
if ((${#missing_commands[@]} > 0)); then
  exit_code=2
fi
if [[ "${github_auth}" != "logged_in" || "${cloudflare_auth}" != "logged_in" ]]; then
  if [[ "${exit_code}" -eq 0 ]]; then
    exit_code=3
  fi
fi

exit "${exit_code}"
