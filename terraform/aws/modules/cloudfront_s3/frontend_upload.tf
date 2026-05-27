variable "frontend_dir" {
  description = "Ruta local del sitio (RitualRoast-Version3)."
  type        = string
}

variable "api_recipes_endpoint" {
  description = "URL del endpoint API Gateway /recipes para config.api.js."
  type        = string
}

moved {
  from = aws_s3_object.frontend["index.html"]
  to   = aws_s3_object.frontend_static["index.html"]
}

moved {
  from = aws_s3_object.frontend["recipe_api.js"]
  to   = aws_s3_object.frontend_static["recipe_api.js"]
}

locals {
  static_frontend_files = {
    "index.html"    = "text/html"
    "recipe_api.js" = "application/javascript"
  }
  image_files = fileset("${var.frontend_dir}/images", "**")
  image_mime_types = {
    jpg  = "image/jpeg"
    jpeg = "image/jpeg"
    png  = "image/png"
    gif  = "image/gif"
    webp = "image/webp"
    svg  = "image/svg+xml"
  }
  invalidation_paths = concat(
    keys(local.static_frontend_files),
    ["config.api.js"],
    [for path in local.image_files : "images/${path}"]
  )
}

resource "local_file" "api_config" {
  content  = <<-EOT
    window.API_RECIPES_URL = "${var.api_recipes_endpoint}";
  EOT
  filename = "${var.frontend_dir}/config.api.js"
}

resource "aws_s3_object" "frontend_static" {
  for_each = local.static_frontend_files

  bucket       = var.bucket_id
  key          = each.key
  source       = "${var.frontend_dir}/${each.key}"
  content_type = each.value
  etag         = filemd5("${var.frontend_dir}/${each.key}")
}

resource "aws_s3_object" "frontend_images" {
  for_each = local.image_files

  bucket       = var.bucket_id
  key          = "images/${each.value}"
  source       = "${var.frontend_dir}/images/${each.value}"
  content_type = lookup(
    local.image_mime_types,
    lower(regex("^.+\\.([^.]+)$", each.value)[0]),
    "application/octet-stream"
  )
  etag = filemd5("${var.frontend_dir}/images/${each.value}")
}

resource "aws_s3_object" "frontend_config" {
  bucket       = var.bucket_id
  key          = "config.api.js"
  content      = local_file.api_config.content
  content_type = "application/javascript"
  etag         = md5(local_file.api_config.content)
}

resource "null_resource" "frontend_invalidation" {
  triggers = {
    frontend_etags = join(",", concat(
      [for obj in aws_s3_object.frontend_static : obj.etag],
      [aws_s3_object.frontend_config.etag],
      [for obj in aws_s3_object.frontend_images : obj.etag]
    ))
  }

  provisioner "local-exec" {
    command = "aws cloudfront create-invalidation --distribution-id ${aws_cloudfront_distribution.this.id} --paths ${join(" ", [for path in local.invalidation_paths : "/${path}"])}"
  }

  depends_on = [aws_s3_object.frontend_static, aws_s3_object.frontend_config, aws_s3_object.frontend_images]
}
