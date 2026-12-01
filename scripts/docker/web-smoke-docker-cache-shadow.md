# Web smoke Docker cache shadow

This pilot builds the web image and runs the existing Compose health check.
It starts Postgres, Redis, MinIO, and ClickHouse from `docker-compose.build.yml`.
The build uses the public UBI bases from Langfuse's fork path. It uses
Docker layers, Turbo, and the Go compiler cache. The web smoke build uses
the upstream type-check skip.

The shadow uses a standard 4-vCPU GitHub runner with a 20-minute timeout.
It runs independently of existing CI and deployments.

## Enable the pilot

1. Choose a pilot workspace with BoringCache or use a workspace your team
   manages. BoringCache can approve the connection to a hosted pilot
   workspace on your behalf. PR authors can read GitHub Actions results
   without a BoringCache account.
2. After this workflow reaches `main`, a maintainer runs **Web smoke Docker
   cache shadow** in Actions with **Connect this repository to a
   BoringCache workspace** selected. Open the verification URL from the
   **Connect BoringCache** step and approve publishing from trusted jobs
   in the agreed workspace. For a hosted pilot, coordinate that approval
   with BoringCache. Check for an existing GitHub organization or repository
   connection before enrolling. A GitHub organization connects to one
   BoringCache namespace. Reuse its approved namespace when it already has
   one. Reconnecting the repository to a different workspace can move its
   existing connection.
3. Set the Actions repository variable
   `LANGFUSE_WEB_SMOKE_SHADOW_WORKSPACE` to the approved
   `namespace/workspace`. Run the workflow again on `main` with Connect
   unchecked to seed the cache, or let the next matching push run it.
   The workflow uses GitHub OIDC. It needs no repository secret.

The workspace variable enables automatic runs for matching changes on
`main`. Delete that variable to stop builds. Cancel any pilot run already
in progress from Actions if needed. Other cache shadows, if present,
can use the same approved workspace with separate variables and cache tags.

## Read the result

For a PR you want to measure, share the merged commit SHA and a link to
the corresponding CI job with the CI maintainer. The automatic shadow
runs on the merged SHA when its paths match. A maintainer can also start
a manual run on the current `main` revision. Find the shadow in Actions by
workflow name and commit. A fork branch or an open PR head cannot start
a shadow. PR authors do not need to change their branch or workflow.

Compare **Build and load the image** with **Build images** in the
Blacksmith `test-docker-build (web)` job on the same SHA. Record
the full job as well so dependency startup and verification are included.
The shadow uses public UBI and the paid job can use Iron Bank. Keep the
initial seed separate from measurements on changed commits. Report the
measured job time and the runner cost separately.

The earlier five-revision benchmark used Langfuse's Docker optimization
proposal and additional mount caching on web. Measure the cache settings in
this workflow separately.

[Upstream workflow](https://github.com/langfuse/langfuse/blob/main/.github/workflows/pipeline.yml) ·
[Five-revision benchmark](https://github.com/boringcache/benchmarks/actions/runs/46637593561) ·
[GitHub Actions workload identity](https://boringcache.com/docs/github-actions#choose-ci-authentication)
