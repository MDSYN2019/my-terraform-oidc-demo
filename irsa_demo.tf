data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer_host}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer_host}:sub"
      values   = ["system:serviceaccount:${local.ns}:${local.sa}"]
    }
  }
}


resource "aws_iam_role" "irsa" {
  name               = "irsa-s3-readonly"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

resource "aws_iam_role_policy_attachment" "s3_ro" {
  role       = aws_iam_role.irsa.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# --- K8s ServiceAccount annotated with role ---
resource "kubernetes_service_account" "sa" {
  metadata {
    name      = local.sa
    namespace = local.ns
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.irsa.arn
    }
  }
}

# --- one-shot Job to prove credentials work ---
resource "kubernetes_job" "probe" {

  metadata {
    name = "s3-list-job"
    namespace = local.ns
  }
  
  spec {
    backoff_limit = 0
    template {

      metadata {
	labels = {
	  app = "s3-list-job"
	}
      }
      
      spec {
        service_account_name = kubernetes_service_account.sa.metadata[0].name
        restart_policy       = "Never"
        container {
          name    = "awscli"
          image   = "amazon/aws-cli:2.17.44"
          command = ["sh","-c"]
          args    = ["aws s3 ls && echo 'Done'"]
          env {
	    name = "AWS_REGION"
	    value = var.region
	  }
        }
      }
    }
  }
}

output "irsa_role_arn" { value = aws_iam_role.irsa.arn }
