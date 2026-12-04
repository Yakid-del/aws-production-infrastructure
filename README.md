# AWS Production Infrastructure with Terraform

## Project Overview

This project provisions a modular AWS network foundation using Terraform.

It demonstrates Infrastructure as Code (IaC), secure remote state management, network segmentation, security group configuration, and multi-Availability Zone architecture.

The infrastructure is designed as a reusable foundation for future application workloads.

**Deployment status:** Initial network infrastructure successfully deployed and verified.

### Project Scope

This project currently delivers an AWS network infrastructure foundation.
It does not include application hosting or compute infrastructure.

No EC2 instances, NAT Gateways, Application Load Balancers, or RDS
databases are deployed as part of the current implementation.

## Architecture

The infrastructure consists of:

- One AWS Virtual Private Cloud (VPC).
- Two Availability Zones.
- Two public subnets.
- Two private subnets.
- One Internet Gateway.
- A dedicated public route table.
- Public subnet route table associations.
- A restricted default security group.
- A dedicated application security group.
- An Amazon S3 remote Terraform state backend.
- Native S3 state locking.

### Network Architecture

```mermaid
flowchart TB
    Internet((Internet))
    IGW[Internet Gateway]

    subgraph AWS["AWS us-west-1"]
        subgraph VPC["VPC 10.0.0.0/16"]
            subgraph AZ1["Availability Zone us-west-1a"]
                PUB1["Public Subnet 10.0.1.0/24"]
                PRIV1["Private Subnet 10.0.11.0/24"]
            end

            subgraph AZ2["Availability Zone us-west-1c"]
                PUB2["Public Subnet 10.0.2.0/24"]
                PRIV2["Private Subnet 10.0.12.0/24"]
            end

            RT["Public Route Table"]
        end
    end

    Internet --- IGW
    IGW --- RT
    RT --- PUB1
    RT --- PUB2
```

Private subnets use the VPC main route table and have no direct Internet Gateway route.

## Network Design

| Component | Configuration |
|---|---|
| AWS Region | us-west-1 |
| VPC CIDR | 10.0.0.0/16 |
| Availability Zones | us-west-1a, us-west-1c |
| Public subnet 1 | 10.0.1.0/24 |
| Public subnet 2 | 10.0.2.0/24 |
| Private subnet 1 | 10.0.11.0/24 |
| Private subnet 2 | 10.0.12.0/24 |

## Security Design

The project follows the principle of least privilege.

- Default security group has no inbound or outbound rules.
- Application security group has no inbound rules initially.
- Outbound HTTPS traffic is explicitly permitted on TCP port 443.
- Public IP assignment is disabled by default on all subnets.
- Private subnets have no direct Internet Gateway route.
- The S3 state bucket has public access blocked.
- S3 bucket versioning is enabled.
- S3 server-side encryption is enabled.
- S3 bucket policy denies insecure transport.

Application ingress rules will be introduced when the application architecture is implemented.

## Terraform Remote State Management

Terraform state is stored remotely in Amazon S3.

The backend configuration uses:

- S3 remote state storage.
- Server-side encryption.
- State versioning.
- Native S3 state locking using `use_lockfile = true`.

A separate bootstrap configuration provisions the S3 bucket.

The bootstrap configuration maintains its own local Terraform state and must be preserved independently of the main infrastructure state.

## Technology Stack

- Amazon Web Services (AWS)
- Terraform
- AWS CLI
- Git
- GitHub
- Linux / Ubuntu WSL2

## Project Structure

```text
aws-production-infrastructure/
├── backend-bootstrap/
│   ├── main.tf
│   ├── outputs.tf
│   ├── versions.tf
│   └── .terraform.lock.hcl
├── modules/
│   └── network/
│       ├── main.tf
│       ├── outputs.tf
│       └── variables.tf
├── environments/
├── main.tf
├── outputs.tf
├── providers.tf
├── variables.tf
├── versions.tf
├── .gitignore
├── .terraform.lock.hcl
└── README.md
```

## Deployment Instructions

### Prerequisites

- AWS CLI installed.
- Terraform installed.
- AWS credentials configured through an appropriate authentication method.
- An AWS account with permissions to manage the required resources.

### 1. Authenticate with AWS

```bash
aws sso login --profile devops --use-device-code
```

Verify authentication:

```bash
aws sts get-caller-identity --profile devops
```

### 2. Initialize the Bootstrap Configuration

```bash
cd backend-bootstrap
terraform init
terraform validate
terraform plan
```

Review the plan before deploying the bootstrap resources.

```bash
terraform apply
```

The bootstrap configuration creates the S3 bucket used for Terraform remote state.

**Important:** Preserve the bootstrap configuration and its local state. Do not destroy the state bucket while the main Terraform backend still depends on it.

### 3. Initialize the Main Infrastructure

Return to the project root:

```bash
cd ..
```

Initialize the remote backend:

```bash
terraform init
```

### 4. Validate and Review

```bash
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the proposed infrastructure changes before applying them.

### 5. Deploy Infrastructure

```bash
terraform apply
```

Review the plan and explicitly approve the deployment when prompted.

## Infrastructure Verification

The deployment was verified using Terraform and AWS CLI.

### Terraform State

```bash
terraform state list
```

### VPC Verification

```bash
aws ec2 describe-vpcs \
  --filters "Name=tag:Name,Values=aws-production-infrastructure-vpc" \
  --profile devops \
  --region us-west-1
```

### Subnet Verification

```bash
aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=<VPC_ID>" \
  --profile devops \
  --region us-west-1
```

### Route Table Verification

```bash
aws ec2 describe-route-tables \
  --filters "Name=vpc-id,Values=<VPC_ID>" \
  --profile devops \
  --region us-west-1
```

### Security Group Verification

```bash
aws ec2 describe-security-groups \
  --filters "Name=vpc-id,Values=<VPC_ID>" \
  --profile devops \
  --region us-west-1
```

### Terraform Drift Verification

```bash
terraform plan
```

Expected result after a successful deployment with no configuration drift:

```text
No changes. Your infrastructure matches the configuration.
```

## Cost Considerations

This initial implementation avoids deploying compute and high-cost networking components.

It does not currently provision:

- EC2 instances.
- NAT Gateways.
- Application Load Balancers.
- RDS databases.

Amazon S3 storage, requests, and other AWS operations may still incur charges.

Review AWS pricing before expanding the infrastructure.

## Future Improvements

Potential future enhancements include:

- Application Load Balancer.
- Auto Scaling Groups.
- EC2 application workloads.
- IAM roles and instance profiles.
- Private connectivity through VPC endpoints.
- Ansible configuration management.
- CI/CD using GitHub Actions.
- Monitoring and observability.

## Author

**Yakubu Idris**

GitHub: [Yakid-del](https://github.com/Yakid-del)

Repository: [aws-production-infrastructure](https://github.com/Yakid-del/aws-production-infrastructure)
