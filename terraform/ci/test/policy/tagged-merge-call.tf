# Clean: tags written as a merge() call, carrying Name.
resource "aws_instance" "this" {
  ami = var.ami_id

  tags = merge(
    {
      Name = lower(var.name)
    },
    var.tags
  )
}
