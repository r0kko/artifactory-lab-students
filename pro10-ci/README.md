# Публикация архива из GitHub Actions в Artifactory

## Готовый publish.yml

Упакуем `myapp` через `tar`, передадим архив с флагом `-T` и проверим код 201. Адрес, имя пользователя и пароль возьмём из GitHub Secrets.

```text
name: Publish to Artifactory

on:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  build-and-publish:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          persist-credentials: false

      - name: Подготовить приложение
        run: |
          mkdir myapp
          printf '%s\n' "print('hello from CI')" > myapp/main.py
          printf '%s\n' "$GITHUB_RUN_NUMBER" > myapp/VERSION

      - name: Упаковать артефакт
        run: tar -czf "myapp-$GITHUB_RUN_NUMBER.tar.gz" -C myapp .

      - name: Опубликовать в Artifactory
        env:
          ARTIFACTORY_URL: ${{ secrets.ART_URL }}
          ARTIFACTORY_USER: ${{ secrets.ART_USER }}
          ARTIFACTORY_PASSWORD: ${{ secrets.ART_PASSWORD }}
        run: |
          : "${ARTIFACTORY_URL:?Задайте секрет ART_URL}" "${ARTIFACTORY_USER:?Задайте секрет ART_USER}"
          source scripts/artifactory.sh
          file="myapp-$GITHUB_RUN_NUMBER.tar.gz"
          code=$(art_curl --output /dev/null --write-out '%{http_code}' \
            -T "$file" "$ARTIFACTORY_URL/myapp-local/myapp/$GITHUB_RUN_NUMBER/$file")
          if [[ "$code" != 201 ]]; then
            printf 'Публикация не удалась: HTTP %s\n' "$code" >&2
            exit 1
          fi
          printf 'Опубликовано, код %s\n' "$code"
```

## Проверка

Проверим файл через `actionlint` и выполним команды на локальном Artifactory с тестовым номером 90109. Сверим скачанный архив и `VERSION`. В CI запуск привязан к коммиту, а среда и шаги заданы в workflow. На ноутбуке результат зависит от установленных программ и локальных настроек. Внешний запуск здесь не проводился.

<div><hr></div>

# Pro 10. Настоящий CI: GitHub Actions

**Что делаем:** переносим наш пайплайн из bash в GitHub Actions — сервис,
который сам запускает сборку при каждом push.

**Зачем:** пока вы запускали `publish.sh` руками. В жизни это делает
CI-сервер на каждый коммит. Файл-пайплайн лежит в репозитории
в `.github/workflows/`.

## Задание

Откройте `publish.yml`. Это workflow: при push в ветку main он собирает
архив и публикует его в Artifactory. ВПИШИТЕ три пропуска
(вы всё это уже делали руками):

1. команду упаковки каталога в архив;
2. флаг curl для загрузки файла;
3. код успешной загрузки.

Обратите внимание, откуда берутся адрес сервера и пароль: их кладут
в **Settings → Secrets** репозитория, а в workflow они подставляются
как `${{ secrets.ART_PASSWORD }}` — пароль никогда не хранят в коде
(вспомните pro05).

## Как это работает

- `on: push` — триггер: запуск при каждом пуше;
- `runs-on` — на какой машине выполняется;
- `steps` — те же шаги, что вы делали в терминале.

Проверить по-настоящему можно, если преподаватель выдал адрес
общего стенда: заполните Secrets и запушьте. Без сервера —
достаточно корректно заполненного файла.

## Результат

**В отчёт:** готовый `publish.yml`. Ответ письменно: чем запуск
пайплайна в CI отличается от запуска `publish.sh` на своём ноутбуке
(подумайте про воспроизводимость и «у меня работало»)?
