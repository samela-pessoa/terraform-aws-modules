# terraform-aws-modules

[![validar](https://github.com/samela-pessoa/terraform-aws-modules/actions/workflows/validar.yml/badge.svg)](https://github.com/samela-pessoa/terraform-aws-modules/actions/workflows/validar.yml)

Módulos Terraform reutilizáveis para AWS: rede, máquina virtual e Kubernetes.

| Módulo | O que cria |
|---|---|
| [vpc](vpc/) | VPC, subnets, NAT e rotas |
| [instance](instance/) | EC2 sem IP público |
| [eks-cluster](eks-cluster/) | EKS com node groups e IAM roles |

Cada módulo tem um README com os campos, um exemplo e as saídas.

## Como os módulos se encaixam

![O repositório de infraestrutura chama os três módulos pela tag v1.0.0 e entrega a subnet criada pelo módulo de rede aos módulos de VM e de Kubernetes](docs/composicao.drawio.svg)

Um módulo não chama o outro. Quem usa é que faz a ligação, entregando a saída do módulo de rede aos outros dois. O exemplo completo está em [terraform-aws-infrastructure](https://github.com/samela-pessoa/terraform-aws-infrastructure).

## Decisões

| Decisão | Motivo | Limite ou troca |
|---|---|---|
| Módulos independentes entre si | Dá para usar só a rede, ou só o cluster em uma rede que já existe | A ligação entre eles fica por conta de quem usa |
| Uma variável `map(object)` por módulo | Um recurso novo é uma chave nova no `tfvars`, sem mudar código | Renomear uma chave faz o Terraform recriar o recurso |
| Padrão seguro sem configurar nada | API do EKS privada, disco da EC2 criptografado e IMDSv2 obrigatório | Abrir acesso exige declarar de forma explícita |
| Nomes iguais aos da documentação do provider | Quem conhece o provider já conhece o módulo | O módulo não esconde a complexidade do provider |
| Versão por tag | Cada ambiente escolhe quando atualizar | Uma correção só chega depois da troca da tag |
| Teste com provider simulado | Roda em segundos, sem conta e sem custo | Não prova que a cloud aceita a configuração. Isso só o `apply` mostra |

## Estrutura

```text
.github/workflows/validar.yml  # fmt, validate e test de cada módulo
docs/composicao.drawio.svg     # desenho acima, abre e edita no draw.io
<modulo>/
├── README.md                  # campos, exemplo e saídas
├── main.tf                    # recursos
├── variables.tf               # entrada tipada, com os valores padrão
├── outputs.tf                 # saídas em mapa, com a mesma chave da entrada
├── versions.tf                # faixa de versão do Terraform e do provider (`~> 6.75`)
├── .terraform.lock.hcl        # versão e hash do provider usados nos testes
└── tests/
    ├── terraform.tfvars.json  # entrada mínima e completa, também serve de exemplo
    └── plan.tftest.hcl        # teste com provider simulado
```

Campos opcionais usam `optional(tipo, padrão)`, blocos opcionais usam `dynamic` e saídas com segredo são marcadas com `sensitive`. A configuração do provider e o backend ficam em quem usa o módulo.

## Como usar

```hcl
module "vpc" {
  source = "git::https://github.com/samela-pessoa/terraform-aws-modules.git//vpc?ref=v1.0.0"
  # campos no README do módulo
}
```

Para validar um módulo, sem login na cloud (Terraform 1.7 ou mais novo):

```bash
cd vpc
terraform init
terraform validate
terraform test
```

## Status

| Etapa | Situação |
|---|---|
| Três módulos | Implementado |
| `fmt`, `validate` e `test` com provider simulado | Validado |
| `apply` em uma conta AWS | Ainda não executado |
