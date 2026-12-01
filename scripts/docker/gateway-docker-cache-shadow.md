# Gateway Docker cache shadow

The pilot builds Langfuse's AI gateway runtime image with the checked-in
Dockerfile and runs the existing gateway image smoke test. The shadow builds on a standard 4-vCPU GitHub runner.
It runs independently of the existing CI and deploy workflows, with a
20-minute timeout. The image stays on the runner.

## Enable the pilot

1. Choose a pilot workspace with BoringCache or use a workspace your team
   manages. BoringCache can approve the connection to a hosted pilot
   workspace on your behalf. PR authors can read GitHub Actions results
   without a BoringCache account.
2. After this workflow reaches `main`, a maintainer runs **Gateway Docker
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
   `LANGFUSE_GATEWAY_SHADOW_WORKSPACE` to the approved
   `namespace/workspace`. Run the workflow again on `main` with Connect
   unchecked to seed the cache, or let the next matching push run it.
   The workflow uses GitHub OIDC. It needs no repository secret.

The workspace variable enables automatic runs for matching changes on
`main`. Delete that variable to stop builds. Cancel any pilot run already
in progress from Actions if needed. The other cache shadow, if present,
can use the same approved workspace with its own variable and cache tags.

## Read the result

For a PR you want to measure, share the merged commit SHA and a link to
the corresponding CI job with the CI maintainer. The automatic shadow
runs on the merged SHA when its paths match. A maintainer can also start
a manual run on the current `main` revision. Find the shadow in Actions by
workflow name and commit. A fork branch or an open PR head cannot start
a shadow. PR authors do not need to change their branch or workflow.

Compare **Build and load the image** with **Build runtime image** in the
existing Blacksmith gateway CI job on the same SHA. Compare smoke checks
separately because the existing job also runs Rust tests and lints. Record
the initial cache seed and several changed revisions. For a same-SHA PR
preview comparison, record ECR push time separately from the shadow's
local image load. Docker layers are the only cache enabled.

[Gateway CI job](https://github.com/langfuse/langfuse/blob/main/.github/workflows/pipeline.yml) ·
[Five-revision Docker benchmark](https://github.com/boringcache/benchmarks/actions/runs/46638389922)

[GitHub Actions workload identity](https://boringcache.com/docs/github-actions#choose-ci-authentication)
