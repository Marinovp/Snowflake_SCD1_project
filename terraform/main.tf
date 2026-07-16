terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.53.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = "default"
}

module "s3" {
  source = "./modules/s3"

  environment = var.environment
}
