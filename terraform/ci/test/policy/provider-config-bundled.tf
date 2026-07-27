# Broken: provider configuration bundled into an object under a name the name
# check does not know. aws-api-gateway-rest shipped this shape as "aws", and
# the Terragrunt live repository passes a "deploy" object of the same kind.
variable "deploy" {
  description = "Deployment target"

  type = object({
    environment = string
    account_id  = string
    region      = string
  })
  nullable = false
}
