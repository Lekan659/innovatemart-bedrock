# InnovateMart Project Bedrock - Deployment & Architecture Guide

## Overview

This document outlines the successful deployment of InnovateMart's retail store application on Amazon EKS, including infrastructure automation and developer access configuration.

## Architecture Overview

### Infrastructure Components
- **EKS Cluster**: `innovatemart-eks-cluster` running Kubernetes 1.30
- **VPC**: Multi-AZ deployment across 3 availability zones in us-east-1
- **Node Groups**: 2 t3.medium instances with auto-scaling (1-4 nodes)
- **Networking**: Public and private subnets with NAT gateways for high availability

### Application Architecture
The retail store application consists of 5 microservices:

1. **UI Service** - Frontend web interface
2. **Catalog Service** - Product catalog management (with MySQL)
3. **Cart Service** - Shopping cart functionality (with DynamoDB Local)
4. **Orders Service** - Order processing (with PostgreSQL + RabbitMQ)
5. **Checkout Service** - Payment processing (with Redis)

### In-Cluster Dependencies
- **MySQL** - Catalog service database
- **PostgreSQL** - Orders service database
- **DynamoDB Local** - Cart service storage
- **Redis** - Checkout service cache
- **RabbitMQ** - Orders service message queue

## Accessing the Application

### For End Users
The application can be accessed via port-forwarding:

```bash
kubectl port-forward service/ui 8080:80
```

Then visit: `http://localhost:8080`

### For Developers (Read-Only Access)

**Developer User**: `innovatemart-developer`
**AWS Account**: `311410840081`

#### Step 1: Configure AWS CLI with Developer Credentials
```bash
aws configure --profile developer
# Use the access keys provided for innovatemart-developer user
```

#### Step 2: Update kubeconfig
```bash
aws eks update-kubeconfig --region us-east-1 --name innovatemart-eks-cluster --profile developer
```

#### Step 3: Verify Access
```bash
kubectl get pods
kubectl get services
kubectl logs deployment/ui
```

**Developer Permissions:**
- ✅ View pods, services, deployments
- ✅ Read logs
- ✅ List resources
- ❌ Create, update, or delete resources

## Infrastructure as Code

### Repository Structure
```
terraform/
├── versions.tf      # Provider versions
├── variables.tf     # Input variables
├── terraform.tfvars # Variable values
├── vpc.tf          # VPC and networking
├── eks.tf          # EKS cluster
├── outputs.tf      # Output values
└── main.tf         # Additional configuration

.github/workflows/
└── terraform.yml   # CI/CD pipeline
```

### Key Resources Created
- **VPC**: `vpc-09be14efb9c5e7c0e`
- **EKS Cluster**: `innovatemart-eks-cluster`
- **NAT Gateways**: 3 (high availability)
- **S3 Bucket**: Terraform state storage
- **DynamoDB Table**: State locking

## CI/CD Pipeline

### Branching Strategy
- **Feature branches** → `terraform plan`
- **Main branch** → `terraform apply`
- **Pull requests** → Automated plan comments

### GitHub Secrets Required
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`

### Pipeline Features
- ✅ Automated infrastructure deployment
- ✅ Plan comments on pull requests
- ✅ Secure credential management
- ✅ State locking and versioning

## Verification Commands

### Check Cluster Health
```bash
kubectl get nodes
kubectl get pods
kubectl get services
```

### Test Application
```bash
kubectl port-forward service/ui 8080:80
# Visit http://localhost:8080
```

### Verify Developer Access
```bash
# Switch to developer context
kubectl config use-context arn:aws:eks:us-east-1:311410840081:cluster/innovatemart-eks-cluster

# Test read permissions
kubectl get pods
kubectl describe pod <pod-name>
kubectl logs <pod-name>

# These should fail (no write permissions)
kubectl create deployment test --image=nginx
kubectl delete pod <pod-name>
```

## Key Outputs

| Component | Value |
|-----------|-------|
| **Cluster Endpoint** | `https://46CFA3ECBC12801A080E58D86E3A258B.gr7.us-east-1.eks.amazonaws.com` |
| **Cluster ARN** | `arn:aws:eks:us-east-1:311410840081:cluster/innovatemart-eks-cluster` |
| **VPC ID** | `vpc-09be14efb9c5e7c0e` |
| **AWS Account** | `311410840081` |
| **Region** | `us-east-1` |

## Success Criteria Met

### Core Requirements ✅
- ✅ Infrastructure as Code (Terraform)
- ✅ EKS cluster with VPC
- ✅ Application deployment with in-cluster dependencies
- ✅ Read-only developer IAM user
- ✅ CI/CD pipeline with GitFlow

### Application Deployment ✅
- ✅ All 5 microservices running
- ✅ In-cluster databases operational
- ✅ Application accessible via port-forward
- ✅ Inter-service communication working

### Security & Access ✅
- ✅ Developer user with read-only RBAC
- ✅ IAM roles following least privilege
- ✅ Secure credential management in CI/CD
- ✅ Private subnets for worker nodes

## Project Status: COMPLETED

InnovateMart's Project Bedrock has been successfully deployed with a production-grade EKS infrastructure, automated CI/CD pipeline, and functional retail store application ready for development team access.