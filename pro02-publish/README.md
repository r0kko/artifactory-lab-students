# Скрипт публикации версий myapp

## Публикация

Передаём скрипту версию `1.1.0`. Собираем архив, отправляем его в Artifactory и проверяем `HTTP 201`. Скачиваем опубликованный архив обратно и сравниваем с исходным побайтно.

```text
Опубликовано: myapp-local/myapp/1.1.0/myapp-1.1.0.tar.gz (HTTP 201)
SHA-256: 4d6cf0481232fe448b0a05118e6aacd8afc4d8fe044aa2397560f88f9f258157
```

## Обработка отказа

Передаём неверный пароль для тестового запуска с версией 1.1.1. Artifactory возвращает `HTTP 401`, а скрипт завершает работу с кодом `1`. В списке версий 1.1.1 отсутствует.

```text
Ошибка публикации: HTTP 401
```

## Скрипт publish.sh

Запускаем скрипт с параметрами учебного стенда.

```text
#!/usr/bin/env bash
set -euo pipefail

task_dir=$(cd "$(dirname "$0")" && pwd)
source "$task_dir/../scripts/artifactory.sh"

version="${1:?Использование: ./publish.sh <версия> [каталог myapp]}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { printf 'Неверная версия.\n' >&2; exit 1; }
source_dir="${2:-$task_dir/../task11-new-version/myapp}"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

mkdir "$tmp/myapp"
cp "$source_dir/main.py" "$tmp/myapp/"
printf '%s\n' "$version" > "$tmp/myapp/VERSION"
file="myapp-$version.tar.gz"
COPYFILE_DISABLE=1 tar -czf "$tmp/$file" -C "$tmp/myapp" .
url="$ARTIFACTORY_URL/myapp-local/myapp/$version/$file"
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
printf 'Опубликовано: myapp-local/myapp/%s/%s (HTTP %s)\n' "$version" "$file" "$code"
printf 'SHA-256: %s\n' "$(shasum -a 256 "$tmp/$file" | cut -d' ' -f1)"
```
<div><hr></div>

# Pro 2. publish.sh — настоящий скрипт публикации

**Что делаем:** собираем в один скрипт всё, что делали руками в заданиях
6–14: упаковка, загрузка, проверка результата.

## Задание

Откройте `publish.sh`. ВПИШИТЕ три пропуска:

1. пароль;
2. команду упаковки каталога `myapp` в архив (задание 6);
3. HTTP-код успешной загрузки (подсказка: вы видели его в задании 14,
   и это не 200).

## Проверка

```bash
chmod +x publish.sh
./publish.sh 1.1.0
```

Должно напечатать «Опубликовано». А теперь намеренно испортите пароль
и запустите ещё раз: скрипт обязан честно написать про ошибку и выйти
с ненулевым кодом (`echo $?` — должно быть 1). Верните пароль.

## Бонус (необязательно)

Добавьте в конец обратное скачивание и сверку sha256 (задания 9–10) —
тогда скрипт сам доказывает, что артефакт доехал целым.

## Результат

**В отчёт:** скрипт и вывод успешного запуска.
