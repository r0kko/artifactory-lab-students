#!/usr/bin/env bash
set -euo pipefail

task_dir=$(cd "$(dirname "$0")" && pwd)
source "$task_dir/../scripts/artifactory.sh"

archive="${1:-$task_dir/../task11-new-version/myapp-1.0.1.tar.gz}"
checksum="${2:-$(shasum -a 256 "$archive" | cut -d' ' -f1)}"
url="$ARTIFACTORY_URL/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz"

art_curl --fail-with-body -H "X-Checksum-Sha256: $checksum" \
  --upload-file "$archive" --write-out '\nHTTP-код: %{http_code}\n' "$url"
