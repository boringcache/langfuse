#!/usr/bin/env bash

case "$1" in
  start)
    (
      result=0
      docker compose up -d --wait --wait-timeout 180 postgres redis minio clickhouse || result=$?
      printf '%s\n' "$result" > "$RUNNER_TEMP/deps.exit"
    ) > "$RUNNER_TEMP/deps.log" 2>&1 &
    ;;
  build)
    docker compose build --print > "$RUNNER_TEMP/bake.json"
    web_options=()
    if [[ "$BAKE_TARGET" == langfuse-web ]]; then
      web_options=(
        --mount-cache
        --tool-cache "turbo:$CACHE_TAG-turbo"
        --tool-cache "go:$CACHE_TAG-go"
      )
    fi
    bake_options=()
    if [[ "$BAKE_TARGET" == langfuse-web ]]; then
      bake_options=(--set "langfuse-web.args.NEXT_IGNORE_BUILD_ERRORS=true")
    fi
    boringcache docker --workspace "$CACHE_WORKSPACE" --tag "$CACHE_TAG" --write "${web_options[@]}" -- \
      docker buildx bake --load -f "$RUNNER_TEMP/bake.json" \
      --set "*.args.BASE_IMAGE=registry.access.redhat.com/ubi9/ubi:9.9" \
      --set "*.args.MICRO_BASE_IMAGE=registry.access.redhat.com/ubi9/ubi-micro:9.9" \
      "${bake_options[@]}" "$BAKE_TARGET"
    ;;
  verify)
    image="$COMPOSE_PROJECT_NAME-$BAKE_TARGET:latest"
    test "$(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$image")" = linux/amd64
    for _ in {1..190}; do
      test -s "$RUNNER_TEMP/deps.exit" && break
      sleep 1
    done
    cat "$RUNNER_TEMP/deps.log"
    test "$(cat "$RUNNER_TEMP/deps.exit")" = 0
    docker compose up --no-build --pull never -d --wait --wait-timeout 180 "$BAKE_TARGET"
    if [[ "$BAKE_TARGET" == langfuse-web ]]; then
      health_url=http://localhost:3000/api/public/health
    else
      health_url=http://localhost:3030/api/health
    fi
    curl --fail --silent --show-error --retry 10 --retry-delay 2 --retry-all-errors "$health_url"
    printf '\n'
    ;;
esac
