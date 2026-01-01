# Multi-Environment AWS Infrastructure with Terraform

Production-ready infrastructure as code for deploying containerized applications on AWS with VPC, ECS Fargate, and RDS PostgreSQL.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                            VPC                                   │
│  ┌──────────────────────┐    ┌──────────────────────┐          │
│  │    Public Subnets     │    │   Private Subnets    │          │
│  │  ┌────────────────┐  │    │  ┌────────────────┐  │          │
│  │  │      ALB       │  │    │  │  ECS Fargate   │  │          │
│  │  └────────────────┘  │    │  └────────────────┘  │          │
│  │  ┌────────────────┐  │    │  ┌────────────────┐  │          │
│  │  │  NAT Gateway   │──┼────┼─▶│      RDS       │  │          │
│  │  └────────────────┘  │    │  └────────────────┘  │          │
│  └──────────────────────┘    └──────────────────────┘          │
└─────────────────────────────────────────────────────────────────┘
```

## Project Structure

```
.
├── modules/
│   ├── vpc/          # VPC, subnets, NAT, routing
│   ├── ecs/          # ECS cluster, ALB, security groups
│   └── rds/          # RDS PostgreSQL, subnet groups
├── environments/
│   ├── dev/          # Development environment
│   ├── staging/      # Staging environment
│   └── prod/         # Production environment
└── scripts/
    └── setup-remote-state.sh
```

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured with appropriate credentials
- An AWS account

## Quick Start

### 1. Set Up Remote State (Optional but Recommended)

```bash
chmod +x scripts/setup-remote-state.sh
./scripts/setup-remote-state.sh my-terraform-state-bucket eu-west-2
```

### 2. Configure Variables

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 3. Deploy

```bash
terraform init
terraform plan
terraform apply
```

## Module Details

### VPC Module
- Multi-AZ VPC with configurable CIDR
- Public and private subnets
- NAT Gateway (single or per-AZ)
- Internet Gateway and routing

### ECS Module
- Fargate cluster with Container Insights
- Application Load Balancer
- Security groups for ALB and tasks
- IAM roles for task execution
- CloudWatch log group

### RDS Module
- PostgreSQL in private subnets
- Encrypted storage
- Configurable backup retention
- Performance Insights (optional)

## Environment Differences

| Feature | Dev | Staging | Prod |
|---------|-----|---------|------|
| NAT Gateway | Single | Single | Per-AZ |
| Fargate Spot | Yes | Yes | No |
| RDS Multi-AZ | No | No | Yes |
| Deletion Protection | No | No | Yes |
| Backup Retention | 1 day | 7 days | 30 days |

## Cost Optimization

Dev environment uses:
- Single NAT Gateway (~$32/month saved)
- Fargate Spot (up to 70% savings)
- Smallest RDS instance
- Minimal backup retention

## Security Considerations

- RDS in private subnets only
- Security groups restrict traffic flow
- Encrypted RDS storage
- No public IPs on ECS tasks

## Cleanup

```bash
terraform destroy
```

## Next Steps

1. Add HTTPS listener with ACM certificate
2. Set up CI/CD pipeline
3. Add monitoring module with CloudWatch alarms
4. Configure autoscaling for ECS services
