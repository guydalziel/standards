# python

House standards for small Python CLI/tooling projects that talk to AWS and/or a database — the shape of
`db-extract-events` and `aws-route53-manager`.

- [`CODING_STANDARDS.md`](CODING_STANDARDS.md) — naming, typing, error handling, module boundaries.
- [`PROJECT_STRUCTURE.md`](PROJECT_STRUCTURE.md) — file layout and when to split a module.
- [`SECURITY.md`](SECURITY.md) — credential handling, input validation, dependency hygiene.
- [`TESTING.md`](TESTING.md) — test framework, structure, and coverage expectations.
- [`BUILD.md`](BUILD.md) — how this directory's own checks run, and how to install the skill below.
- [`skills/python-standards/`](skills/python-standards/) — a Claude Code skill that reads the docs above to
  review/write Python code in this style, and scaffolds new projects from
  [`skills/python-standards/templates/`](skills/python-standards/templates/).

See the [repo root README](../README.md) for how this fits alongside the other standards domains.
