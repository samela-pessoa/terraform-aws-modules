# IDs
output "instance_ids" {
  description = "IDs das instâncias, por chave."
  value       = { for k, v in aws_instance.instance : k => v.id }
}

output "instance_arns" {
  description = "ARNs das instâncias."
  value       = { for k, v in aws_instance.instance : k => v.arn }
}

# Rede
output "private_ips" {
  description = "IP privado de cada instância."
  value       = { for k, v in aws_instance.instance : k => v.private_ip }
}
