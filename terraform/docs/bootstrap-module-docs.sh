#!/bin/sh
# Puts a reusable Terraform/OpenTofu module onto the house documentation
# standard. See terraform/DOCUMENTATION.md for what the standard requires.
#
#   sh terraform/docs/bootstrap-module-docs.sh ~/src/aws-security-group
#
# The script does the mechanical part only:
#
#   - copies .terraform-docs.yml in verbatim
#   - sets the README H1 to the module directory name
#   - inserts the BEGIN_TF_DOCS/END_TF_DOCS marker pair after Usage
#   - adds the documentation CI include where the module has no pipeline
#   - installs the pre-commit hook that keeps the block current locally
#   - regenerates the block with terraform-docs
#
# It then reports which hand-written sections are still missing. Usage,
# Behaviour, Limitations, Examples, and any Input Detail need judgment about
# the module and are left to whoever runs this.
#
# Re-running is safe. Every step checks for its own result first.
#
# terraform-docs runs natively when installed, otherwise under podman or
# docker.
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
config="$here/.terraform-docs.yml"
ci_file="$here/../ci/module-docs.gitlab-ci.yml"

TERRAFORM_DOCS_IMAGE=${TERRAFORM_DOCS_IMAGE:-quay.io/terraform-docs/terraform-docs:0.20.0}

if [ ! -f "$config" ]; then
	echo "cannot find $config" >&2
	exit 1
fi

target=${1:-.}
if [ ! -d "$target" ]; then
	echo "$target is not a directory" >&2
	exit 1
fi
target=$(CDPATH= cd -- "$target" && pwd)
module=$(basename "$target")

