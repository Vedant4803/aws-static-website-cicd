# CloudWatch log groups are pre-created so retention is controlled.
resource "aws_cloudwatch_log_group" "staging_build" {
  name              = "/aws/codebuild/${var.project_name}-staging-build"
  retention_in_days = 14
  tags              = merge(local.common_tags, { Environment = "staging" })
}

resource "aws_cloudwatch_log_group" "production_build" {
  name              = "/aws/codebuild/${var.project_name}-production-build"
  retention_in_days = 14
  tags              = merge(local.common_tags, { Environment = "production" })
}

resource "aws_codebuild_project" "staging" {
  name          = "${var.project_name}-staging-build"
  description   = "Validate and deploy the staging website to its private S3 bucket, then invalidate CloudFront."
  service_role  = aws_iam_role.staging_build.arn
  build_timeout = 15

  source {
    type      = "CODEPIPELINE"
    buildspec = "buildspec.yml"
  }

  artifacts { type = "CODEPIPELINE" }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:7.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "BUCKET_NAME"
      value = aws_s3_bucket.staging_site.bucket
    }
    environment_variable {
      name  = "DISTRIBUTION_ID"
      value = aws_cloudfront_distribution.staging.id
    }
    environment_variable {
      name  = "DEPLOY_ENV"
      value = "STAGING"
    }
  }

  logs_config {
    cloudwatch_logs {
      status     = "ENABLED"
      group_name = aws_cloudwatch_log_group.staging_build.name
    }
  }

  tags       = merge(local.common_tags, { Environment = "staging" })
  depends_on = [aws_iam_role_policy.staging_build]
}

resource "aws_codebuild_project" "production" {
  name          = "${var.project_name}-production-build"
  description   = "Validate and deploy the production website to its private S3 bucket, then invalidate CloudFront."
  service_role  = aws_iam_role.production_build.arn
  build_timeout = 15

  source {
    type      = "CODEPIPELINE"
    buildspec = "buildspec.yml"
  }

  artifacts { type = "CODEPIPELINE" }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:7.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "BUCKET_NAME"
      value = aws_s3_bucket.production_site.bucket
    }
    environment_variable {
      name  = "DISTRIBUTION_ID"
      value = aws_cloudfront_distribution.production.id
    }
    environment_variable {
      name  = "DEPLOY_ENV"
      value = "PRODUCTION"
    }
  }

  logs_config {
    cloudwatch_logs {
      status     = "ENABLED"
      group_name = aws_cloudwatch_log_group.production_build.name
    }
  }

  tags       = merge(local.common_tags, { Environment = "production" })
  depends_on = [aws_iam_role_policy.production_build]
}

resource "aws_codepipeline" "staging" {
  name     = "${var.project_name}-staging-pipeline"
  role_arn = aws_iam_role.staging_pipeline.arn

  artifact_store {
    location = aws_s3_bucket.pipeline_artifacts.bucket
    type     = "S3"
  }

  stage {
    name = "Source"
    action {
      name             = "GitHubStagingSource"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source_output"]
      configuration = {
        ConnectionArn        = aws_codestarconnections_connection.github.arn
        FullRepositoryId     = var.github_full_repository
        BranchName           = var.staging_branch
        OutputArtifactFormat = "CODE_ZIP"
        DetectChanges        = "true"
      }
    }
  }

  stage {
    name = "BuildAndDeploy"
    action {
      name             = "DeployStagingWebsite"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["build_output"]
      configuration = {
        ProjectName = aws_codebuild_project.staging.name
      }
    }
  }

  tags       = merge(local.common_tags, { Environment = "staging" })
  depends_on = [aws_iam_role_policy.staging_pipeline, aws_s3_bucket_versioning.pipeline_artifacts]
}

resource "aws_codepipeline" "production" {
  name     = "${var.project_name}-production-pipeline"
  role_arn = aws_iam_role.production_pipeline.arn

  artifact_store {
    location = aws_s3_bucket.pipeline_artifacts.bucket
    type     = "S3"
  }

  stage {
    name = "Source"
    action {
      name             = "GitHubProductionSource"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source_output"]
      configuration = {
        ConnectionArn        = aws_codestarconnections_connection.github.arn
        FullRepositoryId     = var.github_full_repository
        BranchName           = var.production_branch
        OutputArtifactFormat = "CODE_ZIP"
        DetectChanges        = "true"
      }
    }
  }

  stage {
    name = "BuildAndDeploy"
    action {
      name             = "DeployProductionWebsite"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["build_output"]
      configuration = {
        ProjectName = aws_codebuild_project.production.name
      }
    }
  }

  tags       = merge(local.common_tags, { Environment = "production" })
  depends_on = [aws_iam_role_policy.production_pipeline, aws_s3_bucket_versioning.pipeline_artifacts]
}
