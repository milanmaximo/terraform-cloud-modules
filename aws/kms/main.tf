terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_kms_key" "main" {
  description              = var.description
  key_usage                = var.key_usage
  customer_master_key_spec = var.customer_master_key_spec
  deletion_window_in_days  = var.deletion_window_in_days
  is_enabled               = var.is_enabled
  enable_key_rotation      = var.enable_key_rotation
  multi_region             = var.multi_region

  policy = var.key_policy != "" ? var.key_policy : data.aws_iam_policy_document.default[0].json

  tags = var.tags
}

resource "aws_kms_alias" "main" {
  count = var.alias_name != "" ? 1 : 0

  name          = "alias/${var.alias_name}"
  target_key_id = aws_kms_key.main.key_id
}

resource "aws_kms_grant" "main" {
  count = length(var.grants)

  key_id            = aws_kms_key.main.key_id
  grantee_principal = var.grants[count.index].grantee_principal
  operations        = var.grants[count.index].operations

  dynamic "constraints" {
    for_each = var.grants[count.index].encryption_context_equals != null ? [1] : []
    content {
      encryption_context_equals = var.grants[count.index].encryption_context_equals
    }
  }

  dynamic "constraints" {
    for_each = var.grants[count.index].encryption_context_subset != null ? [1] : []
    content {
      encryption_context_subset = var.grants[count.index].encryption_context_subset
    }
  }

  retiring_principal = var.grants[count.index].retiring_principal
  grant_creation_tokens = var.grants[count.index].grant_creation_tokens
}

data "aws_iam_policy_document" "default" {
  count = var.key_policy == "" ? 1 : 0

  statement {
    sid    = "Enable IAM User Permissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = var.key_administrators
    content {
      sid    = "Allow key administrators"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.key_administrators
      }

      actions = [
        "kms:Create*",
        "kms:Describe*",
        "kms:Enable*",
        "kms:List*",
        "kms:Put*",
        "kms:Update*",
        "kms:Revoke*",
        "kms:Disable*",
        "kms:Get*",
        "kms:Delete*",
        "kms:TagResource",
        "kms:UntagResource",
        "kms:ScheduleKeyDeletion",
        "kms:CancelKeyDeletion"
      ]

      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = var.key_users
    content {
      sid    = "Allow key users"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.key_users
      }

      actions = [
        "kms:Decrypt",
        "kms:DescribeKey",
        "kms:Encrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:CreateGrant"
      ]

      resources = ["*"]

      condition {
        test     = "StringEquals"
        variable = "kms:ViaService"
        values   = var.key_service_users
      }
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "key_disabled" {
  count = var.enable_key_disabled_alarm ? 1 : 0

  alarm_name          = "${var.alias_name}-key-disabled"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "KeyState"
  namespace           = "AWS/KMS"
  period              = 300
  statistic           = "Minimum"
  threshold           = 1
  alarm_description   = "KMS key is disabled"
  alarm_actions       = var.alarm_actions

  dimensions = {
    KeyId = aws_kms_key.main.key_id
  }

  tags = var.tags
}
