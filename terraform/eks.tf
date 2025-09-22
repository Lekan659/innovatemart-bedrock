# EKS Cluster
resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = var.eks_cluster_role_arn
  version  = var.cluster_version

  vpc_config {
    subnet_ids              = concat(aws_subnet.private[*].id, aws_subnet.public[*].id)
    endpoint_private_access = true
    endpoint_public_access  = true
    public_access_cidrs     = ["0.0.0.0/0"]
  }

  # COST OPTIMIZED: Reduced logging to save costs (removed non-essential logs)
  enabled_cluster_log_types = ["api", "audit"]  # Removed "authenticator", "controllerManager", "scheduler"

  depends_on = [
    aws_vpc.main,
    aws_subnet.private,
    aws_subnet.public,
    aws_nat_gateway.main
  ]

  tags = {
    Name        = var.cluster_name
    Environment = var.environment
  }
}

# COST OPTIMIZED: EKS Node Group with SPOT instances
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-node-group"
  node_role_arn   = var.eks_node_group_role_arn
  subnet_ids      = aws_subnet.private[*].id

  capacity_type  = var.node_group_capacity_type  # SPOT for cost savings
  instance_types = var.node_group_instance_types  # Smaller instances + multiple types
  disk_size      = var.node_group_disk_size

  scaling_config {
    desired_size = var.node_group_scaling_config.desired_size
    max_size     = var.node_group_scaling_config.max_size
    min_size     = var.node_group_scaling_config.min_size
  }

  update_config {
    max_unavailable = 1
  }

  # Allow external changes without Terraform plan difference
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  tags = {
    Name        = "${var.cluster_name}-node-group"
    Environment = var.environment
    CostOptimized = "true"
  }

  depends_on = [
    aws_eks_cluster.main
  ]
}

# EKS Addon - VPC CNI
resource "aws_eks_addon" "vpc_cni" {
  cluster_name = aws_eks_cluster.main.name
  addon_name   = "vpc-cni"
  
  depends_on = [aws_eks_node_group.main]
}

# EKS Addon - CoreDNS
resource "aws_eks_addon" "coredns" {
  cluster_name = aws_eks_cluster.main.name
  addon_name   = "coredns"
  
  depends_on = [aws_eks_node_group.main]
}

# EKS Addon - kube-proxy
resource "aws_eks_addon" "kube_proxy" {
  cluster_name = aws_eks_cluster.main.name
  addon_name   = "kube-proxy"
  
  depends_on = [aws_eks_node_group.main]
}

# Security Group for additional EKS access
resource "aws_security_group" "eks_additional" {
  name_prefix = "${var.cluster_name}-additional-"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_name}-additional-sg"
  }
}