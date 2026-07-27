#!/bin/sh
# Tests the readme_sections checker from terraform/ci/module-docs.gitlab-ci.yml.
#
# The script under test is extracted from the CI file rather than kept as a
# second copy here, so these cases exercise what actually runs in a pipeline.
#
# Run from anywhere:
#
#   sh terraform/ci/test/run-tests.sh
#
# Set README_CHECK_SHELL to run the cases under a different shell or container,
# for example to confirm the awk in the CI image behaves the same as the local
# one:
#
#   README_CHECK_SHELL='podman run --rm -i -v "$dir:/w:z" -w /w alpine:3.21 sh -s' \
#     sh terraform/ci/test/run-tests.sh
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ci_file="$here/../module-docs.gitlab-ci.yml"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [ ! -f "$ci_file" ]; then
	echo "cannot find $ci_file" >&2
	exit 1
fi

# The checker lives in a heredoc inside a YAML block scalar, indented six
# spaces. Strip that indent to recover the script verbatim.
awk "/cat > check-readme.sh <<'SH'/{f = 1; next} f && /^      SH\$/{exit} f" "$ci_file" |
	sed 's/^      //' > "$work/check-readme.sh"

if [ ! -s "$work/check-readme.sh" ]; then
	echo "extracted an empty checker from $ci_file" >&2
	exit 1
fi

export CI_PROJECT_NAME=aws-security-group
failures=0

# run <fixture> <expected-exit> <expected-substring>
run() {
	fixture=$1
	want_status=$2
	want_text=$3

	dir="$work/case"
	rm -rf "$dir"
	mkdir -p "$dir"
	cp "$here/fixtures/$fixture" "$dir/README.md"
	cp "$work/check-readme.sh" "$dir/check-readme.sh"

	got_output=$(cd "$dir" && sh check-readme.sh 2>&1) && got_status=0 || got_status=$?

	if [ "$got_status" -ne "$want_status" ]; then
		printf 'FAIL %s: exit %s, want %s\n' "$fixture" "$got_status" "$want_status"
		printf '     output: %s\n' "$got_output"
		failures=$((failures + 1))
		return
	fi

	if [ -n "$want_text" ]; then
		case $got_output in
		*"$want_text"*) ;;
		*)
			printf 'FAIL %s: output does not mention %s\n' "$fixture" "$want_text"
			printf '     output: %s\n' "$got_output"
			failures=$((failures + 1))
			return
			;;
		esac
	fi

	printf 'ok   %s\n' "$fixture"
}

run valid.md 0 ''
run valid-with-detail.md 0 ''
run wrong-h1.md 1 "H1 is '# Security Group'"
run no-purpose.md 1 'no purpose statement'
run no-markers.md 1 'marker pair, found 0/0'
run missing-behaviour.md 1 'expected ## Behaviour, found ## Limitations'
run missing-examples.md 1 'missing section: ## Examples'
run missing-inputs.md 1 'expected ## Inputs, found ## Outputs'
run out-of-order.md 1 'expected ## Behaviour, found ## Examples'
run extra-trailing-section.md 1 'unexpected section after ## Examples: ## Tags'
run detail-before-outputs.md 1 'expected ## Outputs, found ## Input Detail'

if [ "$failures" -ne 0 ]; then
	printf '\n%s case(s) failed\n' "$failures"
	exit 1
fi

printf '\nall cases passed\n'
