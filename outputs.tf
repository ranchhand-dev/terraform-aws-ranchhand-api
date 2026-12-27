output "api_endpoint" {
  description = "Base URL of the API."
  value       = aws_apigatewayv2_api.api.api_endpoint
}

output "access_log_group_name" {
  description = "Name of the API Gateway access log group."
  value       = aws_cloudwatch_log_group.api_gateway.name
}

output "cognito_user_pool_id" {
  description = "ID of the Cognito user pool, or null when Cognito is disabled."
  value       = one(aws_cognito_user_pool.api[*].id)
}

output "cognito_user_pool_arn" {
  description = "ARN of the Cognito user pool, or null when Cognito is disabled."
  value       = one(aws_cognito_user_pool.api[*].arn)
}

output "cognito_issuer" {
  description = "OIDC issuer URL of the user pool, or null when Cognito is disabled."
  value       = one([for p in aws_cognito_user_pool.api : "https://${p.endpoint}"])
}

output "cognito_app_client_id" {
  description = "ID of the public PKCE app client, or null when Cognito is disabled."
  value       = one(aws_cognito_user_pool_client.app[*].id)
}

output "cognito_domain" {
  description = "Hosted UI domain, or null when no domain prefix is set."
  value       = one(aws_cognito_user_pool_domain.api[*].domain)
}
