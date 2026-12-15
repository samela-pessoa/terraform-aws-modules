# instance

Instâncias EC2 sem IP público, com disco criptografado e IMDSv2 obrigatório.

## O que cria

- `aws_instance`

## Variável `instances`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `ami` | sim |  |
| `instance_type` | não | `t3.micro` |
| `user_data` | não | nenhum |
| `iam_instance_profile` | não | nenhum |
| `key_name` | não | sem key pair |
| `monitoring` | não | `false` |
| `subnet_id` | sim |  |
| `vpc_security_group_ids` | não | security group padrão da VPC |
| `associate_public_ip_address` | não | `false` |
| `root_block_device.volume_size` | não | `30` |
| `root_block_device.volume_type` | não | `gp3` |
| `root_block_device.encrypted` | não | `true` |
| `root_block_device.kms_key_id` | não | chave padrão de EBS da conta |
| `metadata_options.http_endpoint` | não | `enabled` |
| `metadata_options.http_tokens` | não | `required` |
| `metadata_options.http_put_response_hop_limit` | não | `1` |
| `tags` | não | `{}` |

## Exemplo

```hcl
module "instance" {
  source = "git::https://github.com/samela-pessoa/terraform-aws-modules.git//instance?ref=v1.0.0"

  instances = {
    exemplo = {
      name      = "ec2-exemplo-dev"
      ami       = var.ami_id
      subnet_id = var.subnet_id
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `instance_ids` | ID por instância |
| `instance_arns` | ARN por instância |
| `private_ips` | IP privado |

## Pontos de atenção

- O módulo não cria security group nem instance profile. Para acesso por SSM, informe um profile com `AmazonSSMManagedInstanceCore`.

## Validação

```bash
cd instance
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, aws 6.75.0). Ainda não houve `apply` desta versão.
