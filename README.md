# Flight

Flight is a build, test and security pipeline for embedded C++17 flight software. Its code is
`flight_core`, a small library with a version module, and the pipeline runs every stage on it.

## Pipeline

Each stage is a Makefile target. Pre-push hooks and GitHub Actions run the same targets.

| Target | Stage |
| --- | --- |
| `make format` | clang-format |
| `make analyze` | clang-tidy and cppcheck |
| `make test` | GoogleTest unit tests on the host |
| `make sanitize` | unit tests under AddressSanitizer and UndefinedBehaviorSanitizer |
| `make coverage` | line and branch coverage, which fails below 80% |
| `make arm-test` | Cortex-M3 cross-compile, with the unit tests run under QEMU |
| `make version-check` | fails when `src/` changes without a version bump and CHANGELOG entry |
| `make sbom` | SPDX SBOM of the dev container image, run in CI only |

`make check` runs every pre-push hook.

## Setup

The toolchain lives in a dev container defined in `.devcontainer/`. Open the repository in VS Code
and run `Dev Containers: Reopen in Container`, then run `make check`.
