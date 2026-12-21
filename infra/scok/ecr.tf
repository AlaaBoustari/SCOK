removed {
  from = aws_ecr_repository.scok

  lifecycle {
    destroy = false
  }
}

data "aws_ecr_repository" "scok" {
  name = "scok"
}

data "aws_ecr_image" "scok" {
  repository_name = data.aws_ecr_repository.scok.name
  image_tag       = coalesce(var.image_tag, "deployed")
}

output "ecr_repository_url" {
  value = data.aws_ecr_repository.scok.repository_url
}
