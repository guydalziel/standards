package main

import rego.v1

# Policies for Terraform module source, derived from the house standards in
# dalziel-engineering/reference/standards.
#
# These evaluate the configuration itself, not a plan. A reusable module never
# produces a plan in CI, so a Spacelift plan policy can never see it; these
# rules are the only enforcement point a module gets before release.

# terraform/INTERFACE.md: every variable declares a description.
deny contains msg if {
	some name, body in input.variable
	not body.description
	msg := sprintf("variable %q has no description", [name])
}

# terraform/INTERFACE.md: a variable description does not end in a full stop.
deny contains msg if {
	some name, body in input.variable
	endswith(body.description, ".")
	msg := sprintf("variable %q description ends in a full stop", [name])
}

# terraform/INTERFACE.md: every variable declares an explicit type.
deny contains msg if {
	some name, body in input.variable
	not body.type
	msg := sprintf("variable %q has no explicit type", [name])
}

# terraform/INTERFACE.md: nullable is declared rather than left to default true.
deny contains msg if {
	some name, body in input.variable
	not has_key(body, "nullable")
	msg := sprintf("variable %q does not declare nullable", [name])
}

# terraform/INTERFACE.md: any is too loose for a module contract.
deny contains msg if {
	some name, body in input.variable
	body.type == "${any}"
	msg := sprintf("variable %q is typed any; use a precise type", [name])
}

# terraform/INTERFACE.md: every output declares a description.
deny contains msg if {
	some name, body in input.output
	not body.description
	msg := sprintf("output %q has no description", [name])
}

# terraform/INTERFACE.md: an output description does not end in a full stop.
deny contains msg if {
	some name, body in input.output
	endswith(body.description, ".")
	msg := sprintf("output %q description ends in a full stop", [name])
}

# terraform/CODE_STYLE.md: provider constraints are pessimistic, not open-ended.
deny contains msg if {
	some provider, spec in input.terraform.required_providers
	not startswith(spec.version, "~>")
	msg := sprintf("provider %q constraint %q is not pessimistic", [provider, spec.version])
}

# terraform/CODE_STYLE.md: the CLI is pinned as well as the providers.
deny contains msg if {
	input.terraform
	not input.terraform.required_version
	msg := "terraform block does not set required_version"
}

# terraform/CODE_STYLE.md: a reusable module receives its provider from the caller.
deny contains msg if {
	input.provider
	msg := "module declares a provider block; reusable modules take providers from the caller"
}

# terraform/CODE_STYLE.md: a resource carrying tags names itself with Name. Many
# AWS resource types have no other human-readable label, and the key belongs to
# AWS, so it keeps that exact capitalisation.
deny contains msg if {
	some type, labels in input.resource
	some label, body in labels
	has_key(body, "tags")
	not names_itself(body.tags)
	msg := sprintf("resource %q %q declares tags without a Name key", [type, label])
}

# tags reaches this policy in one of two shapes. A literal map parses to an
# object; anything written as a call, such as merge(), arrives as the raw
# interpolation string. A rule written for one shape passes the other silently,
# which is the failing-open case POLICY.md warns about.
names_itself(tags) if {
	is_object(tags)
	has_key(tags, "Name")
}

names_itself(tags) if {
	is_string(tags)
	regex.match(`(^|[^0-9A-Za-z_])Name\s*=`, tags)
}

has_key(o, k) if _ = o[k]
