#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/../scripts/artifactory.sh"
repo="myapp-retention-local"
keep=2

versions=$(art_curl --fail "$ARTIFACTORY_URL/api/storage/$repo/myapp/" |
  jq -r '.children[] | select(.folder and (.uri | test("^/[0-9]+\\.[0-9]+\\.[0-9]+$"))) | .uri[1:]' |
  sort -V)

if [[ -z "$versions" ]]; then
  printf 'Нет версий для очистки.\n'
  exit 0
fi

total=$(printf '%s\n' "$versions" | wc -l | tr -d ' ')
printf 'Найдено версий: %s, оставляем последние %s\n' "$total" "$keep"
(( total > keep )) || exit 0

while IFS= read -r version; do
  art_curl --fail --request DELETE --output /dev/null \
    "$ARTIFACTORY_URL/$repo/myapp/$version/"
  printf 'Удалено: %s\n' "$version"
done < <(printf '%s\n' "$versions" | head -n "$((total - keep))")
