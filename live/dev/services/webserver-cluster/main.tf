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

  cluster_name = "webservers-day10-dev"
  environment  = "dev"
  # instance_type left empty => locals pick t3.micro for dev

  min_size = 1
  max_size = 4

  server_port        = 8080
  enable_autoscaling = true

  custom_tags = {
    Environment = "dev"
    Challenge   = "day10"
  }
}

output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}

output "effective_instance_type" {
  value = module.webserver_cluster.effective_instance_type
}

output "security_group_rule_ids_by_key" {
  value = module.webserver_cluster.security_group_rule_ids_by_key
}

output "autoscaling_policy_arns_by_key" {
  value = module.webserver_cluster.autoscaling_policy_arns_by_key
}
