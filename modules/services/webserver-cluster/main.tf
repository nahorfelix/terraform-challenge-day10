data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "availability-zone"
    values = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d", "us-east-1f"]
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "example" {
  name_prefix   = "${var.cluster_name}-lt-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = local.effective_instance_type

  vpc_security_group_ids = [aws_security_group.instance.id]

  user_data = base64encode(templatefile("${path.module}/user-data.sh", {
    cluster_name = var.cluster_name
    server_port  = var.server_port
  }))

  tag_specifications {
    resource_type = "instance"
    tags = merge(
      { Name = var.cluster_name },
      var.custom_tags
    )
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "example" {
  name                = "${var.cluster_name}-asg"
  vpc_zone_identifier = data.aws_subnets.default.ids
  target_group_arns   = [aws_lb_target_group.asg.arn]
  health_check_type   = "ELB"

  min_size = var.min_size
  max_size = var.max_size

  launch_template {
    id      = aws_launch_template.example.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = var.cluster_name
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = var.custom_tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group" "instance" {
  name        = "${var.cluster_name}-instance"
  description = "Security group for ${var.cluster_name} instances"
  vpc_id      = data.aws_vpc.default.id

  tags = merge({
    Name = "${var.cluster_name}-instance-sg"
  }, var.custom_tags)
}

resource "aws_security_group" "alb" {
  name        = "${var.cluster_name}-alb"
  description = "Security group for ${var.cluster_name} Application Load Balancer"
  vpc_id      = data.aws_vpc.default.id

  tags = merge({
    Name = "${var.cluster_name}-alb-sg"
  }, var.custom_tags)
}

# Day 10: repeated rule types collapsed into for_each with stable keys
resource "aws_security_group_rule" "instance" {
  for_each = local.instance_security_rules

  security_group_id = aws_security_group.instance.id
  type              = each.value.type
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  protocol          = each.value.protocol
  description       = each.value.description

  source_security_group_id = lookup(each.value, "source_security_group_id", null)
  cidr_blocks              = lookup(each.value, "cidr_blocks", null)
}

resource "aws_security_group_rule" "alb" {
  for_each = local.alb_security_rules

  security_group_id = aws_security_group.alb.id
  type              = each.value.type
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  protocol          = each.value.protocol
  description       = each.value.description

  source_security_group_id = lookup(each.value, "source_security_group_id", null)
  cidr_blocks              = lookup(each.value, "cidr_blocks", null)
}

resource "aws_lb" "example" {
  name               = "${var.cluster_name}-alb"
  load_balancer_type = "application"
  subnets            = data.aws_subnets.default.ids
  security_groups    = [aws_security_group.alb.id]
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.example.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.asg.arn
  }
}

resource "aws_lb_target_group" "asg" {
  name     = "${var.cluster_name}-tg"
  port     = var.server_port
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default.id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }
}

# Day 10: optional resources via for_each on a map that may be empty
resource "aws_autoscaling_policy" "scaling" {
  for_each = local.scaling_policies

  name                   = "${var.cluster_name}-${each.key == "scale_up" ? "scale-up" : "scale-down"}"
  scaling_adjustment     = each.value.scaling_adjustment
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.example.name
}

resource "aws_cloudwatch_metric_alarm" "cpu" {
  for_each = local.cpu_alarms

  alarm_name          = "${var.cluster_name}-cpu-${each.key}"
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "120"
  statistic           = "Average"
  threshold           = each.value.threshold
  alarm_description   = each.value.description
  alarm_actions       = [aws_autoscaling_policy.scaling[each.value.policy_key].arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.example.name
  }
}
