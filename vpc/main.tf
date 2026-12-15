locals {
  # uma entrada por subnet, com a chave "vpc.subnet"
  subnets = merge([
    for vpc_key, vpc in var.vpcs : {
      for subnet_key, subnet in vpc.subnets :
      "${vpc_key}.${subnet_key}" => merge(subnet, { vpc_key = vpc_key })
    }
  ]...)

  internet_gateways = { for k, v in var.vpcs : k => v if v.internet_gateway != null }
  nat_gateways      = { for k, v in var.vpcs : k => v if v.nat_gateway != null }

  # uma route table pública e uma privada por VPC, só quando há subnet do tipo
  route_tables = merge([
    for vpc_key, vpc in var.vpcs : {
      for tipo in distinct([for s in vpc.subnets : s.public ? "public" : "private"]) :
      "${vpc_key}.${tipo}" => { vpc_key = vpc_key, tipo = tipo }
    }
  ]...)
}

resource "aws_vpc" "vpc" {
  for_each = var.vpcs

  cidr_block           = each.value.cidr_block
  enable_dns_support   = each.value.enable_dns_support
  enable_dns_hostnames = each.value.enable_dns_hostnames
  tags                 = merge({ Name = each.value.name }, each.value.tags)
}

resource "aws_subnet" "subnet" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.vpc[each.value.vpc_key].id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = each.value.map_public_ip_on_launch
  tags                    = merge({ Name = each.value.name }, var.vpcs[each.value.vpc_key].tags, each.value.tags)
}

resource "aws_internet_gateway" "internet_gateway" {
  for_each = local.internet_gateways

  vpc_id = aws_vpc.vpc[each.key].id
  tags   = merge({ Name = each.value.internet_gateway.name }, each.value.tags)
}

resource "aws_eip" "eip" {
  for_each = local.nat_gateways

  domain = "vpc"
  tags   = merge({ Name = "eip-${each.value.nat_gateway.name}" }, each.value.tags)
}

resource "aws_nat_gateway" "nat_gateway" {
  for_each = local.nat_gateways

  allocation_id = aws_eip.eip[each.key].id
  subnet_id     = aws_subnet.subnet["${each.key}.${each.value.nat_gateway.subnet_key}"].id
  tags          = merge({ Name = each.value.nat_gateway.name }, each.value.tags)

  depends_on = [aws_internet_gateway.internet_gateway]
}

resource "aws_route_table" "route_table" {
  for_each = local.route_tables

  vpc_id = aws_vpc.vpc[each.value.vpc_key].id
  tags = merge(
    { Name = "rt-${each.value.tipo}-${var.vpcs[each.value.vpc_key].name}" },
    var.vpcs[each.value.vpc_key].tags
  )
}

# rota padrão: pública pelo internet gateway, privada pelo NAT
resource "aws_route" "route" {
  for_each = {
    for k, v in local.route_tables : k => v
    if v.tipo == "public" ? contains(keys(local.internet_gateways), v.vpc_key) : contains(keys(local.nat_gateways), v.vpc_key)
  }

  route_table_id         = aws_route_table.route_table[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = each.value.tipo == "public" ? aws_internet_gateway.internet_gateway[each.value.vpc_key].id : null
  nat_gateway_id         = each.value.tipo == "private" ? aws_nat_gateway.nat_gateway[each.value.vpc_key].id : null
}

resource "aws_route_table_association" "route_table_association" {
  for_each = local.subnets

  subnet_id      = aws_subnet.subnet[each.key].id
  route_table_id = aws_route_table.route_table["${each.value.vpc_key}.${each.value.public ? "public" : "private"}"].id
}
