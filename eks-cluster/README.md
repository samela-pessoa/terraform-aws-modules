# eks-cluster

Clusters EKS com node groups gerenciados e as IAM roles do control plane e dos nós.

## O que cria

- `aws_eks_cluster`
- `aws_eks_node_group`
- `aws_iam_role`
- `aws_iam_role_policy_attachment`

## Variável `eks_clusters`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `version` | não | definida pela AWS |
| `enabled_cluster_log_types` | não | `["api", "audit", "authenticator"]` |
| `vpc_config.subnet_ids` | sim, em duas zonas ou mais |  |
| `vpc_config.security_group_ids` | não | só o security group criado pelo EKS |
| `vpc_config.endpoint_private_access` | não | `true` |
| `vpc_config.endpoint_public_access` | não | `false` |
| `vpc_config.public_access_cidrs` | não | `0.0.0.0/0` (padrão da AWS), só vale com endpoint público |
| `access_config.authentication_mode` | não | `API` |
| `access_config.bootstrap_cluster_creator_admin_permissions` | não | `true` |
| `encryption_config` | não | chave da AWS, padrão do EKS |
| `encryption_config.resources` | não | `["secrets"]` |
| `encryption_config.provider.key_arn` | sim |  |
| `node_groups.node_group_name` | sim |  |
| `node_groups.instance_types` | não | `["t3.medium"]` |
| `node_groups.capacity_type` | não | `ON_DEMAND` |
| `node_groups.disk_size` | não | `50` |
| `node_groups.subnet_ids` | não | subnets do cluster |
| `node_groups.labels` | não | `{}` |
| `node_groups.scaling_config.desired_size` | sim |  |
| `node_groups.scaling_config.min_size` | sim |  |
| `node_groups.scaling_config.max_size` | sim |  |
| `tags` | não | `{}` |

## Exemplo

```hcl
module "eks_cluster" {
  source = "git::https://github.com/samela-pessoa/terraform-aws-modules.git//eks-cluster?ref=v1.0.0"

  eks_clusters = {
    exemplo = {
      name       = "eks-exemplo-dev"
      vpc_config = { subnet_ids = var.private_subnet_ids }
      node_groups = {
        system = {
          node_group_name = "system"
          scaling_config  = { desired_size = 2, min_size = 2, max_size = 3 }
        }
      }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `eks_cluster_arns` | ARN por cluster |
| `eks_node_group_arns` | Chave `cluster.node_group` |
| `node_role_arns` | Role dos nós |
| `cluster_endpoints` | Endpoint da API |
| `cluster_certificate_authorities` | CA do cluster (`sensitive`) |
| `cluster_security_group_ids` | Security group criado pelo EKS |

## Pontos de atenção

- As subnets precisam de saída para a internet ou de VPC endpoints, senão os nós não entram no cluster.
- Com Cluster Autoscaler ou Karpenter, o `desired_size` muda fora do Terraform e aparece no plan. O módulo não ignora essa diferença.

## Validação

```bash
cd eks-cluster
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, aws 6.75.0). Ainda não houve `apply` desta versão.
