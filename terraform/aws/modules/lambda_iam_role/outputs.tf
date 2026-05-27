output "role_arn" {
  description = "ARN del rol IAM para Lambda."
  value       = aws_iam_role.lambda.arn
}

output "role_name" {
  description = "Nombre del rol IAM para Lambda."
  value       = aws_iam_role.lambda.name
}
