# --- trust + role restricted to a single ServiceAccount ---
data "aws_caller_identity" "current" {}


locals {
  ns                = "default"
  sa                = "irsa-demo"

  # derive from the cluster's own OIDC issuer (no IAM resource needed)
  oidc_url         = data.aws_eks_cluster.this.identity[0].oidc[0].issuer
  oidc_issuer_host = replace(local.oidc_url, "https://", "")

  # ARN of the already-existing OIDC provider in your account
  oidc_provider_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${local.oidc_issuer_host}"
  
}


