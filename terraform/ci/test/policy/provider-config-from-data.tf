# Clean: the same values read from the provider the caller supplied.
data "aws_region" "current" {}

data "aws_caller_identity" "current" {}
