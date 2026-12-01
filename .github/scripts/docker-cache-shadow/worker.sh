#!/usr/bin/env bash

case "$1" in
  build)
    boringcache docker --workspace "$CACHE_WORKSPACE" \
      --tag "$CACHE_TAG" --write \
      --tool-cache "turbo:$CACHE_TAG-turbo" -- \
      docker buildx build --load --build-arg "NEXT_PUBLIC_BUILD_ID=$SOURCE_SHA" \
      -f worker/Dockerfile -t langfuse-worker:shadow .
    ;;
  verify)
    test "$(docker image inspect --format '{{.Os}}/{{.Architecture}}' langfuse-worker:shadow)" = linux/amd64
    test "$(docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' langfuse-worker:shadow | grep '^BUILD_ID=')" = "BUILD_ID=$SOURCE_SHA"
    docker run --rm --network none --workdir /app/worker --entrypoint node \
      langfuse-worker:shadow -e '
        const assert = require("node:assert/strict");
        const fs = require("node:fs");
        assert.notEqual(process.getuid(), 0);
        assert.ok(fs.statSync("dist/index.js").isFile());
        assert.ok(fs.statSync("/usr/share/licenses/langfuse-native/THIRD_PARTY_LICENSES.txt").size > 0);
        require("@langfuse/native").hello("cache-shadow");
      '
    ;;
esac
