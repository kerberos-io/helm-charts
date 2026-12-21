#!/usr/bin/env bash
# mongodb.indexesEnabled renders MONGODB_INDEXES_ENABLED into mongodb-config.
set -euo pipefail

CHART_DIR="${1:-charts/hub}"

value() {
  helm template hub "$CHART_DIR" "$@" --show-only templates/configMaps/configmap-mongodb.yaml |
    awk '$1 == "MONGODB_INDEXES_ENABLED:" { print $2 }'
}

expect() {
  local want="$1"; shift
  local got
  got="$(value "$@")"
  if [[ "$got" != "$want" ]]; then
    printf 'MONGODB_INDEXES_ENABLED: got %s, want %s (args: %s)\n' "$got" "$want" "$*" >&2
    exit 1
  fi
}

expect '"true"'
expect '"false"' --set mongodb.indexesEnabled=false
expect '"true"' --set mongodb.indexesEnabled=true
expect '"false"' --set-string mongodb.indexesEnabled=false
expect '"true"' --set mongodb.indexesEnabled=null
echo "OK: mongodb.indexesEnabled renders MONGODB_INDEXES_ENABLED"
