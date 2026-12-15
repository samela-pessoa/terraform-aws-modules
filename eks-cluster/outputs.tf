# IDs
output "eks_cluster_arns" {
  description = "ARNs dos clusters, por chave."
  value       = { for k, v in aws_eks_cluster.eks_cluster : k => v.arn }
}

output "eks_node_group_arns" {
  description = "ARNs dos node groups, com a chave \"cluster.node_group\"."
  value       = { for k, v in aws_eks_node_group.eks_node_group : k => v.arn }
}

output "node_role_arns" {
  description = "ARN da role dos nós de cada cluster."
  value       = { for k, v in aws_iam_role.iam_role_node : k => v.arn }
}

# Endpoints
output "cluster_endpoints" {
  description = "Endpoint da API de cada cluster."
  value       = { for k, v in aws_eks_cluster.eks_cluster : k => v.endpoint }
}

# Certificados
output "cluster_certificate_authorities" {
  description = "Certificado da CA (base64), usado no kubeconfig."
  value       = { for k, v in aws_eks_cluster.eks_cluster : k => try(v.certificate_authority[0].data, null) }
  sensitive   = true
}

# Rede
output "cluster_security_group_ids" {
  description = "Security group criado pelo EKS para cada cluster."
  value       = { for k, v in aws_eks_cluster.eks_cluster : k => try(v.vpc_config[0].cluster_security_group_id, null) }
}
