provider "aws" {
  region  = var.region
  profile = var.aws_profile
}


# These will become valid after the EKS cluster exists (that’s OK).
provider "kubernetes" {
  config_path    = "~/.kube/config"
  #host                   = data.aws_eks_cluster.this.endpoint
  #cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
  #token                  = data.aws_eks_cluster_auth.this.token
  config_context = "arn:aws:eks:eu-west-2:674636874016:cluster/demo-eks"
}

provider "helm" {
  kubernetes {
    config_path    = "~/.kube/config"
    config_context = "arn:aws:eks:eu-west-2:674636874016:cluster/demo-eks"
  }
  #kubernetes {
  #  host                   = data.aws_eks_cluster.this.endpoint
  #  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
  #  token                  = data.aws_eks_cluster_auth.this.token
  #}
}
