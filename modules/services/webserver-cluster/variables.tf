variable "cluster_name" {
  description = "Prefix for named resources in this stack"
  type        = string
}

variable "min_size" {
  description = "ASG minimum capacity"
  type        = number
}

variable "max_size" {
  description = "ASG maximum capacity"
  type        = number
}

variable "environment" {
  description = "dev | staging | production — picks default instance type when instance_type is unset"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "Non-empty string overrides environment default"
  type        = string
  default     = ""
}

variable "server_port" {
  description = "App listens here behind the ALB"
  type        = number
  default     = 8080
}

variable "enable_autoscaling" {
  description = "When false, scaling policies and CPU alarms are omitted"
  type        = bool
  default     = true
}

variable "custom_tags" {
  description = "Extra tags on SGs; also propagated on ASG via dynamic blocks"
  type        = map(string)
  default     = {}
}
