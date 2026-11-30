#!/usr/bin/env bash

ARTIFACTORY_URL="${ARTIFACTORY_URL:-http://127.0.0.1:8081/artifactory}"

art_curl() {
  : "${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"
  local credentials="${ARTIFACTORY_USER:-admin}:$ARTIFACTORY_PASSWORD"
  credentials=${credentials//\\/\\\\}
  credentials=${credentials//\"/\\\"}
  credentials=${credentials//$'\n'/\\n}
  credentials=${credentials//$'\r'/\\r}
  printf 'user = "%s"\n' "$credentials" |
    curl --config - --basic --noproxy '*' --silent --show-error \
      --connect-timeout 5 --max-time 30 "$@"
}
