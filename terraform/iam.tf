# CodeBuild service roles
resource "aws_iam_role" "staging_build" {
  name = "${var.project_name}-staging-build-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "codebuild.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

resource "aws_iam_role" "production_build" {
  name = "${var.project_name}-production-build-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "codebuild.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

# Each build role can deploy only to its own S3 bucket and invalidate only its own CDN.
data "aws_iam_policy_document" "staging_build" {
  statement {
    sid       = "ListStagingBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.staging_site.arn]
  }
  statement {
    sid       = "WriteStagingObjects"
    effect    = "Allow"
    actions   = ["s3:PutObject", "s3:DeleteObject", "s3:GetObject"]
    resources = ["${aws_s3_bucket.staging_site.arn}/*"]
  }
  statement {
    sid       = "ReadAndWritePipelineArtifacts"
    effect    = "Allow"
    actions   = ["s3:GetBucketAcl", "s3:GetBucketLocation", "s3:ListBucket"]
    resources = [aws_s3_bucket.pipeline_artifacts.arn]
  }
  statement {
    sid       = "ReadAndWritePipelineArtifactObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"]
    resources = ["${aws_s3_bucket.pipeline_artifacts.arn}/*"]
  }
  statement {
    sid       = "CloudFrontStagingInvalidation"
    effect    = "Allow"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = [aws_cloudfront_distribution.staging.arn]
  }
  statement {
    sid       = "WriteBuildLogs"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.staging_build.arn}:*"]
  }
}

resource "aws_iam_role_policy" "staging_build" {
  name   = "${var.project_name}-staging-deploy-policy"
  role   = aws_iam_role.staging_build.id
  policy = data.aws_iam_policy_document.staging_build.json
}

data "aws_iam_policy_document" "production_build" {
  statement {
    sid       = "ListProductionBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.production_site.arn]
  }
  statement {
    sid       = "WriteProductionObjects"
    effect    = "Allow"
    actions   = ["s3:PutObject", "s3:DeleteObject", "s3:GetObject"]
    resources = ["${aws_s3_bucket.production_site.arn}/*"]
  }
  statement {
    sid       = "ReadAndWritePipelineArtifacts"
    effect    = "Allow"
    actions   = ["s3:GetBucketAcl", "s3:GetBucketLocation", "s3:ListBucket"]
    resources = [aws_s3_bucket.pipeline_artifacts.arn]
  }
  statement {
    sid       = "ReadAndWritePipelineArtifactObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"]
    resources = ["${aws_s3_bucket.pipeline_artifacts.arn}/*"]
  }
  statement {
    sid       = "CloudFrontProductionInvalidation"
    effect    = "Allow"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = [aws_cloudfront_distribution.production.arn]
  }
  statement {
    sid       = "WriteBuildLogs"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.production_build.arn}:*"]
  }
}

resource "aws_iam_role_policy" "production_build" {
  name   = "${var.project_name}-production-deploy-policy"
  role   = aws_iam_role.production_build.id
  policy = data.aws_iam_policy_document.production_build.json
}

# CodePipeline roles
resource "aws_iam_role" "staging_pipeline" {
  name = "${var.project_name}-staging-pipeline-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "codepipeline.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

resource "aws_iam_role" "production_pipeline" {
  name = "${var.project_name}-production-pipeline-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "codepipeline.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

data "aws_iam_policy_document" "staging_pipeline" {
  statement {
    sid    = "PipelineArtifactBucket"
    effect = "Allow"
    actions = [
      "s3:GetBucketVersioning", "s3:GetBucketLocation", "s3:GetBucketAcl",
      "s3:ListBucket", "s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"
    ]
    resources = [aws_s3_bucket.pipeline_artifacts.arn, "${aws_s3_bucket.pipeline_artifacts.arn}/*"]
  }
  statement {
    sid       = "UseGitHubConnection"
    effect    = "Allow"
    actions   = ["codestar-connections:UseConnection"]
    resources = [aws_codestarconnections_connection.github.arn]
  }
  statement {
    sid       = "RunStagingBuild"
    effect    = "Allow"
    actions   = ["codebuild:StartBuild", "codebuild:BatchGetBuilds"]
    resources = [aws_codebuild_project.staging.arn]
  }
}

resource "aws_iam_role_policy" "staging_pipeline" {
  name   = "${var.project_name}-staging-pipeline-policy"
  role   = aws_iam_role.staging_pipeline.id
  policy = data.aws_iam_policy_document.staging_pipeline.json
}

data "aws_iam_policy_document" "production_pipeline" {
  statement {
    sid    = "PipelineArtifactBucket"
    effect = "Allow"
    actions = [
      "s3:GetBucketVersioning", "s3:GetBucketLocation", "s3:GetBucketAcl",
      "s3:ListBucket", "s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"
    ]
    resources = [aws_s3_bucket.pipeline_artifacts.arn, "${aws_s3_bucket.pipeline_artifacts.arn}/*"]
  }
  statement {
    sid       = "UseGitHubConnection"
    effect    = "Allow"
    actions   = ["codestar-connections:UseConnection"]
    resources = [aws_codestarconnections_connection.github.arn]
  }
  statement {
    sid       = "RunProductionBuild"
    effect    = "Allow"
    actions   = ["codebuild:StartBuild", "codebuild:BatchGetBuilds"]
    resources = [aws_codebuild_project.production.arn]
  }
}

resource "aws_iam_role_policy" "production_pipeline" {
  name   = "${var.project_name}-production-pipeline-policy"
  role   = aws_iam_role.production_pipeline.id
  policy = data.aws_iam_policy_document.production_pipeline.json
}
