# Web image cache pilot

The pilot builds the web image on public UBI 9 with typechecking enabled. It
loads the image locally. Compare it with the same recipe and a native BuildKit
builder. Keep the release ID, platform, output type and source revision the same
in both jobs. Time the full job, including restore, export and cache writes.

## ARM64 on a GitHub runner

Connect a dedicated test workspace to the fork with a GitHub Machine connection.
Set `BORINGCACHE_DEFAULT_WORKSPACE` to that workspace. Use `ubuntu-24.04-arm`
and job permissions `contents: read` and `id-token: write`. After checkout, the
following steps use the committed Docker plan.

```yaml
- name: Set release build ID
  run: echo "NEXT_PUBLIC_BUILD_ID=$(git rev-parse HEAD)" >> "$GITHUB_ENV"
- name: Build web image
  uses: boringcache/one@6b680206950cc926444c045302370653fae538f1 # v1.50.0
  with:
    mode: docker
    trust-policy: publish
    fail-on-cache-error: true
```

Use `trust-policy: restore` for read-only trials. Check the embedded build ID
with the image's `node` executable before comparing timings.

## Share Turbo dependency outputs

The host `turbo` adapter and the Docker `tool-cache` use the same ARM64 task tag.
Use the host adapter in the workspace produced by `turbo prune web --docker`,
with the same lockfile, tool versions and build inputs as the Docker dependency
step. The existing test warmers use the full workspace and hash their `.env`.
Check the task hashes before assuming that entries from those jobs can be reused.

From the prepared workspace on an ARM64 Linux runner, seed the dependency tasks
and record their hashes:

```sh
boringcache turbo --tag langfuse-web-tasks-linux-arm64 --no-platform --no-git -- \
  pnpm exec turbo run build --filter='web^...' --cache=remote:rw --summarize
```

Start verification with `@langfuse/icons` and `@repo/eslint-plugin`. Compare
their task hashes, check for remote hits with a clean Docker builder, and check
the restored output bytes. Keep native outputs and the Next.js build cache in
their platform-specific scopes. The web bundle build runs directly and embeds
the requested build ID.

## Optional x64 remote worker

Set `LUXOR_API_KEY` on the caller and keep the x64 layer and task tags separate
from ARM64. Use the released CLI for the per-invocation worker selection.
Preview this command by adding `--dry-run` before `--`.

```sh
export NEXT_PUBLIC_BUILD_ID=$(git rev-parse HEAD)
boringcache docker --remote luxor \
  --tag langfuse-web-image-linux-amd64 \
  --tool-cache turbo:langfuse-web-tasks-linux-amd64 -- \
  docker buildx build --file web/Dockerfile --platform linux/amd64 \
  --build-arg NEXT_PUBLIC_BUILD_ID --tag langfuse-web-cache-pilot:local --load .
```
