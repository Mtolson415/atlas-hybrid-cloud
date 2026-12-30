variable "aws_region" {
  description = "AWS Region used by the example environment."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", var.aws_region))
    error_message = "aws_region must be a valid AWS Region name such as us-east-1."
  }
}

variable "project_name" {
  description = "Project tag applied to resources managed by this configuration."
  type        = string
  default     = "atlas"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,32}$", var.project_name))
    error_message = "project_name must contain 3-32 lowercase letters, digits or hyphens."
  }
}

variable "tags" {
  description = "Additional tags merged into the default tag set."
  type        = map(string)
  default     = {}
}
