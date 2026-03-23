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
  default = "felix-tf-d10-fe"
}

variable "user_names" {
  type    = list(string)
  default = ["nina", "omar", "priya"]
}

resource "aws_iam_user" "from_set" {
  for_each = toset(var.user_names)
  name     = "${var.name_prefix}-${each.value}"
  tags = {
    Source = "for-each-set"
  }
}

variable "staff" {
  type = map(object({
    unit  = string
    owner = bool
  }))
  default = {
    quinn = { unit = "platform", owner = true }
    ria   = { unit = "product", owner = false }
  }
}

resource "aws_iam_user" "from_map" {
  for_each = var.staff
  name     = "${var.name_prefix}-${each.key}"
  tags = {
    Unit  = each.value.unit
    Owner = tostring(each.value.owner)
  }
}

output "principal_arns" {
  value = merge(
    { for k, u in aws_iam_user.from_set : k => u.arn },
    { for k, u in aws_iam_user.from_map : k => u.arn }
  )
}
