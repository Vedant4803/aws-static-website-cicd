variable "aws_region" {
  description = "AWS Region. Use ap-south-1 (Mumbai); CodeConnections for GitHub is not available in ap-south-2 (Hyderabad)."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short lowercase project prefix used in AWS resource names and S3 buckets."
  type        = string
  default     = "uc11-static-cicd"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "project_name must be 3-20 characters and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "github_full_repository" {
  description = "GitHub repository in owner/repository format, preserving exact capitalization."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_full_repository))
    error_message = "Set github_full_repository to the exact GitHub owner/repository, for example Vedant4803/aws-static-website-cicd."
  }
}

variable "staging_branch" {
  description = "Git branch that deploys to the staging environment."
  type        = string
  default     = "staging"
}

variable "production_branch" {
  description = "Git branch that deploys to the production environment."
  type        = string
  default     = "main"
}

variable "cloudfront_price_class" {
  description = "CloudFront price class. PriceClass_200 includes edge locations in India and many other regions."
  type        = string
  default     = "PriceClass_200"

  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.cloudfront_price_class)
    error_message = "Choose PriceClass_100, PriceClass_200, or PriceClass_All."
  }
}
