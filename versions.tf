
terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.2.0, < 7.0.0" # pick v6; skip 6.1.0
    }
    random = { source = "hashicorp/random", version = ">= 3.5" }
    # (kubernetes/helm blocks are fine if you have them)
  }
}
