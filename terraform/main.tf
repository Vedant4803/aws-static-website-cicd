data "aws_caller_identity" "current" {}

locals {
  bucket_base            = "${var.project_name}-${data.aws_caller_identity.current.account_id}-${var.aws_region}"
  staging_bucket_name    = "${local.bucket_base}-staging"
  production_bucket_name = "${local.bucket_base}-prod"
  artifact_bucket_name   = "${local.bucket_base}-artifacts"

  common_tags = {
    Project   = var.project_name
    UseCase   = "UC11"
    ManagedBy = "Terraform"
  }
}

# -----------------------------------------------------------------------------
# Private S3 buckets: staging, production and CodePipeline artifacts
# -----------------------------------------------------------------------------
resource "aws_s3_bucket" "staging_site" {
  bucket        = local.staging_bucket_name
  force_destroy = true
  tags          = merge(local.common_tags, { Environment = "staging" })
}

resource "aws_s3_bucket" "production_site" {
  bucket        = local.production_bucket_name
  force_destroy = true
  tags          = merge(local.common_tags, { Environment = "production" })
}

resource "aws_s3_bucket" "pipeline_artifacts" {
  bucket        = local.artifact_bucket_name
  force_destroy = true
  tags          = merge(local.common_tags, { Environment = "shared" })
}


resource "aws_s3_bucket_ownership_controls" "staging_site" {
  bucket = aws_s3_bucket.staging_site.id
  rule { object_ownership = "BucketOwnerEnforced" }
}

resource "aws_s3_bucket_ownership_controls" "production_site" {
  bucket = aws_s3_bucket.production_site.id
  rule { object_ownership = "BucketOwnerEnforced" }
}

resource "aws_s3_bucket_ownership_controls" "pipeline_artifacts" {
  bucket = aws_s3_bucket.pipeline_artifacts.id
  rule { object_ownership = "BucketOwnerEnforced" }
}

resource "aws_s3_bucket_versioning" "staging_site" {
  bucket = aws_s3_bucket.staging_site.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_versioning" "production_site" {
  bucket = aws_s3_bucket.production_site.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_versioning" "pipeline_artifacts" {
  bucket = aws_s3_bucket.pipeline_artifacts.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "staging_site" {
  bucket = aws_s3_bucket.staging_site.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "production_site" {
  bucket = aws_s3_bucket.production_site.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "pipeline_artifacts" {
  bucket = aws_s3_bucket.pipeline_artifacts.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_public_access_block" "staging_site" {
  bucket                  = aws_s3_bucket.staging_site.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "production_site" {
  bucket                  = aws_s3_bucket.production_site.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "pipeline_artifacts" {
  bucket                  = aws_s3_bucket.pipeline_artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "staging_site" {
  bucket = aws_s3_bucket.staging_site.id
  rule {
    id     = "expire-old-versions-and-abandoned-uploads"
    status = "Enabled"
    filter { prefix = "" }
    noncurrent_version_expiration { noncurrent_days = 30 }
    abort_incomplete_multipart_upload { days_after_initiation = 7 }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "production_site" {
  bucket = aws_s3_bucket.production_site.id
  rule {
    id     = "expire-old-versions-and-abandoned-uploads"
    status = "Enabled"
    filter { prefix = "" }
    noncurrent_version_expiration { noncurrent_days = 30 }
    abort_incomplete_multipart_upload { days_after_initiation = 7 }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "pipeline_artifacts" {
  bucket = aws_s3_bucket.pipeline_artifacts.id
  rule {
    id     = "expire-pipeline-artifacts"
    status = "Enabled"
    filter { prefix = "" }
    expiration { days = 30 }
    noncurrent_version_expiration { noncurrent_days = 30 }
    abort_incomplete_multipart_upload { days_after_initiation = 7 }
  }
}

# -----------------------------------------------------------------------------
# CloudFront OAC: both private S3 origins are served only through CloudFront
# -----------------------------------------------------------------------------
resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "${var.project_name}-s3-oac"
  description                       = "Signed CloudFront access to private UC11 website buckets"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "staging" {
  enabled             = true
  comment             = "UC11 staging static website"
  default_root_object = "index.html"
  price_class         = var.cloudfront_price_class

  origin {
    domain_name              = aws_s3_bucket.staging_site.bucket_regional_domain_name
    origin_id                = "staging-s3-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
    s3_origin_config { origin_access_identity = "" }
  }

  default_cache_behavior {
    target_origin_id       = "staging-s3-origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
    minimum_protocol_version       = "TLSv1.2_2021"
  }

  tags       = merge(local.common_tags, { Environment = "staging" })
  depends_on = [aws_s3_bucket_ownership_controls.staging_site]
}

resource "aws_cloudfront_distribution" "production" {
  enabled             = true
  comment             = "UC11 production static website"
  default_root_object = "index.html"
  price_class         = var.cloudfront_price_class

  origin {
    domain_name              = aws_s3_bucket.production_site.bucket_regional_domain_name
    origin_id                = "production-s3-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
    s3_origin_config { origin_access_identity = "" }
  }

  default_cache_behavior {
    target_origin_id       = "production-s3-origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
    minimum_protocol_version       = "TLSv1.2_2021"
  }

  tags       = merge(local.common_tags, { Environment = "production" })
  depends_on = [aws_s3_bucket_ownership_controls.production_site]
}

# CloudFront can read website objects; S3 itself remains private.
data "aws_iam_policy_document" "staging_bucket_policy" {
  statement {
    sid       = "AllowCloudFrontReadOnly"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.staging_site.arn}/*"]
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.staging.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "staging_site" {
  bucket = aws_s3_bucket.staging_site.id
  policy = data.aws_iam_policy_document.staging_bucket_policy.json
}

data "aws_iam_policy_document" "production_bucket_policy" {
  statement {
    sid       = "AllowCloudFrontReadOnly"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.production_site.arn}/*"]
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.production.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "production_site" {
  bucket = aws_s3_bucket.production_site.id
  policy = data.aws_iam_policy_document.production_bucket_policy.json
}

# -----------------------------------------------------------------------------
# GitHub connection. Terraform creates it as PENDING; approve it in AWS Console.
# -----------------------------------------------------------------------------
resource "aws_codestarconnections_connection" "github" {
  name          = "${var.project_name}-github"
  provider_type = "GitHub"
  tags          = local.common_tags
}
