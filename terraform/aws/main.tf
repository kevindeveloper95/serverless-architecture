locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

module "lambda_iam_role" {
  source = "./modules/lambda_iam_role"

  project_name = var.project_name
  environment  = var.environment
  tags         = local.common_tags
}

module "dynamodb_recipes" {
  source = "./modules/dynamodb_recipes"

  table_name = "recipes"
  hash_key   = "id"
  tags       = local.common_tags
}

module "lambda_addrecipe" {
  source = "./modules/lambda_function"

  function_name = "addrecipe"
  handler       = "AddRecipe.lambda_handler"
  source_file   = "${path.root}/../../RitualRoast-Version3/lambda_functions/AddRecipe.py"
  role_arn      = module.lambda_iam_role.role_arn
  runtime       = "python3.13"
  architectures = ["x86_64"]
  tags          = local.common_tags
}

module "lambda_getrecipe" {
  source = "./modules/lambda_function"

  function_name = "getrecipe"
  handler       = "GetRecipe.lambda_handler"
  source_file   = "${path.root}/../../RitualRoast-Version3/lambda_functions/GetRecipe.py"
  role_arn      = module.lambda_iam_role.role_arn
  runtime       = "python3.13"
  architectures = ["x86_64"]
  tags          = local.common_tags
}

module "api_gateway" {
  source = "./modules/api_gateway_rest"

  api_name                = "${var.project_name}-api"
  stage_name              = "prod"
  addrecipe_invoke_arn    = module.lambda_addrecipe.invoke_arn
  getrecipe_invoke_arn    = module.lambda_getrecipe.invoke_arn
  addrecipe_function_name = module.lambda_addrecipe.function_name
  getrecipe_function_name = module.lambda_getrecipe.function_name
  tags                    = local.common_tags
}

module "s3_frontend" {
  source = "./modules/s3_bucket"

  bucket_name = "${var.project_name}-${var.environment}-web-${data.aws_caller_identity.current.account_id}"
  tags        = local.common_tags
}

module "cloudfront_frontend" {
  source = "./modules/cloudfront_s3"

  bucket_id                   = module.s3_frontend.bucket_id
  bucket_arn                  = module.s3_frontend.bucket_arn
  bucket_regional_domain_name = module.s3_frontend.bucket_regional_domain_name
  comment                     = "${var.project_name} ${var.environment} website"
  frontend_dir                = "${path.root}/../../RitualRoast-Version3"
  api_recipes_endpoint        = module.api_gateway.recipes_endpoint
  tags                        = local.common_tags
}
