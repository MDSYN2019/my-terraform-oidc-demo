resource "random_pet" "suffix" {
  length    = 2
  separator = "-"
}

locals {
  bucket_name = "${var.bucket_prefix}-${random_pet.suffix.id}"
}

# S3 bucket with sensible defaults
resource "aws_s3_bucket" "demo" {
  bucket        = local.bucket_name
  force_destroy = true
  tags = {
    Project = "terraform-basics"
    Owner   = "sang"
  }
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.demo.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable versioning
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.demo.id
  versioning_configuration { status = "Enabled" }
}

# Default encryption (SSE-S3)
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.demo.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
