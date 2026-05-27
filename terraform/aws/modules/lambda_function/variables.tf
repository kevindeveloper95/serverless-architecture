variable "function_name" {
  description = "Nombre de la función Lambda."
  type        = string
}

variable "handler" {
  description = "Handler en formato archivo.función (ej. AddRecipe.lambda_handler)."
  type        = string
}

variable "source_file" {
  description = "Ruta al archivo .py que se empaquetará en el zip de despliegue."
  type        = string
}

variable "role_arn" {
  description = "ARN del rol IAM de ejecución."
  type        = string
}

variable "runtime" {
  description = "Runtime de Lambda."
  type        = string
  default     = "python3.13"
}

variable "architectures" {
  description = "Arquitectura de la función Lambda."
  type        = list(string)
  default     = ["x86_64"]
}

variable "timeout" {
  description = "Timeout en segundos."
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Memoria en MB."
  type        = number
  default     = 128
}

variable "tags" {
  description = "Tags comunes aplicados a la función."
  type        = map(string)
  default     = {}
}
