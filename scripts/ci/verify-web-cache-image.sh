#!/usr/bin/env bash
set -euo pipefail

image=langfuse-web-cache-pilot:local
test "$(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$image")" = linux/arm64
build_id=$(docker run --rm --network none --entrypoint node "$image" \
  -p "require('node:fs').readFileSync('/app/web/.next/BUILD_ID', 'utf8').trim()")
test "$build_id" = "${NEXT_PUBLIC_BUILD_ID:?}"
printf 'Verified linux/arm64 image with build ID %s\n' "$build_id"

override=$(mktemp)
cat > "$override" <<'YAML'
services:
  langfuse-web:
    image: langfuse-web-cache-pilot:local
    pull_policy: never
YAML

export TELEMETRY_ENABLED=false
compose=(docker compose --project-name web-cache-pilot -f docker-compose.build.yml -f "$override")
cleanup() {
  if [[ $1 != 0 ]]; then
    "${compose[@]}" ps -a || true
  fi
  "${compose[@]}" down --volumes || true
  rm -f "$override"
}
trap 'cleanup "$?"' EXIT

"${compose[@]}" up --no-build --wait --wait-timeout 180 langfuse-web
curl --fail --silent --show-error --retry 10 --retry-delay 2 --retry-all-errors \
  http://localhost:3000/api/public/health
printf '\n'
