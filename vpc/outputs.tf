# IDs
output "vpc_ids" {
  description = "IDs das VPCs, por chave."
  value       = { for k, v in aws_vpc.vpc : k => v.id }
}

output "subnet_ids" {
  description = "IDs das subnets, com a chave \"vpc.subnet\"."
  value       = { for k, v in aws_subnet.subnet : k => v.id }

  # quem consome a subnet só começa depois que as rotas existem
  depends_on = [aws_route.route, aws_route_table_association.route_table_association]
}

output "route_table_ids" {
  description = "IDs das route tables, com a chave \"vpc.public\" ou \"vpc.private\"."
  value       = { for k, v in aws_route_table.route_table : k => v.id }
}

# Rede
output "nat_public_ips" {
  description = "IP público de saída do NAT de cada VPC."
  value       = { for k, v in aws_eip.eip : k => v.public_ip }
}