if ! ls "$target"/*.tf >/dev/null 2>&1; then
	echo "$target holds no .tf files; this is not a module root" >&2
	exit 1
fi

say() { printf '  %s\n' "$1"; }

printf '%s\n' "$module"

# .terraform-docs.yml is copied rather than edited. A module that diverges from
# the house config has forked the format instead of adopting it.
if [ -f "$target/.terraform-docs.yml" ] && cmp -s "$config" "$target/.terraform-docs.yml"; then
	say ".terraform-docs.yml already matches the house config"
else
	cp "$config" "$target/.terraform-docs.yml"
	say ".terraform-docs.yml copied"
fi

readme="$target/README.md"
if [ ! -f "$readme" ]; then
	printf '# %s\n' "$module" > "$readme"
	say "README.md created"
fi

# The H1 is the module name as the repository spells it. A consumer arriving
# from a source argument matches on that string.
h1=$(head -n 1 "$readme")
if [ "$h1" = "# $module" ]; then
	say "H1 already reads '# $module'"
elif [ "${h1#\# }" != "$h1" ]; then
	tmp=$(mktemp)
	{ printf '# %s\n' "$module"; tail -n +2 "$readme"; } > "$tmp"
	mv "$tmp" "$readme"
	say "H1 changed from '$h1' to '# $module'"
else
	tmp=$(mktemp)
	{ printf '# %s\n\n' "$module"; cat "$readme"; } > "$tmp"
	mv "$tmp" "$readme"
	say "H1 '# $module' prepended"
fi

# terraform-docs rewrites whatever sits between the markers. Where they are
# absent it appends the block, which is rarely the right place, so put them in
# the section order's slot first: after Usage, before everything hand-written.
if grep -q '^<!-- BEGIN_TF_DOCS -->$' "$readme"; then
	say "generated-block markers already present"
elif grep -q '^## Usage$' "$readme"; then
	tmp=$(mktemp)
	awk '
		/^## / && seen_usage && !done {
			print "<!-- BEGIN_TF_DOCS -->"
			print "<!-- END_TF_DOCS -->"
			print ""
			done = 1
		}
		/^## Usage$/ { seen_usage = 1 }
		{ print }
		END {
			if (seen_usage && !done) {
				print ""
				print "<!-- BEGIN_TF_DOCS -->"
				print "<!-- END_TF_DOCS -->"
			}
		}
	' "$readme" > "$tmp"
	mv "$tmp" "$readme"
	say "markers inserted after Usage"
else
	printf '\n<!-- BEGIN_TF_DOCS -->\n<!-- END_TF_DOCS -->\n' >> "$readme"
	say "no Usage section; markers appended at the end, move them once Usage exists"
fi

# A module already including terraform/ci/module.gitlab-ci.yml picks the
# documentation jobs up from there and needs no change here.
gitlab_ci="$target/.gitlab-ci.yml"
if [ -f "$gitlab_ci" ] && grep -q 'terraform/ci/module.gitlab-ci.yml' "$gitlab_ci"; then
	say ".gitlab-ci.yml already includes the shared pipeline"
elif [ -f "$gitlab_ci" ] && grep -q 'terraform/ci/module-docs.gitlab-ci.yml' "$gitlab_ci"; then
	say ".gitlab-ci.yml already includes the documentation gates"
elif [ -f "$gitlab_ci" ]; then
	say ".gitlab-ci.yml exists but includes neither pipeline; add the documentation gates by hand"
else
	cat > "$gitlab_ci" <<'YAML'
# Documentation gates defined once in the standards repository. See
# terraform/DOCUMENTATION.md there for what they enforce and why.
include:
  - project: dalziel-engineering/reference/standards
    ref: main
    file: terraform/ci/module-docs.gitlab-ci.yml
YAML
	say ".gitlab-ci.yml created with the documentation gates"
fi

# The hook regenerates the block at commit time, so a variable change and its
# documentation reach GitLab together. It is a convenience only. Hooks live
# outside the repository and --no-verify skips them, so the CI gate above stays
# the thing that enforces this.
hook_src="$here/pre-commit"
if ! git_dir=$(git -C "$target" rev-parse --absolute-git-dir 2>/dev/null); then
	say "not a git repository; skipping the pre-commit hook"
elif [ ! -f "$hook_src" ]; then
	say "cannot find $hook_src; skipping the pre-commit hook"
else
	hook_dst="$git_dir/hooks/pre-commit"
	if [ -f "$hook_dst" ] && cmp -s "$hook_src" "$hook_dst"; then
		say "pre-commit hook already installed"
	elif [ -f "$hook_dst" ] && ! grep -q 'BEGIN_TF_DOCS' "$hook_dst"; then
		say "a different pre-commit hook is installed; left alone, merge $hook_src in by hand"
	else
		mkdir -p "$git_dir/hooks"
		cp "$hook_src" "$hook_dst"
		chmod +x "$hook_dst"
		say "pre-commit hook installed"
	fi
fi

# A native binary is used only on the pinned version. Generated output changes
# between terraform-docs releases, so bootstrapping with another one produces a
# block the CI gate immediately rejects.
native_version=""
if command -v terraform-docs >/dev/null 2>&1; then
	native_version=$(terraform-docs --version 2>/dev/null | awk '{print $3}')
fi

if [ "$native_version" = "v${TERRAFORM_DOCS_IMAGE##*:}" ]; then
	terraform-docs "$target" >/dev/null
elif command -v podman >/dev/null 2>&1; then
	podman run --rm -v "$target:/module:z" -w /module "$TERRAFORM_DOCS_IMAGE" . >/dev/null
elif command -v docker >/dev/null 2>&1; then
	docker run --rm -v "$target:/module:z" -w /module "$TERRAFORM_DOCS_IMAGE" . >/dev/null
elif [ -n "$native_version" ]; then
	echo "terraform-docs $native_version is installed, but the standard pins" \
		"v${TERRAFORM_DOCS_IMAGE##*:}, and neither podman nor docker is available" >&2
	exit 1
else
	echo "terraform-docs is not installed and neither podman nor docker is available" >&2
	exit 1
fi
say "generated block written"

# Report what is left. The checker is the one the pipeline runs, extracted from
# the CI file so this cannot drift from it.
checker=$(mktemp)
awk "/cat > check-readme.sh <<'SH'/{f = 1; next} f && /^      SH\$/{exit} f" "$ci_file" |
	sed 's/^      //' > "$checker"

printf '\nremaining:\n'
if CI_PROJECT_NAME="$module" sh -c "cd '$target' && sh '$checker'"; then
	say "none, the README matches the standard"
fi
rm -f "$checker"
