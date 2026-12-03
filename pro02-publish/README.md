# Скрипт публикации версий myapp

## Публикация

Зададим `ARTIFACTORY_URL` и `ARTIFACTORY_PASSWORD` в окружении. Из каталога `pro02-publish` запустим `./publish.sh 1.1.0`. Возьмём `main.py` из папки `myapp`, а в `VERSION` запишем номер из аргумента. Загрузим архив, скачаем его обратно и сравним файлы побайтно.

```text
$ ./publish.sh 1.1.0
Опубликовано: myapp-local/myapp/1.1.0/myapp-1.1.0.tar.gz (HTTP 201)
SHA-256: eefd6147eb6412927457baae0dc29df57b996f9f740ca2dbb05a7f06f1340ebc
```

## Обработка отказа

Для версии `1.1.1` проверим отказ с неверным паролем. При `HTTP 401` скрипт вернёт код 1. В списке версий `1.1.1` нет.

```text
Ошибка публикации: HTTP 401
```

## Скрипт publish.sh

Если исходники лежат в другой папке, передадим путь вторым аргументом. Ниже приведена версия скрипта на этапе публикации.

```text
#!/usr/bin/env bash
set -euo pipefail

task_dir=$(cd "$(dirname "$0")" && pwd)
source "$task_dir/../scripts/artifactory.sh"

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
