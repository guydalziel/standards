#!/bin/sh
# Tests the source policy in terraform/policy/module.rego against the fixtures
# in terraform/ci/test/policy/.
#
# Run from anywhere:
#
#   sh terraform/ci/test/run-policy-tests.sh
#
# Set CONFTEST to run it other than natively, for example under podman:
#
#   CONFTEST='podman run --rm -v "$PWD:/w:z" -w /w docker.io/openpolicyagent/conftest:v0.56.0' \
#     sh terraform/ci/test/run-policy-tests.sh
#
# POLICY.md: a rule that fires on a broken fixture but stays silent on a clean
# one is proven. A rule that merely produces no output has proven nothing, so
# every case here asserts a direction.
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
policy="$here/../../policy"
fixtures="$here/policy"
CONFTEST=${CONFTEST:-conftest}

for d in "$policy" "$fixtures"; do
	if [ ! -d "$d" ]; then
		echo "cannot find $d" >&2
		exit 1
	fi
done

failures=0

# run <fixture> <clean|denied> <expected-substring>
run() {
	fixture=$1
	want=$2
	want_text=${3:-}

	output=$(cd "$fixtures" && eval "$CONFTEST" test --parser hcl2 \
		--policy "$policy" --all-namespaces "$fixture" 2>&1) && status=0 || status=$?

	case $want in
	clean)
		if [ "$status" -ne 0 ]; then
			printf 'FAIL %s: expected no violation, got:\n%s\n' "$fixture" "$output"
			failures=$((failures + 1))
			return
		fi
		;;
	denied)
		if [ "$status" -eq 0 ]; then
			printf 'FAIL %s: expected a violation, got none\n' "$fixture"
			failures=$((failures + 1))
			return
		fi
		case $output in
		*"$want_text"*) ;;
		*)
			printf 'FAIL %s: violation does not mention %s\n%s\n' "$fixture" "$want_text" "$output"
			failures=$((failures + 1))
			return
			;;
		esac
		;;
	esac

	printf 'ok   %s (%s)\n' "$fixture" "$want"
}

run tagged-literal-map.tf clean
run tagged-merge-call.tf clean
run untagged.tf clean
run no-name-literal-map.tf denied 'declares tags without a Name key'
run no-name-merge-call.tf denied 'declares tags without a Name key'
run provider-config-from-data.tf clean
run provider-config-variable.tf denied 'is provider configuration'
run provider-config-bundled.tf denied 'declares account_id and region'

if [ "$failures" -ne 0 ]; then
	printf '\n%s case(s) failed\n' "$failures"
	exit 1
fi

printf '\nall cases passed\n'
