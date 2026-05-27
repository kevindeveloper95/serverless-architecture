output "account_id" {
  description = "ID de la cuenta AWS actual."
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "Región AWS configurada."
  value       = data.aws_region.current.name
}

output "environment" {
  description = "Entorno de despliegue."
  value       = var.environment
}

output "lambda_role_arn" {
  description = "ARN del rol IAM para funciones Lambda."
  value       = module.lambda_iam_role.role_arn
}

output "lambda_role_name" {
  description = "Nombre del rol IAM para funciones Lambda."
  value       = module.lambda_iam_role.role_name
}

output "recipes_table_name" {
  description = "Nombre de la tabla DynamoDB recipes."
  value       = module.dynamodb_recipes.table_name
}

output "recipes_table_arn" {
  description = "ARN de la tabla DynamoDB recipes."
  value       = module.dynamodb_recipes.table_arn
}

output "addrecipe_lambda_arn" {
  description = "ARN de la función Lambda addrecipe."
  value       = module.lambda_addrecipe.function_arn
}

output "getrecipe_lambda_arn" {
  description = "ARN de la función Lambda getrecipe."
  value       = module.lambda_getrecipe.function_arn
}

output "api_invoke_url" {
  description = "URL base de la API REST (stage prod)."
  value       = module.api_gateway.invoke_url
}

output "api_recipes_endpoint" {
  description = "URL del endpoint /recipes (POST addrecipe, GET getrecipe)."
  value       = module.api_gateway.recipes_endpoint
}

output "frontend_bucket_name" {
  description = "Nombre del bucket S3 del frontend (acceso público bloqueado)."
  value       = module.s3_frontend.bucket_name
}

output "frontend_bucket_arn" {
  description = "ARN del bucket S3 del frontend."
  value       = module.s3_frontend.bucket_arn
}

output "cloudfront_domain_name" {
  description = "Dominio de la distribución CloudFront."
  value       = module.cloudfront_frontend.domain_name
}

output "website_url" {
  description = "URL HTTPS del sitio (CloudFront)."
  value       = module.cloudfront_frontend.website_url
}
