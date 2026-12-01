#!/usr/bin/env bash

case "$1" in
  build)
    boringcache docker --workspace "$CACHE_WORKSPACE" \
      --tag "$CACHE_TAG" --write -- \
      docker buildx build --load --pull --target runtime --build-arg "BUILD_ID=$SOURCE_SHA" \
      -f ai-gateway/Dockerfile -t langfuse-gateway:shadow .
    ;;
  verify)
    test "$(docker image inspect --format '{{.Os}}/{{.Architecture}}' langfuse-gateway:shadow)" = linux/amd64
    test "$(docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' langfuse-gateway:shadow | grep '^BUILD_ID=')" = "BUILD_ID=$SOURCE_SHA"
    bash ai-gateway/scripts/smoke-image.sh langfuse-gateway:shadow
    ;;
esac
