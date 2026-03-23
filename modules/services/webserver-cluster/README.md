# webserver-cluster (Day 10)

Web cluster (ALB + ASG + launch template) refactored for **loops and conditionals**:

- **`for_each`** on `aws_security_group_rule` (stable keys: `from_alb`, `egress_all`, etc.)
- **`for_each`** on scaling policies and CloudWatch alarms (empty map when autoscaling disabled)
- **`locals`** for environment-based **instance type** and shared maps
- **`for` expressions** in outputs: `security_group_rule_ids_by_key`, `autoscaling_policy_arns_by_key`

See root `README.md` for usage from `live/` environments.
