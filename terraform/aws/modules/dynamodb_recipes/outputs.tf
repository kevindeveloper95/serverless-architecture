output "table_name" {
  description = "Nombre de la tabla DynamoDB recipes."
  value       = aws_dynamodb_table.recipes.name
}

output "table_arn" {
  description = "ARN de la tabla DynamoDB recipes."
  value       = aws_dynamodb_table.recipes.arn
}

output "table_id" {
  description = "ID de la tabla DynamoDB recipes."
  value       = aws_dynamodb_table.recipes.id
}
