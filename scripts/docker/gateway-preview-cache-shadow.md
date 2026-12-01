# AI gateway preview cache shadow

This optional workflow builds the gateway preview's `runtime` image on a
GitHub-hosted runner and executes the existing image smoke test. It loads the
image locally and runs independently of the preview deployment.

Use this GitHub repository's existing BoringCache Machine connection if it
allows this workflow to read and publish Cache on `main`. For a repository
without that connection, approve it once through
[Connect CI](https://boringcache.com/docs/cli#cli-auth). GitHub OIDC connections
are specific to the repository that runs the workflow.

Set the repository Actions variable `LANGFUSE_GATEWAY_SHADOW_WORKSPACE` to the
connected workspace name to enable the shadow. Once the workflow is on `main`,
matching pushes run it automatically. To run a sample manually, select **AI
gateway preview cache shadow** on `main`. Remove the variable to disable it.

Use **Build and load the image** to inspect cache reuse. Compare full job time
and runner cost on matching revisions. The shadow's build step includes loading
the image into Docker. The preview job's build step includes pushing to ECR.
