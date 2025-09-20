output "api_gateway_url" {
  description = "API Gateway URL"
  value       = aws_apigatewayv2_api.tts_api.api_endpoint
}

output "frontend_bucket_name" {
  description = "Frontend S3 bucket name"
  value       = aws_s3_bucket.frontend.id
}

output "frontend_website_url" {
  description = "Frontend website URL"
  value       = aws_s3_bucket_website_configuration.frontend.website_endpoint
}

output "audio_bucket_name" {
  description = "Audio S3 bucket name"
  value       = aws_s3_bucket.audio.id
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = aws_lambda_function.tts_processor.function_name
}