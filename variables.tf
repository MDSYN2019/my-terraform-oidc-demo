variable "region" {
  type    = string
  default = "eu-west-2"
}

variable "aws_profile" {
  type    = string
  default = "tf-admin"
}

variable "bucket_prefix" {
  type    = string
  default = "demo-tf-bucket"
}
