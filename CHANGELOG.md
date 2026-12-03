# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.4.0] - 2026-12-03

### Added
- ARM Cortex-M3 cross-compile with the `arm-none-eabi` toolchain file and `arm-debug` preset
- Unit tests run on an emulated `mps2-an385` board under QEMU with semihosting
- arm-test target, hook and CI

### Changed
- Project version 0.4.0

## [0.3.0] - 2026-12-02

### Added
- `flight_core` library with a version module that returns the project version
- AddressSanitizer and UndefinedBehaviorSanitizer behind the `FLIGHT_SANITIZE` CMake option and
  `host-sanitize` preset
- `sanitize` Makefile target, pre-push hook and CI job
- add gcov and lcov coverage via `FLIGHT_COVERAGE` CMake option and `host-coverage` preset
- `coverage` Makefile target, pre-push hook and CI job. Fails below 80% line or branch coverage
  of `src/` and reports MC/DC
- Syft in the dev container, pinned by SHA-256
- `sbom` Makefile target and CI job. Writes an SPDX SBOM of the dev container image and keeps it
  as a workflow artifact
- Named volume that keeps Claude Code state across dev container rebuilds
- `version-check` Makefile target, pre-push hook and CI job. Fails when `src/` changed without a
  version bump over `main` or a `CHANGELOG.md` change
- `make check` writes its output to `.checks.txt` and deletes it when every hook passes

### Changed
- Project version is 0.3.0
- Local dev container build reuses the CI image cache in GHCR
- lcov replaces gcovr in the dev container
- `make format` also formats untracked files
- GHA CI runs analysis, test, sanitizer, coverage and version check stages using matrix job

## [0.2.0] - 2026-11-26

### Added
- clang-tidy with cert, hicpp, cppcoreguidelines and Power of Ten checks
- cppcheck with the warning, performance and portability checks
- `FLIGHT_STATIC_ANALYSIS` CMake option and `host-analysis` preset that run both analyzers
- Static analysis pre-push hook
- Makefile with `check`, `format`, `analyze` and `test` targets. The hooks and CI call it
- GitHub Actions CI on-PR
- Dev container image cached in GHCR and rebuilt only when the Dockerfile changes

### Changed
- Include remaining tools in dev container
- Pre-push hooks call Makefile targets

## [0.1.0] - 2026-11-24

### Added
- Dev container on `ubuntu:26.04` pinned by digest, with GCC, CMake, Ninja, clang-format and pre-commit
- CMake build in C++17 with exceptions turned off, more warnings, and -Werror
- `host-debug` CMake preset that configures and build-and-tests in one command
- GoogleTest v1.18.0 pinned by SHA-256. One fake smoke test.
- `.clang-format`. Google style with a 100-column limit
- precommit on-push hook for formatting, build-and-test. Blocks failing local ci
