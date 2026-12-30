provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

locals {
  common_tags = merge(
    {
      Project    = var.project_name
      ManagedBy  = "terraform"
      Repository = "atlas-hybrid-cloud"
    },
    var.tags,
  )
}
