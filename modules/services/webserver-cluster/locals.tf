locals {
  default_instance_type_by_env = {
    production = "t3.small"
    staging    = "t3.micro"
    dev        = "t3.micro"
  }

  effective_instance_type = var.instance_type != "" ? var.instance_type : lookup(
    local.default_instance_type_by_env,
    var.environment,
    "t3.micro"
  )

  instance_security_rules = {
    from_alb = {
      type                     = "ingress"
      from_port                = var.server_port
      to_port                  = var.server_port
      protocol                 = "tcp"
      source_security_group_id = aws_security_group.alb.id
      description              = "Allow inbound traffic from ALB"
    }
    egress_all = {
      type        = "egress"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound traffic"
    }
  }

  alb_security_rules = {
    http_public = {
      type        = "ingress"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow inbound HTTP traffic from internet"
    }
    egress_all = {
      type        = "egress"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound traffic"
    }
  }

  scaling_policies = var.enable_autoscaling ? {
    scale_up = {
      scaling_adjustment = 1
    }
    scale_down = {
      scaling_adjustment = -1
    }
  } : {}

  cpu_alarms = var.enable_autoscaling ? {
    high = {
      comparison_operator = "GreaterThanThreshold"
      threshold           = "80"
      policy_key          = "scale_up"
      description         = "Scale out when average CPU is high"
    }
    low = {
      comparison_operator = "LessThanThreshold"
      threshold           = "10"
      policy_key          = "scale_down"
      description         = "Scale in when average CPU is low"
    }
  } : {}
}
