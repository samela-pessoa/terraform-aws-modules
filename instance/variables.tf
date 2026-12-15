variable "instances" {
  type = map(object({

    # Campos básicos
    name                 = string
    ami                  = string
    instance_type        = optional(string, "t3.micro")
    user_data            = optional(string)
    iam_instance_profile = optional(string)
    key_name             = optional(string)
    monitoring           = optional(bool, false)

    # Rede
    subnet_id                   = string
    vpc_security_group_ids      = optional(list(string))
    associate_public_ip_address = optional(bool, false)

    # Disco raiz
    root_block_device = optional(object({
      volume_size = optional(number, 30)
      volume_type = optional(string, "gp3")
      encrypted   = optional(bool, true)
      kms_key_id  = optional(string)
    }), {})

    # Metadados (IMDSv2)
    metadata_options = optional(object({
      http_endpoint               = optional(string, "enabled")
      http_tokens                 = optional(string, "required")
      http_put_response_hop_limit = optional(number, 1)
    }), {})

    # Tags
    tags = optional(map(string), {})
  }))
}
