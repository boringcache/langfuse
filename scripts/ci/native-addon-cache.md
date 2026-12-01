# Native addon cache pilot

The web and worker test matrices compile the same Linux x64 native addon.
This pilot keeps the compiled addon and generated bindings together so
independent test jobs can use them on a later run. The build checks that Node
can load the restored addon before continuing. Each configuration still
starts its own services, prepares its database, and runs its tests.

To enable a trial, connect a test-only workspace with GitHub workload
identity. Set the `BORINGCACHE_DEFAULT_WORKSPACE` and
`LANGFUSE_NATIVE_ADDON_CACHE=true` repository variables. Default-branch
pushes and manual runs can publish. Merge-queue jobs can read. The cache
applies to the Linux x64 thin-LTO test build. A miss runs the usual build.
