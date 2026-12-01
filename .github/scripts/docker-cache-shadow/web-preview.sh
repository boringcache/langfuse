#!/usr/bin/env bash

case "$1" in
  build)
    boringcache docker --workspace "$CACHE_WORKSPACE" \
      --tag "$CACHE_TAG" --write --mount-cache \
      --tool-cache "turbo:$CACHE_TAG-turbo" --tool-cache "go:$CACHE_TAG-go" \
      -- docker buildx build --load \
      --build-arg "NEXT_PUBLIC_BUILD_ID=$SOURCE_SHA" \
      --build-arg NEXT_PUBLIC_SIGN_UP_DISABLED=false \
      --build-arg NEXT_PUBLIC_LANGFUSE_CLOUD_REGION=DEV \
      --build-arg NEXT_PUBLIC_PREVIEW_DEMO_AUTO_SIGN_IN=true \
      --build-arg "NEXT_PUBLIC_PREVIEW_PR_URL=$GITHUB_SERVER_URL/$SOURCE_REPOSITORY/commit/$SOURCE_SHA" \
      --build-arg NEXT_PUBLIC_PREVIEW_PR_AUTHOR=langfuse \
      --build-arg "NEXT_PUBLIC_PREVIEW_LAST_UPDATED=$(TZ=UTC git show -s --date=iso-strict-local --format=%cd HEAD)" \
      -f web/Dockerfile -t langfuse-web:preview-shadow .
    ;;
  verify)
    test "$(docker image inspect --format '{{.Os}}/{{.Architecture}}' langfuse-web:preview-shadow)" = linux/amd64
    actual=$(docker run --rm --network none --entrypoint node langfuse-web:preview-shadow \
      -p "require('node:fs').readFileSync('/app/web/.next/BUILD_ID', 'utf8').trim()")
    test "$actual" = "$SOURCE_SHA"
    printf 'Verified web preview build ID %s\n' "$actual"
    ;;
esac
