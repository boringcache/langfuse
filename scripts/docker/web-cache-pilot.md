# Web Docker cache pilot

The manually dispatched pilot builds the web image on a standard GitHub ARM64
runner using public UBI 9. It runs the Next.js type check, loads the image
locally, verifies its build ID, and checks the web health endpoint with the
dependencies from `docker-compose.build.yml`.

Connect the repository to an isolated BoringCache workspace using GitHub
workload identity, and set the `BORINGCACHE_DEFAULT_WORKSPACE` repository
variable to that workspace. Then run **Web Docker cache pilot** in GitHub
Actions. The cache plan lives in `web/.boringcache.toml`.

The Docker build retains layers and the Next.js incremental cache. Turbo caches
the web dependencies separately. The web bundle builds with the current
commit's build ID. An existing ARM64 CI job can share dependency outputs when
its task hashes match the pruned install in Docker. Keep native outputs scoped
by platform and verify the remote hits before relying on them.
