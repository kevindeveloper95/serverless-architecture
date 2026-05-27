output "api_id" {
  description = "ID de la API REST."
  value       = aws_api_gateway_rest_api.this.id
}

output "api_arn" {
  description = "ARN de la API REST."
  value       = aws_api_gateway_rest_api.this.arn
}

output "stage_name" {
  description = "Nombre del stage desplegado."
  value       = aws_api_gateway_stage.prod.stage_name
}

output "invoke_url" {
  description = "URL base para invocar la API en el stage prod."
  value       = aws_api_gateway_stage.prod.invoke_url
}

output "recipes_endpoint" {
  description = "URL del recurso /recipes (POST y GET)."
  value       = "${aws_api_gateway_stage.prod.invoke_url}/${var.resource_path}"
}
