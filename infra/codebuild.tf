# Self-hosted GitHub Actions runner backed by AWS CodeBuild.
# The workflows target it via:  runs-on: codebuild-${project_name}-runner-${{ github.run_id }}-${{ github.run_attempt }}
#
# Requires a CodeConnections (CodeStar) connection to GitHub — pass its ARN via
# var.github_connection_arn. If left empty, this project is not created and you
# must register a runner some other way.

resource "aws_codebuild_project" "runner" {
  count = var.github_connection_arn == "" ? 0 : 1

  name         = "${var.project_name}-runner"
  service_role = aws_iam_role.codebuild.arn

  source {
    type     = "GITHUB"
    location = "https://github.com/${var.github_owner}/${var.github_repo}.git"

    # Authenticate to GitHub using the CodeConnections connection.
    auth {
      type     = "CODECONNECTIONS"
      resource = var.github_connection_arn
    }
  }

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type    = "BUILD_GENERAL1_MEDIUM"
    image           = "aws/codebuild/standard:7.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true # required for docker build
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.app.name
    }
  }
}

# Webhook that starts an ephemeral runner whenever a workflow job is queued.
resource "aws_codebuild_webhook" "runner" {
  count = var.github_connection_arn == "" ? 0 : 1

  project_name = aws_codebuild_project.runner[0].name
  build_type   = "BUILD"

  filter_group {
    filter {
      type    = "EVENT"
      pattern = "WORKFLOW_JOB_QUEUED"
    }
  }
}
