# Clean: a resource type that takes no tags declares none, so the rule is silent.
resource "aws_route_table_association" "layer" {
  subnet_id      = each.value.id
  route_table_id = aws_route_table.layer[each.key].id
}
