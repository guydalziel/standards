# Broken: provider configuration taken as a module input.
variable "region" {
  description = "AWS region for deployment"
  type        = string
  nullable    = false
}
