# AI gateway preview cache shadow

This optional workflow builds the gateway preview's `runtime` image on a
GitHub-hosted runner and executes the existing image smoke test. It loads the
image locally and runs independently of the preview deployment.

Connect the GitHub repository to a BoringCache workspace using a Machine
connection with Cache read and publish access. Set the repository Actions
variable `LANGFUSE_GATEWAY_SHADOW_WORKSPACE` to the workspace name. Run **AI
gateway preview cache shadow** from `main` for the first sample. Later pushes
that change gateway sources or this setup run the shadow automatically. Remove
the variable to disable it.

Use **Build and load the image** to inspect cache reuse. Compare full job time
and runner cost on matching revisions. The shadow's build step includes loading
the image into Docker. The preview job's build step includes pushing to ECR.
