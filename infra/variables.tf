variable "aws_region" {
  description = "AWS region for all POC resources (MUST match the CodeConnections connection's region)"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "poc-pipeline"
}

variable "container_port" {
  description = "Port the app listens on (matches Dockerfile CMD)"
  type        = number
  default     = 8080
}

variable "github_owner" {
  description = "GitHub org/user that owns the POC repo (for OIDC trust + CodeBuild source)"
  type        = string
}

variable "github_repo" {
  description = "GitHub repo name of the POC (for OIDC trust + CodeBuild source)"
  type        = string
}

variable "github_connection_arn" {
  description = <<-EOT
    ARN of a CodeConnections (CodeStar) connection to GitHub, used by the
    CodeBuild self-hosted runner project. Create it once in the AWS console
    (Developer Tools -> Connections) and authorize it against your GitHub org,
    then paste the ARN here. Leave empty to skip creating the runner project
    (e.g. if you register the runner another way).
  EOT
  type        = string
  default     = ""
}
