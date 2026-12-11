# The binary `bootstrap` is built before Terraform runs (see lambda/build.sh
# and the workflow). Terraform only zips it.
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "${path.module}/../lambda/bootstrap"
  output_path = "${path.module}/build/lambda.zip"
}

# Execution role: what the Lambda is allowed to do. The lab account forbids
# creating IAM roles for the Lambda, so we reuse the one provided (see
# docs/notas-decisiones.md).
data "aws_iam_role" "lambda_exec" {
  name = var.lambda_role_name
}

resource "aws_lambda_function" "api" {
  function_name    = "${var.project}-api"
  role             = data.aws_iam_role.lambda_exec.arn
  runtime          = "provided.al2023"
  handler          = "bootstrap"
  architectures    = ["arm64"]
  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256
}

# HTTP API: the simplest API Gateway type for a Lambda proxy.
resource "aws_apigatewayv2_api" "http" {
  name          = "${var.project}-http"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "lambda" {
  api_id                 = aws_apigatewayv2_api.http.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.api.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "hello" {
  api_id    = aws_apigatewayv2_api.http.id
  route_key = "GET /hello"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_apigatewayv2_route" "health" {
  api_id    = aws_apigatewayv2_api.http.id
  route_key = "GET /health"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.http.id
  name        = "$default"
  auto_deploy = true
}

# Invocation permission: who may call the Lambda (API Gateway, this API only).
resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowHttpApiInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http.execution_arn}/*/*"
}
