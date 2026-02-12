#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: scripts/bootstrap-static.sh <project-dir> [app-title] [app-subtitle]
USAGE
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

PROJECT_DIR="${1:-}"
APP_TITLE="${2:-}"
APP_SUBTITLE="${3:-Build fast. Ship daily. Deploy on Cloudflare.}"

if [[ -z "${PROJECT_DIR}" ]]; then
  usage
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="${SCRIPT_DIR}/../assets/static-starter"

if [[ ! -d "${TEMPLATE_DIR}" ]]; then
  echo "error=template directory not found: ${TEMPLATE_DIR}" >&2
  exit 1
fi

if [[ -z "${APP_TITLE}" ]]; then
  APP_TITLE="$(basename "${PROJECT_DIR}" | tr '-' ' ')"
fi

if [[ -d "${PROJECT_DIR}" ]] && [[ -n "$(ls -A "${PROJECT_DIR}" 2>/dev/null)" ]]; then
  echo "error=target directory is not empty: ${PROJECT_DIR}" >&2
  exit 1
fi

mkdir -p "${PROJECT_DIR}"
cp -R "${TEMPLATE_DIR}"/. "${PROJECT_DIR}"/

escape_for_sed() {
  printf '%s' "$1" | sed -e 's/[\\/&]/\\\\&/g'
}

title_escaped="$(escape_for_sed "${APP_TITLE}")"
subtitle_escaped="$(escape_for_sed "${APP_SUBTITLE}")"
year_escaped="$(escape_for_sed "$(date +%Y)")"

for file in "${PROJECT_DIR}/index.html" "${PROJECT_DIR}/README.md"; do
  sed -i.bak "s|__APP_TITLE__|${title_escaped}|g" "${file}"
  sed -i.bak "s|__APP_SUBTITLE__|${subtitle_escaped}|g" "${file}"
  sed -i.bak "s|__YEAR__|${year_escaped}|g" "${file}"
  rm -f "${file}.bak"
done

package_name="$(basename "${PROJECT_DIR}" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9.-' '-')"
cat > "${PROJECT_DIR}/package.json" <<EOF_JSON
{
  "name": "${package_name}",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "python3 -m http.server 8788",
    "preview": "npx wrangler pages dev . --port 8788"
  }
}
EOF_JSON

echo "created_project_dir=${PROJECT_DIR}"
echo "next_step=cd ${PROJECT_DIR}"
echo "next_step=git init"
echo "next_step=python3 -m http.server 8788"
