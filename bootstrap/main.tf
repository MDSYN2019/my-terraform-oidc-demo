terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region"   { type = string }
variable "repo"     { type = string } # "OWNER/REPO"
variable "branch"   { type = string } # e.g. "main"


# --- GitHub OIDC provider ---
# NOTE: thumbprint may change over time. This value works at time of writing.
# If it ever changes, update the list accordingly.
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

# --- Role trusted by GitHub OIDC for a specific repo/branch ---
data "aws_iam_policy_document" "assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    # Limit to one repo + one branch:
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.repo}:ref:refs/heads/${var.branch}"]
    }
  }
}

resource "aws_iam_role" "gha_oidc_role" {
  name               = "gha-oidc-demo-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  max_session_duration = 3600
  tags = { Project = "gha-oidc-demo" }
}

# Minimal demo permissions (list/create S3 buckets & objects)
data "aws_iam_policy_document" "demo_policy" {
  statement {
    sid       = "S3List"
    actions   = ["s3:ListAllMyBuckets"]
    resources = ["*"]
  }
  statement {
    sid = "S3Demo"
    actions = [
      "s3:ListBucket",
      "s3:CreateBucket",
      "s3:PutObject",
      "s3:GetObject",
      "s3:DeleteObject"
    ]
    resources = [
      "arn:aws:s3:::gha-oidc-demo-*",
      "arn:aws:s3:::gha-oidc-demo-*/*"
    ]
  }
}

resource "aws_iam_policy" "demo_policy" {
  name   = "gha-oidc-demo-policy"
  policy = data.aws_iam_policy_document.demo_policy.json
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.gha_oidc_role.name
  policy_arn = aws_iam_policy.demo_policy.arn
}

output "role_arn" {
  value = aws_iam_role.gha_oidc_role.arn
}
