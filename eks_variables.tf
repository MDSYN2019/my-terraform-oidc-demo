# variables only related to the aws kubernetes cluster I am running

variable "cluster_name" {
  type    = string
  default = "demo-eks"
} # cluster name

variable "kubernetes_version" {
  type    = string
  default = "1.29"
} # or "1.30" if available in your region

variable "az_count" {
  type    = number
  default = 3
} # number of pods we can load??

variable "public_subnets_cidrs" {
  type    = list(string)
  default = ["10.0.0.0/20", "10.0.16.0/20", "10.0.32.0/20"]
}

variable "private_subnets_cidrs" {
  type    = list(string)
  default = ["10.0.128.0/20", "10.0.144.0/20", "10.0.160.0/20"]
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.large"]
}

variable "min_size" {
  type    = number
  default = 2
}

variable "desired_size" {
  type    = number
  default = 3
}

variable "max_size" {
  type    = number
  default = 6
}
