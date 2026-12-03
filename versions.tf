terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket       = "aws-production-infrastructure-tfstate-345843270489"
    key          = "terraform.tfstate"
    region       = "us-west-1"
    profile      = "devops"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
