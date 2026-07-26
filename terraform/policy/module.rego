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

has_key(o, k) if _ = o[k]
