# Паспорт артефакта myapp 1.0.0

## Запрос паспорта

Запрашиваем сведения о `myapp-1.0.0.tar.gz` через Storage API. Параметры входа передаём `curl` через стандартный ввод. Artifactory возвращает `HTTP 200`.

```text
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-11-27T10:26:41.777Z",
  "createdBy" : "admin",
  "lastModified" : "2026-11-27T10:26:41.777Z",
  "modifiedBy" : "admin",
  "lastUpdated" : "2026-11-27T10:26:41.828Z",
  "downloadUri" : "http://127.0.0.1:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "358",
  "checksums" : {
    "sha1" : "10e5c0f43a73ad6a099aed6dec03a52dd83a2dce",
    "md5" : "9d4fde62485a3796eba743713f9d890c",
    "sha256" : "3705f873cdb68c6cd6ab894c9f57e87d2907b49201dd81e84ebb391d27f9a486"
  },
  "originalChecksums" : {
    "sha256" : "3705f873cdb68c6cd6ab894c9f57e87d2907b49201dd81e84ebb391d27f9a486"
  },
  "uri" : "http://127.0.0.1:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

## Поля паспорта

По полю `size` видим размер 358 байт. Поле `createdBy` указывает на `admin`, а `created` содержит время загрузки в UTC. Сверяем SHA-1, MD5 и SHA-256 с локальным архивом. Все три суммы совпадают. По `downloadUri` получаем URL для скачивания.

## Проверка папки

Запрашиваем папку `myapp-local/myapp` через тот же API. Получаем `HTTP 200`. В массиве `children` находим версии 1.0.0, 1.0.1.

<div><hr></div>

# Задание 12. Паспорт артефакта

**Что делаем:** запрашиваем у API всю информацию о файле.

**Зачем:** у каждого артефакта в Artifactory есть «паспорт»: размер,
контрольные суммы, кто и когда загрузил. Это основа аудита — всегда можно
ответить «кто привёз этот файл и когда».

## Шаг 1. Запросите информацию

```bash
cd ../task12-file-info
```

ВПИШИТЕ пароль:

```bash
curl -s -u admin:____ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz
```

## Шаг 2. Найдите в ответе

- `size` — размер в байтах;
- `createdBy` — кто загрузил;
- `created` — когда;
- `checksums` — три контрольные суммы;
- `downloadUri` — ссылка для скачивания (её вы уже использовали в задании 9).

## Шаг 3. Запросите информацию о папке

Тот же endpoint работает и для папок:

```bash
curl -s -u admin:ВАШ_ПАРОЛЬ \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/
```

В ответе — список `children`: ваши версии `1.0.0` и `1.0.1`.
Этот список пригодится в pro-заданиях.

## Результат

Вы умеете получать информацию о любом файле и папке в хранилище.

**В отчёт:** JSON «паспорта» файла из шага 1.
