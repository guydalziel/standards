# Broken: tags as a merge() call, with no Name.
resource "aws_ecs_cluster" "this" {
  name = var.name

  tags = merge(
    {
      resource-type = "ecs-cluster"
    },
    var.tags
  )
}
