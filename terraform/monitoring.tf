resource "aws_cloudwatch_metric_alarm" "staging_failed_builds" {
  alarm_name          = "${var.project_name}-staging-build-failed"
  alarm_description   = "At least one staging CodeBuild build failed in the last 5 minutes. See the build logs for details."
  namespace           = "AWS/CodeBuild"
  metric_name         = "FailedBuilds"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  dimensions          = { ProjectName = aws_codebuild_project.staging.name }
  tags                = merge(local.common_tags, { Environment = "staging" })
}

resource "aws_cloudwatch_metric_alarm" "production_failed_builds" {
  alarm_name          = "${var.project_name}-production-build-failed"
  alarm_description   = "At least one production CodeBuild build failed in the last 5 minutes. See the build logs for details."
  namespace           = "AWS/CodeBuild"
  metric_name         = "FailedBuilds"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  dimensions          = { ProjectName = aws_codebuild_project.production.name }
  tags                = merge(local.common_tags, { Environment = "production" })
}

resource "aws_cloudwatch_dashboard" "uc11" {
  dashboard_name = "${var.project_name}-operations"
  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric", x = 0, y = 0, width = 12, height = 6,
        properties = {
          title  = "CodeBuild failed builds (5 minute sum)"
          region = var.aws_region
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/CodeBuild", "FailedBuilds", "ProjectName", aws_codebuild_project.staging.name, { label = "Staging failures" }],
            ["AWS/CodeBuild", "FailedBuilds", "ProjectName", aws_codebuild_project.production.name, { label = "Production failures" }]
          ]
        }
      },
      {
        type = "metric", x = 0, y = 6, width = 12, height = 6,
        properties = {
          title  = "CodeBuild successful builds (5 minute sum)"
          region = var.aws_region
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/CodeBuild", "SucceededBuilds", "ProjectName", aws_codebuild_project.staging.name, { label = "Staging successes" }],
            ["AWS/CodeBuild", "SucceededBuilds", "ProjectName", aws_codebuild_project.production.name, { label = "Production successes" }]
          ]
        }
      }
    ]
  })
}
