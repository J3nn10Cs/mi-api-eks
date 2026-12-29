terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region     = "us-east-1"
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true

  endpoints {
    ecr = "http://localhost:4566"
    sts = "http://localhost:4566"
  }
}

resource "aws_ecr_repository" "mi_api" {
  name = "mi-api"
}

output "url_repositorio" {
  value = aws_ecr_repository.mi_api.repository_url
}