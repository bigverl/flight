# local ci pipeline commands
# pre-push hooks and CI call these targets

# pipe fails if any check fails
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

.PHONY: check format analyze test sanitize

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
