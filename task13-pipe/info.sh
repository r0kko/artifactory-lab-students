#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/../scripts/artifactory.sh"
url="$ARTIFACTORY_URL/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"

art_curl --fail "$url" |
  grep '"sha256"' | cut -d'"' -f4 | sort -u
