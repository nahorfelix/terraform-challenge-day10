# webserver-cluster

ALB + target group + ASG + launch template (Amazon Linux 2, `path.module` user-data). Security group rules and optional autoscaling run off `for_each` maps built in `locals.tf`. Caller sets `environment` for default instance sizing or passes a non-empty `instance_type` to override.
