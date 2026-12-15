locals {
  # uma entrada por node group, com a chave "cluster.node_group"
  node_groups = merge([
    for cluster_key, cluster in var.eks_clusters : {
      for node_group_key, node_group in cluster.node_groups :
      "${cluster_key}.${node_group_key}" => merge(node_group, { cluster_key = cluster_key })
    }
  ]...)

  cluster_policies = ["AmazonEKSClusterPolicy"]
  node_policies    = ["AmazonEKSWorkerNodePolicy", "AmazonEKS_CNI_Policy", "AmazonEC2ContainerRegistryReadOnly"]

  cluster_policy_attachments = {
    for p in setproduct(keys(var.eks_clusters), local.cluster_policies) :
    "${p[0]}.${p[1]}" => { cluster_key = p[0], policy = p[1] }
  }

  node_policy_attachments = {
    for p in setproduct(keys(var.eks_clusters), local.node_policies) :
    "${p[0]}.${p[1]}" => { cluster_key = p[0], policy = p[1] }
  }
}

# Role do control plane
resource "aws_iam_role" "iam_role_cluster" {
  for_each = var.eks_clusters

  name = "role-${each.value.name}-cluster"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = each.value.tags
}

resource "aws_iam_role_policy_attachment" "iam_role_policy_attachment_cluster" {
  for_each = local.cluster_policy_attachments

  role       = aws_iam_role.iam_role_cluster[each.value.cluster_key].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value.policy}"
}

# Role dos nós
resource "aws_iam_role" "iam_role_node" {
  for_each = var.eks_clusters

  name = "role-${each.value.name}-node"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = each.value.tags
}

resource "aws_iam_role_policy_attachment" "iam_role_policy_attachment_node" {
  for_each = local.node_policy_attachments

  role       = aws_iam_role.iam_role_node[each.value.cluster_key].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value.policy}"
}

resource "aws_eks_cluster" "eks_cluster" {
  for_each = var.eks_clusters

  name                      = each.value.name
  version                   = each.value.version
  role_arn                  = aws_iam_role.iam_role_cluster[each.key].arn
  enabled_cluster_log_types = each.value.enabled_cluster_log_types

  vpc_config {
    subnet_ids              = each.value.vpc_config.subnet_ids
    security_group_ids      = each.value.vpc_config.security_group_ids
    endpoint_private_access = each.value.vpc_config.endpoint_private_access
    endpoint_public_access  = each.value.vpc_config.endpoint_public_access
    public_access_cidrs     = each.value.vpc_config.public_access_cidrs
  }

  access_config {
    authentication_mode                         = each.value.access_config.authentication_mode
    bootstrap_cluster_creator_admin_permissions = each.value.access_config.bootstrap_cluster_creator_admin_permissions
  }

  dynamic "encryption_config" {
    for_each = each.value.encryption_config != null ? [each.value.encryption_config] : []

    content {
      resources = encryption_config.value.resources

      provider {
        key_arn = encryption_config.value.provider.key_arn
      }
    }
  }

  tags = each.value.tags

  depends_on = [aws_iam_role_policy_attachment.iam_role_policy_attachment_cluster]
}

resource "aws_eks_node_group" "eks_node_group" {
  for_each = local.node_groups

  cluster_name    = aws_eks_cluster.eks_cluster[each.value.cluster_key].name
  node_group_name = each.value.node_group_name
  node_role_arn   = aws_iam_role.iam_role_node[each.value.cluster_key].arn
  subnet_ids      = coalesce(each.value.subnet_ids, var.eks_clusters[each.value.cluster_key].vpc_config.subnet_ids)
  instance_types  = each.value.instance_types
  capacity_type   = each.value.capacity_type
  disk_size       = each.value.disk_size
  labels          = each.value.labels

  scaling_config {
    desired_size = each.value.scaling_config.desired_size
    min_size     = each.value.scaling_config.min_size
    max_size     = each.value.scaling_config.max_size
  }

  tags = var.eks_clusters[each.value.cluster_key].tags

  depends_on = [aws_iam_role_policy_attachment.iam_role_policy_attachment_node]
}
