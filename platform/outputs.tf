output "aws_region" {
  value = var.aws_region
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "ecr_repository_url" {
  value = aws_ecr_repository.cloudcart.repository_url
}

output "ecr_registry_url" {
  value = split("/", aws_ecr_repository.cloudcart.repository_url)[0]
}