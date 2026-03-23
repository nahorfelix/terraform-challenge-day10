# -----------------------------------------------------------------------------
# Day 10 — count example (FRAGILE with lists)
#
# count.index is 0, 1, 2, ... for each instance. The resource address is
# aws_iam_user.example[0], aws_iam_user.example[1], ...
#
# BREAKAGE: If user_names = ["alice", "bob", "charlie"] and you REMOVE "alice",
# the list becomes ["bob", "charlie"]. Now count.index 0 maps to "bob" but
# state still has [0]=alice — Terraform destroys alice's user and tries to
# recreate [0] as bob, and RENUMBERS charlie from [2] to [1], causing churn.
# -----------------------------------------------------------------------------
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
  type        = string
  description = "Prefix so IAM user names are unique in your account"
  default     = "day10-count-demo"
}

variable "user_names" {
  type        = list(string)
  description = "Ordered list — order matters for count; middle removals are dangerous."
  default     = ["alice", "bob", "charlie"]
}

resource "aws_iam_user" "example" {
  count = length(var.user_names)
  name  = "${var.name_prefix}-${var.user_names[count.index]}"
}

output "user_names_by_index" {
  value = { for i, u in aws_iam_user.example : i => u.name }
}
