# Estado local por defecto. Para equipo/producción, descomenta S3 + DynamoDB:

# terraform {
#   backend "s3" {
#     bucket         = "tu-bucket-terraform-state"
#     key            = "ritual-roast/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"
#   }
# }
