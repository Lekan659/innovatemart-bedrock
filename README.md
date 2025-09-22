# InnovateMart Project Bedrock

Production-grade EKS deployment for InnovateMart's retail store application with automated CI/CD pipeline.

## Architecture

- **EKS Cluster**: Kubernetes 1.30 on AWS
- **VPC**: Multi-AZ deployment (us-east-1a, us-east-1b, us-east-1c)
- **Compute**: t3.medium instances with auto-scaling (1-4 nodes)
- **Application**: 5 microservices with in-cluster dependencies

## Quick Start

### Prerequisites
- AWS CLI configured
- kubectl installed
- terraform >= 1.5.0

### Deploy Infrastructure
```bash
cd terraform/
terraform init
terraform plan
terraform apply
```

### Deploy Application
```bash
git clone https://github.com/aws-containers/retail-store-sample-app.git
cd retail-store-sample-app/src/app
helmfile sync
```

### Access Application
```bash
kubectl port-forward service/ui 8080:80
# Visit http://localhost:8080
```

## 🛠️ Technologies Used

- **Infrastructure**: Terraform, AWS EKS, VPC, NAT Gateway
- **Orchestration**: Kubernetes, Helm, Helmfile
- **CI/CD**: GitHub Actions
- **Monitoring**: CloudWatch
- **Security**: IAM, RBAC

## 📁 Repository Structure

```
├── .github/workflows/
│   └── terraform.yml          # CI/CD pipeline
├── terraform/
│   ├── versions.tf            # Provider versions
│   ├── variables.tf           # Input variables
│   ├── terraform.tfvars       # Variable values
│   ├── vpc.tf                 # VPC and networking
│   ├── eks.tf                 # EKS cluster
│   ├── outputs.tf             # Output values
│   └── main.tf                # Additional config
├── k8s-manifests/
│   └── readonly-rbac.yaml     # Developer RBAC
└── docs/
    └── deployment-guide.md    # Detailed deployment guide
```

##  Access Control

### Admin Access
```bash
aws eks update-kubeconfig --region us-east-1 --name innovatemart-eks-cluster
```

### Developer Access (Read-Only)
```bash
# Configure AWS CLI with developer credentials
aws configure --profile developer

# Update kubeconfig
aws eks update-kubeconfig --region us-east-1 --name innovatemart-eks-cluster --profile developer
```

##  CI/CD Pipeline

The pipeline automatically:
- Runs `terraform plan` on feature branches
- Runs `terraform apply` on main branch
- Comments plan results on pull requests
- Manages state with S3 + DynamoDB locking

### Required GitHub Secrets
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`

##  Application Services

| Service | Purpose | Database | Port |
|---------|---------|----------|------|
| **ui** | Frontend | - | 80 |
| **catalog** | Product management | MySQL | 80 |
| **carts** | Shopping cart | DynamoDB Local | 80 |
| **orders** | Order processing | PostgreSQL | 80 |
| **checkout** | Payment | Redis | 80 |

##  Verification

### Check Infrastructure
```bash
terraform output
kubectl get nodes
kubectl get pods
```

### Test Application
```bash
kubectl port-forward service/ui 8080:80
curl http://localhost:8080
```

### Verify Developer Access
```bash
kubectl get pods    # Should work
kubectl delete pod <name>  # Should fail
```

## Key Metrics

- **Deployment Time**: ~15 minutes
- **High Availability**: 3 AZ deployment
- **Auto Scaling**: 1-4 nodes based on demand
- **Security**: IAM + RBAC + Private subnets

##  Project Status

**Status**:  COMPLETED

All core requirements and bonus objectives successfully implemented:

### Core Requirements 
- ✅ Infrastructure as Code (Terraform)
- ✅ EKS cluster with VPC
- ✅ Application deployment
- ✅ Read-only developer access
- ✅ CI/CD pipeline


## Documentation

- [Detailed Deployment Guide](docs/deployment-guide.md)
- [Architecture Diagram](docs/architecture.png) *(to be added)*

## Contributing

1. Create feature branch: `git checkout -b feature/your-feature`
2. Make changes and commit
3. Push to branch: `git push origin feature/your-feature`
4. Create Pull Request
5. CI/CD will automatically run terraform plan

## Support

For questions or issues:
- Create GitHub issue
- Check deployment guide
- Verify AWS credentials and permissions

---

**InnovateMart DevOps Team** | Project Bedrock | 2025

