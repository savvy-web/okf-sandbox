#!/usr/bin/env bash
# Validates every bundle in the repository: each top-level directory that holds an okfit.toml. Every bundle is
# checked even after one fails, so a run reports all of them, and the script exits non-zero if any failed. A
# repository with no bundle yet passes.
set -uo pipefail
shopt -s nullglob
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

configs=(*/okfit.toml)

if [[ ${#configs[@]} -eq 0 ]]; then
	echo "::notice::No bundles yet: no top-level directory holds an okfit.toml."
	exit 0
fi

failed=()
for config in "${configs[@]}"; do
	bundle="${config%/okfit.toml}"
	echo "::group::okfit validate: ${bundle}"
	if ! pnpm exec okfit validate --config "$config" --ci; then
		failed+=("$bundle")
	fi
	echo "::endgroup::"
done

if [[ ${#failed[@]} -gt 0 ]]; then
	echo "::error::Bundles that failed validation: ${failed[*]}"
	exit 1
fi

echo "Validated ${#configs[@]} bundle(s)."
