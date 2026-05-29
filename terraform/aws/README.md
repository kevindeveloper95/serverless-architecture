# 🏗 Ritual Roast — Infraestructura Terraform (AWS Serverless)

[![Terraform](https://img.shields.io/badge/Terraform-≥1.5-844FBA?style=flat-square&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS Provider](https://img.shields.io/badge/AWS_Provider-~>5.0-FF9900?style=flat-square&logo=amazonaws&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![Region](https://img.shields.io/badge/Region-us--east--1-232F3E?style=flat-square&logo=amazonaws&logoColor=white)](https://aws.amazon.com/about-aws/global-infrastructure/regions_az/)

Infraestructura como código para desplegar la variante **serverless** de Ritual Roast en AWS.

📐 Diagrama de arquitectura: [../../Diagram/serverless.png](../../Diagram/serverless.png)

---

## 📋 Tabla de contenidos

- [Visión general](#-visión-general)
- [Módulos](#-módulos)
- [Estructura de archivos](#-estructura-de-archivos)
- [Variables](#-variables)
- [Outputs](#-outputs)
- [Despliegue](#-despliegue)
- [Frontend y CloudFront](#-frontend-y-cloudfront)
- [Backend y API](#-backend-y-api)
- [Tags comunes](#-tags-comunes)
- [Backend remoto (opcional)](#-backend-remoto-opcional)
- [Troubleshooting](#-troubleshooting)

---

## 🎯 Visión general

Este stack crea **31+ recursos** organizados en módulos reutilizables:

```
┌─────────────────────────────────────────────────────────────┐
│  🌐 CloudFront  ──OAC──▶  🪣 S3 (frontend privado)        │
│                                                             │
│  🌍 Usuario  ──▶  🔌 API Gateway  ──▶  ⚡ Lambda           │
│                              │              │               │
│                              │              ▼               │
│                              │         🗄 DynamoDB          │
│                              │              ▲               │
│                              └──────── 🔐 IAM Role          │
└─────────────────────────────────────────────────────────────┘
```

| Módulo | Icono | Responsabilidad |
|--------|-------|-----------------|
| `lambda_iam_role` | 🔐 | Rol IAM para Lambdas |
| `dynamodb_recipes` | 🗄 | Tabla `recipes` |
| `lambda_addrecipe` | ⚡ | Lambda POST |
| `lambda_getrecipe` | ⚡ | Lambda GET |
| `api_gateway_rest` | 🔌 | REST API + stage `prod` |
| `s3_bucket` | 🪣 | Bucket frontend cifrado |
| `cloudfront_s3` | 🌐 | CDN + upload + invalidación |

---

## 🧩 Módulos

### 🔐 `modules/lambda_iam_role`

| Recurso | Descripción |
|---------|-------------|
| `aws_iam_role` | Rol `{project}-{env}-lambda` |
| Policy attachments | `AWSLambdaBasicExecutionRole`, `AmazonDynamoDBFullAccess` |

**Trust policy:** servicio `lambda.amazonaws.com`.

---

### 🗄 `modules/dynamodb_recipes`

| Atributo | Valor |
|----------|-------|
| Nombre | `recipes` |
| Partition key | `id` (String) |
| Billing | `PAY_PER_REQUEST` |

---

### ⚡ `modules/lambda_function`

Empaqueta un `.py` en ZIP y despliega la función.

| Función | Handler | Origen |
|---------|---------|--------|
| `addrecipe` | `AddRecipe.lambda_handler` | `RitualRoast-Version3/lambda_functions/AddRecipe.py` |
| `getrecipe` | `GetRecipe.lambda_handler` | `RitualRoast-Version3/lambda_functions/GetRecipe.py` |

| Parámetro | Valor |
|-----------|-------|
| Runtime | `python3.13` |
| Arquitectura | `x86_64` |

---

### 🔌 `modules/api_gateway_rest`

| Elemento | Detalle |
|----------|---------|
| API | `{project_name}-api` |
| Endpoint | `EDGE` |
| Ruta | `/recipes` |
| Stage | `prod` |
| Integraciones | `AWS_PROXY` → Lambdas |
| CORS | Método `OPTIONS` con headers `Access-Control-Allow-*` |

---

### 🪣 `modules/s3_bucket`

| Característica | Estado |
|----------------|--------|
| Nombre | `{project}-{env}-web-{account_id}` |
| Acceso público | ❌ Bloqueado |
| Cifrado | AES256 (SSE-S3) |

---

### 🌐 `modules/cloudfront_s3`

| Componente | Descripción |
|------------|-------------|
| `aws_cloudfront_origin_access_control` | OAC SigV4 hacia S3 |
| `aws_cloudfront_distribution` | HTTPS, IPv6, `index.html` por defecto |
| `aws_s3_bucket_policy` | Solo CloudFront puede leer objetos |
| `frontend_upload.tf` | Sube estáticos, imágenes y `config.api.js` |
| `null_resource` | Invalidación CloudFront vía AWS CLI |

**Archivos subidos a S3:**

| Tipo | Origen |
|------|--------|
| Estáticos | `index.html`, `recipe_api.js` |
| Config | `config.api.js` (generado con URL del API) |
| Imágenes | `images/**` (detectado con `fileset`) |

---

## 📂 Estructura de archivos

```
terraform/aws/
├── main.tf                 # Orquestación de módulos
├── variables.tf            # project_name, environment, aws_region
├── outputs.tf              # URLs, ARNs, nombres de recursos
├── providers.tf            # Provider AWS
├── versions.tf             # Terraform + providers requeridos
├── backend.tf              # Backend S3 (comentado, local por defecto)
├── terraform.tfvars        # Variables locales (gitignored)
├── env/
│   ├── dev.tfvars.example
│   └── prod.tfvars.example
└── modules/
    ├── lambda_iam_role/
    ├── dynamodb_recipes/
    ├── lambda_function/
    ├── api_gateway_rest/
    ├── s3_bucket/
    └── cloudfront_s3/
```

---

## ⚙️ Variables

| Variable | Tipo | Default | Descripción |
|----------|------|---------|-------------|
| `project_name` | `string` | — | Nombre del proyecto (tags y recursos) |
| `environment` | `string` | — | Entorno: `dev`, `staging`, `prod` |
| `aws_region` | `string` | `us-east-1` | Región de despliegue |

### Ejemplo `terraform.tfvars`

```hcl
project_name = "ritual-roast"
environment  = "dev"
aws_region   = "us-east-1"
```

Plantillas en `env/dev.tfvars.example` y `env/prod.tfvars.example`.

Aplicar con archivo explícito:

```bash
terraform plan -var-file=env/prod.tfvars
```

---

## 📤 Outputs

```bash
terraform output
```

| Output | Uso |
|--------|-----|
| `website_url` | Abrir el sitio en el navegador |
| `api_recipes_endpoint` | URL para `fetch()` del frontend |
| `cloudfront_domain_name` | DNS de CloudFront |
| `frontend_bucket_name` | Depuración S3 |
| `recipes_table_name` | Nombre tabla DynamoDB |
| `lambda_role_arn` | Auditoría IAM |

---

## 🚀 Despliegue

### 1️⃣ Inicializar

```bash
terraform init
```

Instala providers: `aws`, `archive`, `local`, `null`.

### 2️⃣ Planificar

```bash
terraform plan
```

### 3️⃣ Aplicar

```bash
terraform apply
```

### 4️⃣ Verificar

```bash
terraform output website_url
terraform output api_recipes_endpoint
```

---

## 🖥 Frontend y CloudFront

### Generación de `config.api.js`

Terraform escribe en `RitualRoast-Version3/config.api.js`:

```javascript
window.API_RECIPES_URL = "https://{api-id}.execute-api.us-east-1.amazonaws.com/prod/recipes";
```

Este archivo está en `.gitignore` — se regenera en cada apply.

### Invalidación de caché

Requiere **AWS CLI** autenticada. Al cambiar archivos del frontend, Terraform invalida rutas específicas:

```
/index.html /recipe_api.js /config.api.js /images/...
```

> En Windows se usan rutas explícitas (no `/*`) por compatibilidad con `cmd.exe`.

---

## 🔌 Backend y API

```
POST /recipes  →  addrecipe  →  DynamoDB PutItem
GET  /recipes  →  getrecipe   →  DynamoDB Scan
OPTIONS        →  Mock CORS preflight
```

Permisos Lambda: `aws_lambda_permission` permite invocación desde API Gateway.

---

## 🏷 Tags comunes

Todos los recursos reciben:

```hcl
Project     = var.project_name
Environment = var.environment
ManagedBy   = "terraform"
```

---

## ☁️ Backend remoto (opcional)

Por defecto el state vive en `terraform.tfstate` local. Para equipo o producción, descomenta `backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket         = "tu-bucket-terraform-state"
    key            = "ritual-roast/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```

Luego ejecuta `terraform init -migrate-state`.

---

## 🔧 Troubleshooting

| Error | Causa probable | Solución |
|-------|----------------|----------|
| Pide `project_name` / `environment` | Falta `terraform.tfvars` | Copia `env/dev.tfvars.example` → `terraform.tfvars` |
| `filemd5` inconsistent result en `config.api.js` | Archivo generado durante apply | Ya resuelto: S3 usa `content` en lugar de `filemd5` del disco |
| Invalidación CloudFront falla | AWS CLI no configurada o rutas inválidas | `aws configure` y verifica que la CLI funcione |
| `fileset`: no such directory `images` | Carpeta `images/` ausente | Crea `RitualRoast-Version3/images/` con los assets |
| Provider install failed | Espacio en disco | Libera espacio en `%TEMP%` y vuelve a `terraform init` |

---

## 🧹 Destruir infraestructura

```bash
terraform destroy
```

---

## 🔗 Enlaces

- [README principal del proyecto](../../README.md)
- [Diagrama serverless (PNG)](../../Diagram/serverless.png)
- [Diagrama editable (draw.io)](../../Diagram/serverless.drawio)
