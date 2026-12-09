#!/bin/bash
set -euo pipefail

fetch() {
  docker compose --env-file "$IMAGES_ENV" exec -T web bash -c \
    'exec 3<>/dev/tcp/127.0.0.1/8080 && printf "GET %s HTTP/1.0\r\nHost: localhost\r\n\r\n" "$1" >&3 && cat <&3' fetch "$1"
}

expect() {
  local path=$1 status=$2 marker=$3 reply first
  reply=$(fetch "$path" | tr -d '\r')
  first=${reply%%$'\n'*}
  echo "GET ${path} -> ${first}"
  if [[ $first != "HTTP/1.1 ${status}"* ]]; then
    echo "::error title=smoke::GET ${path} answered '${first}', expected ${status}"
    return 1
  fi
  if [[ $reply != *"$marker"* ]]; then
    echo "::error title=smoke::GET ${path} answered ${status} without '${marker}'"
    return 1
  fi
}

failed=0
expect /actuator/health/readiness 200 '"status":"UP"' || failed=1
expect /api/me 401 'WWW-Authenticate: Bearer' || failed=1
expect / 200 '<div id="root">' || failed=1
exit "$failed"
