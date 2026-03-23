# ---------------------------------------------------------------------------------------------------------------------
# REQUIRED
# ---------------------------------------------------------------------------------------------------------------------

variable "cluster_name" {
  description = "The name to use for all cluster resources"
  type        = string
}

variable "min_size" {
  description = "Minimum number of EC2 instances in the ASG"
  type        = number
}

variable "max_size" {
  description = "Maximum number of EC2 instances in the ASG"
  type        = number
}

# ---------------------------------------------------------------------------------------------------------------------
# OPTIONAL
# ---------------------------------------------------------------------------------------------------------------------

variable "environment" {
  description = "Logical environment (dev, staging, production). Used with locals to pick default instance type when instance_type is empty."
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type. Leave empty (\"\") to use environment-based default from locals."
  type        = string
  default     = ""
}

variable "server_port" {
  description = "Port the server uses for HTTP"
  type        = number
  default     = 8080
}

variable "enable_autoscaling" {
  description = "When true, create scaling policies and CPU alarms (implemented with for_each on a non-empty map)."
  type        = bool
  default     = true
}

variable "custom_tags" {
  description = "Custom tags to apply to security groups (ASG uses dynamic tag blocks)."
  type        = map(string)
  default     = {}
}
