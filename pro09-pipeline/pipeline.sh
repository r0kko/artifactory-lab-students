#!/usr/bin/env bash
set -euo pipefail

task_dir=$(cd "$(dirname "$0")" && pwd)
publish_dir="$task_dir/../pro02-publish"
deploy_dir="$task_dir/../pro03-deploy"
version="${1:?Использование: ./pipeline.sh <версия>}"

printf '=== Этап 1: публикация %s ===\n' "$version"
if [[ ! -f "$publish_dir/myapp/VERSION" || ! -f "$publish_dir/myapp/main.py" ||
      "$(< "$publish_dir/myapp/VERSION")" != "$version" ]]; then
  printf 'Ошибка публикации: исходники версии %s не найдены в pro02-publish/myapp.\n' "$version" >&2
  exit 1
fi
"$publish_dir/publish.sh" "$version" "$publish_dir/myapp"

printf '=== Этап 2: деплой ===\n'
"$deploy_dir/deploy.sh" "$deploy_dir/deploy"

printf '=== Этап 3: проверка ===\n'
actual=$(cat "$deploy_dir/deploy/VERSION")
if [[ "$actual" == "$version" ]]; then
  printf 'OK: в продуктиве версия %s\n' "$actual"
else
  printf 'ПРОВАЛ: просили %s, а развернулась %s\n' "$version" "$actual" >&2
  exit 1
fi
