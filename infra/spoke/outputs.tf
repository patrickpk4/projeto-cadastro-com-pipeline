# Expõe o valor calculado "load_balancer_dns_name" para consumo por outro root, módulo ou pipeline.
output "load_balancer_dns_name" {
  description = "DNS name of the shared hub load balancer"
  value       = data.terraform_remote_state.hub.outputs.hub_load_balancer_dns_name
}

# Expõe o valor calculado "application_url" para consumo por outro root, módulo ou pipeline.
output "application_url" {
  description = "Application URL for the selected environment"
  value       = "http://${data.terraform_remote_state.hub.outputs.hub_load_balancer_dns_name}:${var.environment == "staging" ? 80 : 8080}"
}

# Expõe o valor calculado "ecr_repository_url" para consumo por outro root, módulo ou pipeline.
output "ecr_repository_url" {
  description = "Environment-specific ECR repository URL for the catalog API image"
  value       = aws_ecr_repository.catalogo_api[0].repository_url
}

# Expõe o valor calculado "cluster_name" para consumo por outro root, módulo ou pipeline.
output "cluster_name" {
  description = "Name of the environment-specific EKS cluster"
  value       = module.eks[0].cluster_name
}

# Expõe o valor calculado "vpc_id" para consumo por outro root, módulo ou pipeline.
output "vpc_id" {
  description = "VPC ID for the selected stack"
  value       = module.vpc.vpc_id
}

# Expõe o valor calculado "hub_load_balancer_dns_name" para consumo por outro root, módulo ou pipeline.
output "hub_load_balancer_dns_name" {
  description = "DNS name of the shared hub load balancer"
  value       = data.terraform_remote_state.hub.outputs.hub_load_balancer_dns_name
}

# Expõe o valor calculado "hub_load_balancer_security_group_id" para consumo por outro root, módulo ou pipeline.
output "hub_load_balancer_security_group_id" {
  description = "Security group ID used by the shared hub load balancer"
  value       = data.terraform_remote_state.hub.outputs.hub_load_balancer_security_group_id
}

# Expõe o valor calculado "hub_public_route_table_id" para consumo por outro root, módulo ou pipeline.
output "hub_public_route_table_id" {
  description = "Public route table in the shared hub VPC"
  value       = data.terraform_remote_state.hub.outputs.hub_public_route_table_id
}

# Expõe o valor calculado "hub_attachment_id" para consumo por outro root, módulo ou pipeline.
output "hub_attachment_id" {
  description = "Transit Gateway attachment for the shared hub VPC"
  value       = data.terraform_remote_state.hub.outputs.hub_attachment_id
}

# Expõe o valor calculado "hub_route_table_id" para consumo por outro root, módulo ou pipeline.
output "hub_route_table_id" {
  description = "Transit Gateway route table for routes from the hub"
  value       = data.terraform_remote_state.hub.outputs.hub_route_table_id
}

# Expõe o valor calculado "transit_gateway_id" para consumo por outro root, módulo ou pipeline.
output "transit_gateway_id" {
  description = "Transit Gateway ID shared by the environment VPCs"
  value       = data.terraform_remote_state.hub.outputs.transit_gateway_id
}
