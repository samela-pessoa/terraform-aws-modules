# vpc

VPCs com subnets públicas e privadas, Internet Gateway, NAT Gateway e route tables.

## O que cria

- `aws_vpc`
- `aws_subnet`
- `aws_internet_gateway`
- `aws_eip`
- `aws_nat_gateway`
- `aws_route_table`
- `aws_route`
- `aws_route_table_association`

## Variável `vpcs`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `cidr_block` | sim |  |
| `enable_dns_support` | não | `true` |
| `enable_dns_hostnames` | não | `true` |
| `internet_gateway` | não | sem gateway |
| `internet_gateway.name` | sim |  |
| `nat_gateway` | não | sem NAT |
| `nat_gateway.name` | sim |  |
| `nat_gateway.subnet_key` | sim |  |
| `subnets.name` | sim |  |
| `subnets.cidr_block` | sim |  |
| `subnets.availability_zone` | sim |  |
| `subnets.public` | não | `false` |
| `subnets.map_public_ip_on_launch` | não | `false` |
| `subnets.tags` | não | `{}`, somadas às tags da VPC |
| `tags` | não | `{}` |

## Exemplo

```hcl
module "vpc" {
  source = "git::https://github.com/samela-pessoa/terraform-aws-modules.git//vpc?ref=v1.0.0"

  vpcs = {
    exemplo = {
      name             = "vpc-exemplo-dev"
      cidr_block       = "10.20.0.0/16"
      internet_gateway = { name = "igw-exemplo-dev" }
      nat_gateway      = { name = "nat-exemplo-dev", subnet_key = "public_a" }
      subnets = {
        public_a  = { name = "snet-public-a-exemplo-dev", cidr_block = "10.20.0.0/24", availability_zone = "us-east-1a", public = true }
        private_a = { name = "snet-private-a-exemplo-dev", cidr_block = "10.20.16.0/20", availability_zone = "us-east-1a" }
      }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `vpc_ids` | ID por VPC |
| `subnet_ids` | ID por subnet, chave `vpc.subnet` |
| `route_table_ids` | Chave `vpc.public` ou `vpc.private` |
| `nat_public_ips` | IP de saída do NAT |

## Pontos de atenção

- É um NAT Gateway por VPC. Reduz custo, mas as subnets privadas perdem a saída se a zona dele falhar.
- `nat_gateway` exige `internet_gateway` e precisa apontar para uma subnet pública.

## Validação

```bash
cd vpc
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, aws 6.75.0). Ainda não houve `apply` desta versão.
