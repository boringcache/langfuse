import { execFileSync, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { copyFileSync, existsSync, mkdirSync, readFileSync, statSync } from "node:fs";
import { createRequire } from "node:module";
import { join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const script = fileURLToPath(import.meta.url);
const require = createRequire(import.meta.url);
const binary = "langfuse-native.linux-x64-gnu.node";
const output = ".ci-addon-cache";
const files = [binary, "index.js", "index.d.ts"];
const started = performance.now();

function run(program, args) {
  const result = spawnSync(program, args, { stdio: "inherit", shell: process.platform === "win32" });
  if (result.error) throw result.error;
  if (result.signal) process.kill(process.pid, result.signal);
  if (result.status !== 0) process.exit(result.status ?? 1);
}

function report(operation) {
  const seconds = ((performance.now() - started) / 1000).toFixed(3);
  console.log(`Native addon ${operation} in ${seconds}s (${statSync(binary).size} bytes)`);
}

if (process.argv[2] === "--materialize") {
  if (files.every((file) => existsSync(join(output, file)))) {
    for (const file of files) copyFileSync(join(output, file), file);
    require(resolve(binary)).hello("ci-cache");
    report("restored");
  } else {
    run("pnpm", ["run", "rust:build"]);
    require(resolve(binary)).hello("ci-build");
    mkdirSync(output, { recursive: true });
    for (const file of files) copyFileSync(file, join(output, file));
    report("compiled");
  }
} else if (
  !process.env.LANGFUSE_NATIVE_CACHE_POLICY ||
  process.platform !== "linux" ||
  process.arch !== "x64" ||
  process.env.CARGO_PROFILE_RELEASE_LTO !== "thin"
) {
  run("pnpm", ["run", "rust:build"]);
  if (existsSync(binary)) report("compiled");
} else {
  const policy = process.env.LANGFUSE_NATIVE_CACHE_POLICY;
  const scope = process.env.LANGFUSE_NATIVE_CACHE_SCOPE ?? "langfuse-native-addon";
  if (!["write", "read-only"].includes(policy) || !/^[a-z0-9-]{1,62}$/.test(scope)) {
    throw new Error("Invalid native addon cache policy or scope");
  }
  const envKeys = [
    "CARGO_BUILD_TARGET", "CARGO_ENCODED_RUSTFLAGS", "CARGO_PROFILE_RELEASE_LTO",
    "CC", "CFLAGS", "CXX", "CXXFLAGS", "LDFLAGS", "RUSTFLAGS", "RUSTUP_TOOLCHAIN",
  ];
  const identity = createHash("sha256")
    .update(execFileSync("git", [
      "ls-tree", "--full-tree", "HEAD", "--", "packages/native",
      "pnpm-lock.yaml", "pnpm-workspace.yaml", ".npmrc",
    ]))
    .update(readFileSync(script))
    .update(execFileSync("getconf", ["GNU_LIBC_VERSION"]))
    .update(execFileSync("cc", ["--version"]))
    .update(execFileSync("ld", ["--version"]))
    .update(JSON.stringify([process.version, process.versions.napi, ...envKeys.map((key) => process.env[key])]))
    .digest("hex");

  console.log(`Native addon cache key ${scope}-${identity}`);
  run("boringcache", [
    "ci", "run", "--oidc-provider", "github-actions", "--",
    "boringcache", "run", `--${policy}`, "--no-git", "--no-platform", "--fail-on-cache-error",
    "--manual-entry", `${scope}-${identity}:${resolve(output)}`, "--",
    process.execPath, script, "--materialize",
  ]);
  report("cache step completed");
}
