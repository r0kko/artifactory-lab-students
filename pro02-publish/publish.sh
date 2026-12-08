#!/usr/bin/env bash
set -euo pipefail

task_dir=$(cd "$(dirname "$0")" && pwd)
source "$task_dir/../scripts/artifactory.sh"

: "${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"

version="${1:?Использование: ./publish.sh <версия> [каталог myapp]}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { printf 'Неверная версия.\n' >&2; exit 1; }
source_dir="${2:-$task_dir/myapp}"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

mkdir "$tmp/myapp"
cp "$source_dir/main.py" "$tmp/myapp/"
printf '%s\n' "$version" > "$tmp/myapp/VERSION"
file="myapp-$version.tar.gz"
COPYFILE_DISABLE=1 tar -czf "$tmp/$file" -C "$tmp/myapp" .
repository="${ARTIFACTORY_REPOSITORY:-myapp-local}"
url="$ARTIFACTORY_URL/$repository/myapp/$version/$file"
code=$(art_curl --output /dev/null --write-out '%{http_code}' --upload-file "$tmp/$file" "$url")
if [[ "$code" != 201 ]]; then
  printf 'Ошибка публикации: HTTP %s\n' "$code" >&2
  exit 1
fi

art_curl --fail --output "$tmp/download.tar.gz" "$url"
if ! cmp -s "$tmp/$file" "$tmp/download.tar.gz"; then
  printf 'Ошибка сверки: загруженный и скачанный архивы различаются.\n' >&2
  exit 1
fi
printf 'Опубликовано: %s/myapp/%s/%s (HTTP %s)\n' "$repository" "$version" "$file" "$code"
printf 'SHA-256: %s\n' "$(shasum -a 256 "$tmp/$file" | cut -d' ' -f1)"
