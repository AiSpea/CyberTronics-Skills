#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: scripts/create-github-repo.sh <project-dir> [github-org] [repo-name] [private|public]
USAGE
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

PROJECT_DIR="${1:-}"
GITHUB_ORG="${2:-AiSpea}"
REPO_NAME="${3:-}"
VISIBILITY="${4:-private}"

if [[ -z "${PROJECT_DIR}" ]]; then
  usage
  exit 1
fi

if [[ -z "${REPO_NAME}" ]]; then
  REPO_NAME="$(basename "${PROJECT_DIR}")"
fi

if [[ "${VISIBILITY}" != "private" && "${VISIBILITY}" != "public" ]]; then
  echo "error=visibility must be private or public" >&2
  exit 1
fi

if [[ ! -d "${PROJECT_DIR}" ]]; then
  echo "error=project directory does not exist: ${PROJECT_DIR}" >&2
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "error=gh CLI is required" >&2
  exit 1
fi
if ! command -v git >/dev/null 2>&1; then
  echo "error=git is required" >&2
  exit 1
fi
if ! gh auth status >/dev/null 2>&1; then
  echo "error=GitHub is not logged in. Run: gh auth login" >&2
  exit 1
fi

cd "${PROJECT_DIR}"

# Always initialize a repo at PROJECT_DIR when .git is missing.
# This avoids accidentally using a parent repository if PROJECT_DIR is nested.
if [[ ! -d .git ]]; then
  git init -b main >/dev/null 2>&1 || git init
fi

git branch -M main

git add .
if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
  if git diff --cached --quiet; then
    echo "error=nothing to commit in ${PROJECT_DIR}" >&2
    exit 1
  fi
  git commit -m "chore: initial commit"
elif ! git diff --cached --quiet; then
  git commit -m "chore: prepare Cloudflare bootstrap"
fi

repo_full_name="${GITHUB_ORG}/${REPO_NAME}"
repo_url="https://github.com/${repo_full_name}.git"

repo_exists=false
if gh repo view "${repo_full_name}" >/dev/null 2>&1; then
  repo_exists=true
fi

if git remote get-url origin >/dev/null 2>&1; then
  current_origin="$(git remote get-url origin)"
  if [[ "${current_origin}" != "${repo_url}" ]]; then
    git remote set-url origin "${repo_url}"
  fi
else
  git remote add origin "${repo_url}"
fi

if [[ "${repo_exists}" == "false" ]]; then
  if ! gh repo create "${repo_full_name}" "--${VISIBILITY}" --source=. --remote=origin --push; then
    echo "error=failed to create ${repo_full_name}. Check org access and repo name." >&2
    exit 1
  fi
else
  git push -u origin main
fi

if git show-ref --verify --quiet refs/heads/dev; then
  git checkout dev
else
  git checkout -b dev
fi
git push -u origin dev
git checkout main

echo "repo_url=https://github.com/${repo_full_name}"
echo "default_branches=main(production),dev(preview)"
