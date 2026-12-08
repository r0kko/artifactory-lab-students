#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/../scripts/artifactory.sh"
deploy_dir="${1:-deploy}"
repository="${ARTIFACTORY_REPOSITORY:-myapp-local}/myapp"

latest=$(art_curl --fail "$ARTIFACTORY_URL/api/storage/$repository/" |
  jq -r '.children[] | select(.folder and (.uri | test("^/[0-9]+\\.[0-9]+\\.[0-9]+$"))) | .uri[1:]' |
  sort -V | tail -n 1)
[[ -n "$latest" ]] || { printf 'Релизы не найдены.\n' >&2; exit 1; }

printf 'Последняя версия: %s\n' "$latest"
archive=$(mktemp)
trap 'rm -f -- "$archive"' EXIT
art_curl --fail --output "$archive" "$ARTIFACTORY_URL/$repository/$latest/myapp-$latest.tar.gz"
[[ "$(tar -xOzf "$archive" ./VERSION)" == "$latest" ]] ||
  { printf 'Версия в архиве не совпадает с версией в репозитории.\n' >&2; exit 1; }
mkdir -p "$deploy_dir"
tar -xzf "$archive" -C "$deploy_dir" ./VERSION ./main.py
printf 'Развёрнута версия: %s\n' "$(cat "$deploy_dir/VERSION")"
