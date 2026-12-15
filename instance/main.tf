resource "aws_instance" "instance" {
  for_each = var.instances

  ami                  = each.value.ami
  instance_type        = each.value.instance_type
  user_data            = each.value.user_data
  iam_instance_profile = each.value.iam_instance_profile
  key_name             = each.value.key_name
  monitoring           = each.value.monitoring

  subnet_id                   = each.value.subnet_id
  vpc_security_group_ids      = each.value.vpc_security_group_ids
  associate_public_ip_address = each.value.associate_public_ip_address

  root_block_device {
    volume_size = each.value.root_block_device.volume_size
    volume_type = each.value.root_block_device.volume_type
    encrypted   = each.value.root_block_device.encrypted
    kms_key_id  = each.value.root_block_device.kms_key_id
  }

  metadata_options {
    http_endpoint               = each.value.metadata_options.http_endpoint
    http_tokens                 = each.value.metadata_options.http_tokens
    http_put_response_hop_limit = each.value.metadata_options.http_put_response_hop_limit
  }

  tags        = merge({ Name = each.value.name }, each.value.tags)
  volume_tags = merge({ Name = each.value.name }, each.value.tags)
}
