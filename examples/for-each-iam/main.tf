# -----------------------------------------------------------------------------
# Day 10 — for_each (SAFE when membership changes)
#
# Keys are stable: aws_iam_user.example["alice"], not [0].
# Removing "alice" only destroys that user; "bob" and "charlie" keep the same
# addresses.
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
  type    = string
  default = "day10-fe-demo"
}

# Caller passes a list; module converts with toset() for stable for_each keys.
variable "user_names" {
  type        = list(string)
  description = "Usernames (unique). Order does not affect resource addresses when using toset()."
  default     = ["alice", "bob", "charlie"]
}

resource "aws_iam_user" "by_name" {
  for_each = toset(var.user_names)
  name     = "${var.name_prefix}-${each.value}"
  tags = {
    CreatedBy = "terraform-day10-for-each"
  }
}

# Map of objects — each.key is username, each.value holds attributes
variable "users" {
  type = map(object({
    department = string
    admin      = bool
  }))
  default = {
    dana = { department = "engineering", admin = true }
    erin = { department = "marketing", admin = false }
  }
}

resource "aws_iam_user" "with_meta" {
  for_each = var.users
  name     = "${var.name_prefix}-${each.key}"
  tags = {
    Department = each.value.department
    Admin      = tostring(each.value.admin)
  }
}

# for expression: map username => ARN (submission-friendly output)
output "user_arns_by_username" {
  value = { for name, u in aws_iam_user.by_name : name => u.arn }
}

output "meta_user_arns" {
  value = { for name, u in aws_iam_user.with_meta : name => u.arn }
}
