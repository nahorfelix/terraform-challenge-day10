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
  region = var.aws_region
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "felix-tf-d10-c"
}

variable "user_names" {
  type    = list(string)
  default = ["nina", "omar", "priya"]
}

resource "aws_iam_user" "indexed" {
  count = length(var.user_names)
  name  = "${var.name_prefix}-${var.user_names[count.index]}"
}

output "users_by_index" {
  value = { for i, u in aws_iam_user.indexed : i => u.name }
}
