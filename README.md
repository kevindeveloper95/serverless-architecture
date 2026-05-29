# ☕ Ritual Roast — Serverless Edition

[![AWS](https://img.shields.io/badge/AWS-Serverless-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com/serverless/)
[![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Python](https://img.shields.io/badge/Python-3.13-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)](LICENSE)

Aplicación web estática para **Ritual Roast** con backend **100 % serverless** en AWS. La infraestructura se despliega con **Terraform** y el frontend se sirve por **CloudFront** desde un bucket **S3** privado.

> Variante **serverless** del proyecto Ritual Roast. Otras arquitecturas (VPC/ECS, EC2, multi-cuenta) viven en repositorios hermanos con el mismo dominio de negocio.

---

## 📋 Tabla de contenidos

- [Arquitectura](#-arquitectura)
- [Flujo de la aplicación](#-flujo-de-la-aplicación)
- [Stack tecnológico](#-stack-tecnológico)
- [Estructura del repositorio](#-estructura-del-repositorio)
- [Requisitos previos](#-requisitos-previos)
- [Despliegue rápido](#-despliegue-rápido)
- [API REST](#-api-rest)
- [Outputs de Terraform](#-outputs-de-terraform)
- [Documentación de infraestructura](#-documentación-de-infraestructura)
- [Costos estimados](#-costos-estimados)
- [Limpieza](#-limpieza)

---

## 🏗 Arquitectura

![Diagrama de arquitectura serverless](./Diagram/serverless.png)

### Descripción del diagrama

| Capa | Servicio AWS | Función |
|------|--------------|---------|
| 🌐 **Edge** | **Amazon CloudFront** | CDN global. Termina HTTPS y entrega el sitio estático desde S3 mediante Origin Access Control (OAC). |
| 🪣 **Frontend** | **Amazon S3** | Bucket privado con `index.html`, assets JS, imágenes y `config.api.js`. Sin acceso público directo. |
| 🔌 **API** | **Amazon API Gateway (REST)** | Expone el recurso `/recipes` con métodos `GET`, `POST` y `OPTIONS` (CORS). Tipo de integración `AWS_PROXY` hacia Lambda. |
| ⚡ **Compute** | **AWS Lambda** | `addrecipe` persiste recetas; `getrecipe` las consulta. Runtime Python 3.13. |
| 🗄 **Datos** | **Amazon DynamoDB** | Tabla `recipes` (partition key `id`), modo **PAY_PER_REQUEST**. |
| 🔐 **Seguridad** | **AWS IAM** | Rol compartido para ambas Lambdas con permisos de ejecución básica y acceso a DynamoDB. |

### Regiones

| Componente | Ubicación |
|------------|-----------|
| CloudFront | Edge Locations (global) |
| S3, API Gateway, Lambda, DynamoDB, IAM | `us-east-1` (N. Virginia) |

---

## 🔄 Flujo de la aplicación

### 1. Usuario visita el sitio

```
Usuario → CloudFront (HTTPS) → S3 (objetos estáticos vía OAC)
```

El navegador carga `index.html`, `recipe_api.js` e imágenes. Terraform genera `config.api.js` con la URL del API Gateway en tiempo de despliegue.

### 2. Consultar recetas (GET)

```
Frontend → API Gateway GET /recipes → Lambda getrecipe → DynamoDB Scan → JSON
```

### 3. Registrar receta (POST)

```
Frontend → API Gateway POST /recipes → Lambda addrecipe → DynamoDB PutItem
```

Se genera un `id` UUID y se guardan nombre, email, ingredientes y descripción.

### 4. Actualización del frontend

Tras cada `terraform apply`, Terraform:

1. Sube archivos estáticos e imágenes a S3.
2. Regenera `config.api.js` con el endpoint de API Gateway.
3. Invalida la caché de CloudFront (requiere **AWS CLI** configurada).

---

## 🛠 Stack tecnológico

| Área | Tecnología |
|------|------------|
| Frontend | HTML, CSS, JavaScript vanilla |
| Backend | Python 3.13 (Lambda) |
| Base de datos | DynamoDB |
| Infraestructura | Terraform ≥ 1.5, AWS Provider ~> 5.0 |
| CDN / hosting estático | CloudFront + S3 |
| API | API Gateway REST (stage `prod`) |

---

## 📁 Estructura del repositorio

```
Ritual-Roast-V3/
├── Diagram/
│   ├── serverless.png          # Diagrama de arquitectura
│   └── serverless.drawio       # Fuente editable (draw.io)
├── RitualRoast-Version3/       # Frontend + código Lambda
│   ├── index.html
│   ├── recipe_api.js
│   ├── config.api.js           # Generado por Terraform (gitignored)
│   ├── images/                 # Assets estáticos
│   └── lambda_functions/
│       ├── AddRecipe.py
│       └── GetRecipe.py
├── terraform/aws/              # Infraestructura como código
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── env/
│   └── modules/
└── README.md
```

---

## ✅ Requisitos previos

| Herramienta | Versión mínima | Uso |
|-------------|----------------|-----|
| [Terraform](https://developer.hashicorp.com/terraform/downloads) | ≥ 1.5 | Despliegue de infraestructura |
| [AWS CLI](https://aws.amazon.com/cli/) | v2 | Credenciales e invalidación CloudFront |
| Cuenta AWS | — | Permisos para crear los recursos del diagrama |

Configura credenciales:

```bash
aws configure
```

---

## 🚀 Despliegue rápido

```bash
cd terraform/aws

# 1. Variables (copia y ajusta si hace falta)
cp env/dev.tfvars.example terraform.tfvars

# 2. Inicializar providers y módulos
terraform init

# 3. Revisar cambios
terraform plan

# 4. Aplicar infraestructura + subida de frontend
terraform apply
```

Tras el apply, anota los outputs:

```bash
terraform output website_url
terraform output api_recipes_endpoint
```

Abre `website_url` en el navegador para ver la aplicación en producción.

📖 Guía detallada de módulos, variables y troubleshooting: **[terraform/aws/README.md](./terraform/aws/README.md)**

---

## 📡 API REST

**Base:** output `api_recipes_endpoint`  
**Ruta:** `/recipes`

| Método | Lambda | Descripción |
|--------|--------|-------------|
| `GET` | `getrecipe` | Lista todas las recetas |
| `POST` | `addrecipe` | Crea una receta nueva |
| `OPTIONS` | — | Preflight CORS |

### Ejemplo POST

```bash
curl -X POST "$(terraform output -raw api_recipes_endpoint)" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Ana",
    "email": "ana@example.com",
    "recipe_name": "Cold Brew",
    "description_main": "Café frío infusionado 12h",
    "ingredients": "café molido, agua filtrada, hielo"
  }'
```

### Ejemplo GET

```bash
curl "$(terraform output -raw api_recipes_endpoint)"
```

---

## 📤 Outputs de Terraform

| Output | Descripción |
|--------|-------------|
| `website_url` | URL HTTPS del sitio (CloudFront) |
| `cloudfront_domain_name` | Dominio de la distribución |
| `api_recipes_endpoint` | URL completa de `/recipes` |
| `api_invoke_url` | URL base del stage `prod` |
| `frontend_bucket_name` | Bucket S3 del frontend |
| `recipes_table_name` | Tabla DynamoDB |
| `addrecipe_lambda_arn` | ARN Lambda POST |
| `getrecipe_lambda_arn` | ARN Lambda GET |

---

## 📚 Documentación de infraestructura

| Documento | Contenido |
|-----------|-----------|
| [terraform/aws/README.md](./terraform/aws/README.md) | Módulos Terraform, variables, outputs, estructura IaC |
| [Diagram/serverless.drawio](./Diagram/serverless.drawio) | Diagrama editable en draw.io |

---

## 💰 Costos estimados

Entorno **dev** con tráfico bajo (orientativo):

| Servicio | Costo aproximado |
|----------|------------------|
| Lambda | Gratis / centavos (free tier) |
| DynamoDB on-demand | Gratis / centavos |
| S3 + CloudFront | ~USD 1–5 / mes |
| API Gateway | ~USD 1–3 / mes |

> Usa [AWS Pricing Calculator](https://calculator.aws/) para estimaciones precisas según tu tráfico.

---

## 🧹 Limpieza

Para eliminar todos los recursos creados:

```bash
cd terraform/aws
terraform destroy
```

⚠️ Esto borra la tabla DynamoDB y su contenido, las Lambdas, API Gateway, bucket S3 y la distribución CloudFront.

---

## 👤 Autor

**Kevin** — Cloud / Backend Engineer

---

## 📄 Licencia

Este proyecto se distribuye bajo licencia MIT. Ver archivo `LICENSE` para más detalles.
