variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "project" {
  description = "Name prefix and value of the Project tag."
  type        = string
  default     = "tf-lambda"
}

variable "lambda_role_name" {
  description = "Existing execution role provided by the lab account."
  type        = string
  default     = "studentLambdaExecutionRole"
}
