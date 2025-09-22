output "bucket_name" {
  value = aws_s3_bucket.demo.bucket
}

output "bucket_arn" {
  value = aws_s3_bucket.demo.arn
}

output "console_url" {
  value = "https://${var.region}.console.aws.amazon.com/s3/buckets/${aws_s3_bucket.demo.bucket}?region=${var.region}&tab=objects"
}


output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks_oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}

output "worker_nodegroup_role_arn" {
  value = module.eks.eks_managed_node_groups["default"].iam_role_arn
}
