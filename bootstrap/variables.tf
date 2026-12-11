variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "project" {
  type    = string
  default = "tf-lambda"
}

variable "iam_prefix" {
  type    = string
  default = "student-"
}

variable "github_repo" {
  description = "owner/repo allowed to assume the pipeline roles."
  type        = string
  default     = "Alejoles/commit-lab-terraform"
}

variable "state_bucket" {
  type    = string
  default = "tf-lambda-tfstate"
}

variable "lambda_role_name" {
  description = "Existing Lambda execution role provided by the lab account."
  type        = string
  default     = "studentLambdaExecutionRole"
}
