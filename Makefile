# local ci pipeline commands. pre-push hooks and CI call these targets

# pipe fails if any check fails
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

.PHONY:           \
	check         \
	format        \
	analyze       \
	test          \
	sanitize      \
	coverage      \
	arm-test      \
	version-check \
	sbom

# coverage check config
COVERAGE_DIR := build/host-coverage
COVERAGE_MIN := 80
LCOV := lcov --branch-coverage --mcdc-coverage

# version check config
BASE ?= origin/main

# sbom config
IMAGE ?= ghcr.io/bigverl/flight-devcontainer
IMAGE_TAG ?= buildcache

# pipeline output prints to terminal and goes to .checks.txt
# .checks.txt is deleted when every hook passes.
check:
	pre-commit run --all-files --hook-stage pre-push 2>&1 | tee .checks.txt
	@rm .checks.txt

# format c++ files
format:
	git ls-files --cached --others --exclude-standard '*.cpp' '*.cc' '*.h' '*.hpp' \
		| xargs --no-run-if-empty clang-format -i

# configure and build with clang-tidy and cppcheck on
analyze:
	cmake --workflow --preset host-analysis

# build and run unit tests
test:
	cmake --workflow --preset host-debug

# build and run unit tests with AddressSanitizer and UndefinedBehaviorSanitizer
sanitize:
	cmake --workflow --preset host-sanitize

# run unit tests with coverage check. fail if below COVERAGE_MIN percent
coverage:
	cmake --preset host-coverage
	lcov --zerocounters --directory $(COVERAGE_DIR)
	cmake --build --preset host-coverage
	ctest --preset host-coverage
	$(LCOV) --capture --directory $(COVERAGE_DIR) --include '$(CURDIR)/src/*' \
		--output-file $(COVERAGE_DIR)/coverage.info
	$(LCOV) --summary $(COVERAGE_DIR)/coverage.info --fail-under-lines $(COVERAGE_MIN)
	if grep -q '^BRF:[1-9]' $(COVERAGE_DIR)/coverage.info; then \
		$(LCOV) --summary $(COVERAGE_DIR)/coverage.info --fail-under-branches $(COVERAGE_MIN); \
	fi

# build for the cortex-m3 and run the unit tests under qemu
arm-test:
	cmake --workflow --preset arm-debug

# run version check. fail if src/ changed without a version bump over BASE or
# a CHANGELOG.md change
version-check:
	scripts/version-check.sh $(BASE)

# write sbom of dev container using syft
# (this is a stand-in for a real sbom because we don't actually have dependencies)
sbom:
	mkdir -p build
	syft scan --from registry $(IMAGE):$(IMAGE_TAG) --output spdx-json=build/sbom.spdx.json
