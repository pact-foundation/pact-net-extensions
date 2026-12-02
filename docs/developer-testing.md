# Developer Testing

## Native Tests And Packages

Prerequisites: .NET SDK 8.0.4xx, Bash, jq, Git, curl, gzip, and SHA-256 tooling.
Windows commands use Git Bash with jq on PATH. From the repository root:

```shell
bash scripts/install-grpc-plugin.sh
bash scripts/test-release.sh
bash scripts/release.sh pack-local grpc
bash scripts/test-publish.sh grpc
```

The gRPC command runs 14 unit tests, two consumer tests, and two provider tests
in order, then creates the wrapper's `.nupkg` and `.snupkg`. The provider fixture
uses port 5000, which must be free. Plugins, generated pacts, and development 
output stay under ignored `artifacts/`.

## Testing Against A PactNet Fork

For plugin authors developing against unreleased PactNet changes, use the 
`use-pactnet-fork.sh` script to build and test against a local PactNet checkout:

```shell
PACTNET_SOURCE_DIR=/path/to/pact-net bash scripts/use-pactnet-fork.sh
bash scripts/install-grpc-plugin.sh
bash scripts/release.sh test grpc
```

The `use-pactnet-fork.sh` script clones or uses an existing PactNet checkout,
builds its packages locally, and places them in `artifacts/packages/`. NuGet.config
is configured to prefer the local feed, so the wrapper and tests will use your
forked version. After testing, the wrapper can still be released against the
published PactNet version by cleaning `artifacts/packages/`.

This workflow allows plugin authors to validate wrapper changes against pending
PactNet releases before those changes are published to NuGet.org.

## CI With Act

Install [act](https://github.com/nektos/act) and start Docker. Run from the
repository root on macOS with Docker Desktop:

```shell
ACTIONS_RUNTIME_URL=http://host.docker.internal:34567/ \
act workflow_dispatch -W .github/workflows/ci.yml \
  --container-architecture=linux/arm64 \
  --job test \
  --matrix os:ubuntu-24.04-arm \
  --artifact-server-path "$PWD/artifacts/act-artifacts" \
  --artifact-server-addr 0.0.0.0
```

The job is `test`, not `lint`. Its `discover` dependency uses `ubuntu-latest`, so
both runner labels are mapped. The matrix restriction runs Linux ARM64 only; it
does not validate the macOS, Windows, or Linux x64 jobs.

The artifact server stores uploaded packages locally. Docker Desktop needs
`host.docker.internal` to reach the host process, and the explicit runtime URL
avoids act selecting a VPN interface. Port 34567 must be free. Binding to
`0.0.0.0` exposes this temporary server on host interfaces; use a trusted local
network. Act stops it when the run exits. On Linux, use a host address reachable
from your chosen Docker network rather than copying the Docker Desktop URL.

The workflow installs the protobuf plugin, runs the wrapper and sample tests,
packs the wrapper, validates local publication, and uploads its package artifacts. 
Both `discover` and `test` must finish successfully. No NuGet credentials or remote 
publication are involved.

## Local NuGet Registry

`scripts/test-publish.sh <slug>` uses NuGet's supported folder-feed protocol to
create a registry at `artifacts/nuget-registry`. It publishes selected wrapper 
using `dotnet nuget push --no-symbols`.

Each invocation creates a new consumer project and an isolated package directory
under `artifacts/publish-validation`. It restores from the local registry and
nuget.org, builds the consumer, and checks NuGet's `.nupkg.metadata` to confirm
the wrapper was downloaded from the local registry, not a previously populated
global package cache. Nuget.org supplies ordinary public transitive dependencies
like PactNet 5.1.0.

Run `bash scripts/release.sh pack-local <slug>` first. Publication can be repeated
locally without changing repository package sources.

The check covers package push, restore, dependency resolution, and consumer build.
It does not test HTTP registry authentication or symbol-server publication;
`.snupkg` files remain in the package artifacts. See [the release guide](releases.md) 
for publication gates and remote release procedures.