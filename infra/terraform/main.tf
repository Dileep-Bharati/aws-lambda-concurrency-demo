# 1. The IAM Role ( The Identity )
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# 2. Attach Policy ( Permission to write logs )
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# 3. Create the Zip File automatically
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../../src/lambda_function.py" 
  output_path = "${path.module}/lambda_function.zip"
}

# 4. The Lambda Function Resource
resource "aws_lambda_function" "my_lambda" {
  function_name = "concurrency-demo-terraform"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.9"

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  # CRITICAL: Reserved Concurrency (The project goal)
 # reserved_concurrent_executions = 10
  publish = true
}

# 5. Output the Function Name
output "lambda_name" {
  value = aws_lambda_function.my_lambda.function_name
}
# 6. Create the Alias (The "Pointer")
resource "aws_lambda_alias" "prod_alias" {
  name             = "PROD"
  description      = "Production environment pointing to latest version"
  function_name    = aws_lambda_function.my_lambda.function_name
  function_version = aws_lambda_function.my_lambda.version
}
