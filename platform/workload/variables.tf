variable "aws_region" {
  type    = string
  default = "us-west-2"
}

variable "cluster_name" {
  type    = string
  default = "cloudcart-eks"
}

variable "image_uri" {
  type = string
}