# Clean: tags written as a literal map, carrying Name.
resource "aws_route_table" "layer" {
  vpc_id = var.vpc_id

  tags = {
    Name  = format("%s-rt-%s", var.name, each.key)
    layer = each.key
  }
}
