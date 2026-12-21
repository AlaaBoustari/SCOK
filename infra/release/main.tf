terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.71.0"
    }
  }

  backend "s3" {
    bucket       = "scok-tfstate-156084119806-eu-west-1"
    key          = "scok-release/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region              = "eu-west-1"
  allowed_account_ids = ["156084119806"]
}

resource "aws_ecr_repository" "scok" {
  name = "scok"

  lifecycle {
    prevent_destroy = true
  }
}

data "aws_iam_role" "publisher" {
  name = "scok-github-ecr-publish"
}

resource "aws_iam_role" "deploy" {
  name               = "scok-github-ecs-deploy"
  assume_role_policy = data.aws_iam_role.publisher.assume_role_policy
}

resource "aws_iam_role_policy" "deploy" {
  name = "scok-ecs-deployment"
  role = aws_iam_role.deploy.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ecs:DescribeTaskDefinition", "ecs:RegisterTaskDefinition", "ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = ["ecs:DescribeServices", "ecs:UpdateService"]
        Resource = "arn:aws:ecs:eu-west-1:156084119806:service/scok/scok"
      },
      {
        Effect = "Allow"
        Action = "iam:PassRole"
        Resource = [
          "arn:aws:iam::156084119806:role/scok-task-role",
          "arn:aws:iam::156084119806:role/scok-task-execution-role"
        ]
        Condition = {
          StringEquals = { "iam:PassedToService" = "ecs-tasks.amazonaws.com" }
        }
      },
      {
        Effect   = "Allow"
        Action   = ["ecr:DescribeImages", "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer", "ecr:PutImage"]
        Resource = aws_ecr_repository.scok.arn
      }
    ]
  })
}
