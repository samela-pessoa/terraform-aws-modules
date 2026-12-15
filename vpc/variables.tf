variable "vpcs" {
  type = map(object({

    # Campos básicos
    name                 = string
    cidr_block           = string
    enable_dns_support   = optional(bool, true)
    enable_dns_hostnames = optional(bool, true)

    # Saída para a internet
    internet_gateway = optional(object({
      name = string
    }))
    nat_gateway = optional(object({
      name       = string
      subnet_key = string # subnet pública onde o NAT fica
    }))

    # Subnets
    subnets = map(object({
      name                    = string
      cidr_block              = string
      availability_zone       = string
      public                  = optional(bool, false)
      map_public_ip_on_launch = optional(bool, false)
      tags                    = optional(map(string), {})
    }))

    # Tags
    tags = optional(map(string), {})
  }))

  validation {
    condition     = alltrue([for v in var.vpcs : v.nat_gateway == null || v.internet_gateway != null])
    error_message = "O nat_gateway precisa de um internet_gateway na mesma VPC."
  }

  validation {
    condition     = alltrue([for v in var.vpcs : v.nat_gateway == null || try(v.subnets[v.nat_gateway.subnet_key].public, false)])
    error_message = "O subnet_key do nat_gateway precisa apontar para uma subnet pública da mesma VPC."
  }
}
