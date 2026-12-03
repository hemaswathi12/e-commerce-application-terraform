
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  /*
  backend "s3" {
    bucket         = "hemaswathi-ecommerce-tfstate"
    key            = "environments/dev/terraform.tfstate"
    region         = "us-west-1"
    dynamodb_table = "hemaswathi-ecommerce-tflocks"
    encrypt        = true
  }
  */
}

# Default provider: retains the common tags for existing infrastructure
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.common_tags
  }
}

provider "aws" {
  alias  = "untagged"
  region = var.aws_region
}
