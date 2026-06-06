output "aws_region" {
  value = var.aws_region
}

output "ecr_repository_url" {
  description = "Push images here"
  value       = aws_ecr_repository.app.repository_url
}

output "ecr_repository_name" {
  value = aws_ecr_repository.app.name
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  value = aws_ecs_service.app.name
}

output "task_def_family" {
  value = aws_ecs_task_definition.app.family
}

output "gha_deploy_role_arn" {
  description = "Set this as AWS_DEPLOY_ROLE_ARN secret/var in the GitHub repo"
  value       = aws_iam_role.gha_deploy.arn
}

output "codebuild_runner_label" {
  description = "runs-on label for the workflows (if CodeBuild runner was created)"
  value       = var.github_connection_arn == "" ? "(not created — github_connection_arn empty)" : "codebuild-${aws_codebuild_project.runner[0].name}-$${{ github.run_id }}-$${{ github.run_attempt }}"
}

output "alb_url" {
  description = "App URL once a deploy succeeds"
  value       = "http://${aws_lb.app.dns_name}"
}
