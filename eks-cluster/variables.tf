variable "eks_clusters" {
  type = map(object({

    # Campos básicos
    name                      = string
    version                   = optional(string)
    enabled_cluster_log_types = optional(list(string), ["api", "audit", "authenticator"])

    # Rede e acesso à API
    vpc_config = object({
      subnet_ids              = list(string)
      security_group_ids      = optional(list(string))
      endpoint_private_access = optional(bool, true)
      endpoint_public_access  = optional(bool, false)
      public_access_cidrs     = optional(list(string))
    })

    # Autenticação
    access_config = optional(object({
      authentication_mode                         = optional(string, "API")
      bootstrap_cluster_creator_admin_permissions = optional(bool, true)
    }), {})

    # Criptografia dos secrets com chave própria
    encryption_config = optional(object({
      resources = optional(list(string), ["secrets"])
      provider = object({
        key_arn = string
      })
    }))

    # Node groups
    node_groups = map(object({
      node_group_name = string
      instance_types  = optional(list(string), ["t3.medium"])
      capacity_type   = optional(string, "ON_DEMAND")
      disk_size       = optional(number, 50)
      subnet_ids      = optional(list(string)) # padrão: subnets do cluster
      labels          = optional(map(string), {})
      scaling_config = object({
        desired_size = number
        min_size     = number
        max_size     = number
      })
    }))

    # Tags
    tags = optional(map(string), {})
  }))
}
