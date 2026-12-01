# Docker cache shadows

Each optional workflow builds and checks one image on a GitHub-hosted runner.
Preview shadows load the image locally. Smoke shadows start the Compose
services and check the existing health endpoint.

Use the repository's existing BoringCache Machine connection if it permits
Cache read and publish from the workflow on `main`. Otherwise, approve that
repository once through [Connect CI](https://boringcache.com/docs/cli#cli-auth).
Set the lane's Actions variable, listed in its workflow, to the connected
workspace. With the workflow on `main`, matching pushes run the shadow. You
can also dispatch it from `main`. Remove the variable to disable that lane.

Use the full job time to compare runner time. Preview shadows build and load
locally. Preview deployment jobs build and push to ECR.
