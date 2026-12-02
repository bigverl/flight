#!/usr/bin/env bash
# Fail when the branch changed src/ but did not raise the project version above the base
# branch's version, or did not change CHANGELOG.md. Skip when the branch did not change src/.

# Usage: version-check.sh [base], where base defaults to origin/main.
set -euo pipefail

base="${1:-origin/main}"

# Print the VERSION argument of project() in CMakeLists.txt at the given commit.
project_version() {
  git show "$1:CMakeLists.txt" | tr '\n' ' ' | grep -oE 'project\([^)]*\)' \
    | grep -oE 'VERSION +[0-9]+\.[0-9]+\.[0-9]+' | grep -oE '[0-9.]+$'
}

# Only changes made on the branch count, so compare against where it left the base.
merge_base="$(git merge-base HEAD "$base")"

if git diff --quiet "$merge_base" HEAD -- src/; then
  echo "version-check: src/ is unchanged from $base, skipping"
  exit 0
fi

base_version="$(project_version "$base")"
head_version="$(project_version HEAD)"
failed=0

if ! dpkg --compare-versions "$head_version" gt "$base_version"; then
  echo "version-check: src/ changed, but version $head_version is not higher than" \
    "$base_version on $base" >&2
  failed=1
fi

if git diff --quiet "$merge_base" HEAD -- CHANGELOG.md; then
  echo "version-check: src/ changed, but CHANGELOG.md did not" >&2
  failed=1
fi

if [[ "$failed" -eq 0 ]]; then
  echo "version-check: version $base_version -> $head_version, CHANGELOG.md changed"
fi
exit "$failed"
