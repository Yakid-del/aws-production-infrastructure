# AWS Production Infrastructure with Terraform

## Project Overview

This project provisions a modular AWS network foundation
using Terraform.

The architecture is designed around security, network
segmentation, availability zones and infrastructure as code.

The initial implementation focuses on building a reusable
VPC networking foundation.

## Architecture

The planned network architecture includes:

- One Virtual Private Cloud (VPC)
- Two Availability Zones
- Two public subnets
- Two private subnets
- Internet Gateway
- Public route table
- Public subnet associations
- Restricted default security group
- Dedicated application security group

## Network Design

| Component | Configuration |
|---|---|
| AWS Region | us-west-1 |
| VPC CIDR | 10.0.0.0/16 |
| Public subnet 1 | 10.0.1.0/24 |
| Public subnet 2 | 10.0.2.0/24 |
| Private subnet 1 | 10.0.11.0/24 |
| Private subnet 2 | 10.0.12.0/24 |

## Security Design

The project follows the principle of least privilege.

- Default security group has no ingress or egress rules.
- Application security group has no inbound rules initially.
- Outbound HTTPS traffic is explicitly permitted.
- Public IP assignment is disabled by default on subnets.
- Private subnets have no direct internet route.

Application access rules will be introduced when the
application architecture is implemented.

## Technology Stack

- AWS
- Terraform
- AWS CLI
- Git
- GitHub
- Linux / Ubuntu WSL2

## Project Structure

```text
aws-production-infrastructure/
├── environments/
├── modules/
│   └── network/
│       ├── main.tf
│       ├── outputs.tf
│       └── variables.tf
├── main.tf
├── outputs.tf
├── providers.tf
├── variables.tf
├── versions.tf
├── .gitignore
├── .terraform.lock.hcl
└── README.md
