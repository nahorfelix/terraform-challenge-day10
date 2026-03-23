terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "webserver_cluster" {
  source = "../../../../modules/services/webserver-cluster"

  cluster_name = "webservers-day10-prod"
  environment  = "production"
  # instance_type empty => locals pick t3.small for production

  min_size = 2
  max_size = 8

  server_port        = 8080
  enable_autoscaling = false

  custom_tags = {
    Environment = "production"
    Challenge   = "day10"
  }
}

output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}

output "effective_instance_type" {
  value = module.webserver_cluster.effective_instance_type
}

output "autoscaling_policy_arns_by_key" {
  value = module.webserver_cluster.autoscaling_policy_arns_by_key
}
