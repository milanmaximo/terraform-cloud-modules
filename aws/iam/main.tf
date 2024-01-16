terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

resource "aws_iam_role" "main" {
  name               = var.role_name
  assume_role_policy = var.assume_role_policy
  description        = var.description
  max_session_duration = var.max_session_duration

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "managed_policies" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.main.name
  policy_arn = each.value
}

resource "aws_iam_policy" "inline" {
  count = var.inline_policy != null ? 1 : 0

  name        = "${var.role_name}-inline-policy"
  description = "Inline policy for ${var.role_name}"
  policy      = var.inline_policy

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "inline" {
  count = var.inline_policy != null ? 1 : 0

  role       = aws_iam_role.main.name
  policy_arn = aws_iam_policy.inline[0].arn
}

resource "aws_iam_instance_profile" "main" {
  count = var.create_instance_profile ? 1 : 0

  name = var.role_name
  role = aws_iam_role.main.name

  tags = var.tags
}
