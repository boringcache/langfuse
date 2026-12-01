# Docker cache shadow

Each shadow workflow builds and verifies one image on a four-vCPU GitHub-hosted runner. It uses the same Dockerfile or Compose target as Langfuse CI. The shadow keeps its image local to the runner.

To enable a lane, run its shadow workflow from `main` with **Connect this repository to a BoringCache workspace** selected. Complete the Machine connection for the repository in BoringCache and grant Cache read and publish access. Then set the repository Actions variable for the lane to the workspace name, such as `your-org/langfuse`. Each workflow lists its variable in the call to `docker-cache-shadow.yml`. Remove the variable to disable automatic builds for that lane.

The shared workflow installs BoringCache and obtains short-lived GitHub OIDC credentials. `.boringcache.toml` holds the Docker cache settings. Each lane has its own cache tag, and subsequent builds restore from and publish to the same tag. Check **Build and load the image** for cache results and compare the full job duration when measuring runner time.
