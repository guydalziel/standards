# Broken: tags as a literal map, with no Name.
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.this.arn

  tags = {
    layer = "web"
  }
}
