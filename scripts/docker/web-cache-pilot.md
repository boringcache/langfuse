# Web Docker cache pilot

The manually dispatched pilot builds the web image on a standard GitHub ARM64
runner using public UBI 9. It runs the Next.js type check, loads the image
locally, verifies its build ID, and checks the web health endpoint with the
dependencies from `docker-compose.build.yml`.

Use the repository's existing Machine connection if it permits Cache read
and publish from this workflow on `main`. Otherwise, approve the repository
once through [Connect CI](https://boringcache.com/docs/cli#cli-auth). Set
`LANGFUSE_ARM64_WEB_SHADOW_WORKSPACE` to the workspace, then run **Web
Docker cache pilot** from `main`. The cache plan is in `web/.boringcache.toml`.

The Docker build retains layers and the Next.js incremental cache. Turbo caches
the web dependencies separately. The web bundle builds with the current
commit's build ID. An existing ARM64 CI job can share dependency outputs when
its task hashes match the pruned install in Docker. Keep native outputs scoped
by platform and verify the remote hits before relying on them.
