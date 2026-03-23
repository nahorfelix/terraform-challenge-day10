output "alb_dns_name" {
  value       = aws_lb.example.dns_name
  description = "The domain name of the load balancer"
}

output "alb_arn" {
  value       = aws_lb.example.arn
  description = "The ARN of the load balancer"
}

output "alb_zone_id" {
  value       = aws_lb.example.zone_id
  description = "The hosted zone ID of the load balancer"
}

output "asg_name" {
  value       = aws_autoscaling_group.example.name
  description = "The name of the Auto Scaling Group"
}

output "asg_arn" {
  value       = aws_autoscaling_group.example.arn
  description = "The ARN of the Auto Scaling Group"
}

output "launch_template_id" {
  value       = aws_launch_template.example.id
  description = "The ID of the launch template"
}

output "target_group_arn" {
  value       = aws_lb_target_group.asg.arn
  description = "The ARN of the target group"
}

output "alb_security_group_id" {
  value       = aws_security_group.alb.id
  description = "The ID of the ALB security group"
}

output "instance_security_group_id" {
  value       = aws_security_group.instance.id
  description = "The ID of the instance security group"
}

output "vpc_id" {
  value       = data.aws_vpc.default.id
  description = "The ID of the VPC where resources are created"
}

output "subnet_ids" {
  value       = data.aws_subnets.default.ids
  description = "The IDs of the subnets where resources are created"
}

output "effective_instance_type" {
  value       = local.effective_instance_type
  description = "Instance type after applying environment default and optional override"
}

output "autoscaling_enabled" {
  value       = var.enable_autoscaling
  description = "Whether autoscaling policies and alarms were requested"
}

# Day 10: for expression — single map of all SG rule IDs (useful for audits / wiring)
output "security_group_rule_ids_by_key" {
  value = merge(
    { for k, r in aws_security_group_rule.instance : "instance:${k}" => r.id },
    { for k, r in aws_security_group_rule.alb : "alb:${k}" => r.id }
  )
  description = "Map of logical rule key to security group rule ID"
}

# Day 10: for expression — policy ARNs keyed by stable name (empty if autoscaling off)
output "autoscaling_policy_arns_by_key" {
  value       = { for k, p in aws_autoscaling_policy.scaling : k => p.arn }
  description = "Map of scale_up / scale_down to policy ARN when enable_autoscaling is true"
}

output "scale_up_policy_arn" {
  value       = try(aws_autoscaling_policy.scaling["scale_up"].arn, null)
  description = "ARN of scale up policy if created"
}

output "scale_down_policy_arn" {
  value       = try(aws_autoscaling_policy.scaling["scale_down"].arn, null)
  description = "ARN of scale down policy if created"
}
