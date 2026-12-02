# Хранение двух последних версий myapp

## Подготовка и очистка

В отдельном репозитории `myapp-retention-local` разместим версии от `1.0.0` до `1.0.4`. Отсортируем номера командой `sort -V` и удалим три самые ранние версии через DELETE.

```text
Найдено версий: 5, оставляем последние 2
Удалено: 1.0.0
Удалено: 1.0.1
Удалено: 1.0.2
```

## Проверка

В каталоге `pro01-cleanup` зададим `ARTIFACTORY_URL` и `ARTIFACTORY_PASSWORD` в окружении. Запросим папку `myapp` через Storage API. Из ответа выберем строки с `uri`. Повторим очистку и убедимся, что список остался прежним.

```text
source ../scripts/artifactory.sh
art_curl --fail "$ARTIFACTORY_URL/api/storage/myapp-retention-local/myapp/" | grep uri
    "uri" : "/1.0.3",
    "uri" : "/1.0.4",
  "uri" : "http://127.0.0.1:38881/artifactory/api/storage/myapp-retention-local/myapp"
```

## Скрипт cleanup.sh

Число удаляемых папок вычислим как `total - keep`. Если версий две или меньше, завершим скрипт до первого DELETE.

```text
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
```

<div><hr></div>

# Pro 1. Retention: чистка старых версий

**Что делаем:** скрипт, который оставляет только 2 последние версии myapp,
остальные удаляет.

**Зачем:** хранилище не резиновое. В проде действуют правила retention:
«храним N последних версий, остальное удаляем».

## Подготовка

Опубликуйте версии 1.0.0–1.0.4 (повторите задание 11 с разными версиями).

## Задание

Откройте `cleanup.sh`. Получение и сортировка списка версий уже написаны.
ВПИШИТЕ два пропуска:

1. пароль;
2. HTTP-метод, которым удаляют ресурс (таблица методов — в `slides.html`).

Запустите, затем проверьте список версий командой:

```bash
curl -s -u admin:ВАШ_ПАРОЛЬ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/ | grep uri
```

## Результат

Остались только `1.0.3` и `1.0.4`.

**В отчёт:** скрипт и вывод проверочной команды.

> На macOS `head -n -2` не работает — поэтому количество строк
> считается через `$((total - KEEP))`. Разберите этот приём.
