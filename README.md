# tf-lambda

API serverless en AWS desplegada con Terraform: una función Lambda en Go detrás de una API HTTP de API Gateway.

## Qué hace

URL pública: https://yjym9e1eqh.execute-api.eu-west-1.amazonaws.com/

Repositorio: https://github.com/Alejoles/commit-lab-terraform

| Ruta | Respuesta |
| --- | --- |
| `GET /hello` | `200` `{"message":"hola mundo"}` |
| `GET /health` | `200` `{"status":"ok"}` |
| Cualquier otra | `404` (lo devuelve API Gateway) |

Todas las respuestas son JSON con `Content-Type: application/json`.

## Arquitectura

```
Cliente --HTTPS--> API Gateway (HTTP API) --proxy--> Lambda (Go, arm64)
```

- Región: `eu-west-1`. Todos los recursos llevan el tag `Project = tf-lambda`.
- La Lambda usa el runtime `provided.al2023` y un rol de ejecución ya existente en la cuenta.
- El estado de Terraform se guarda en S3 con bloqueo nativo (`use_lockfile`).

## Estructura

| Ruta | Contenido |
| --- | --- |
| `lambda/` | Código Go, tests y `build.sh` |
| `infra/` | Terraform de la aplicación (Lambda, API, rutas, permiso de invocación) |
| `bootstrap/` | Terraform de los roles IAM que usa el pipeline (OIDC con GitHub) |
| `.github/workflows/terraform.yml` | Pipeline de GitHub Actions |

## Requisitos

- Terraform `>= 1.10` y Go (versión de `lambda/go.mod`).
- Credenciales de AWS con acceso al bucket de estado `tf-lambda-tfstate` y permisos sobre Lambda y API Gateway.
- El bucket de estado debe existir antes, con versionado y cifrado.

## Despliegue

```bash
./lambda/build.sh            # compila lambda/bootstrap
cd infra
export AWS_PROFILE=<perfil>
terraform init
terraform plan
terraform apply
terraform output api_url
```

## Prueba

```bash
curl -i https://yjym9e1eqh.execute-api.eu-west-1.amazonaws.com/hello
curl -i https://yjym9e1eqh.execute-api.eu-west-1.amazonaws.com/health
```

## Tests

```bash
cd lambda && go test ./...
```

## Pipeline

El workflow `terraform.yml` hace lo siguiente:

- **Siempre:** `go vet`, tests y compilación de la Lambda.
- **Pull request a `main`:** `fmt`, `validate` y `plan` con un rol de solo lectura.
- **Push a `main`:** `apply`, únicamente desde esa rama.

Los pasos de `plan` y `apply` usan OIDC y se activan al definir las variables del repositorio `AWS_REGION`, `AWS_PLAN_ROLE_ARN` y `AWS_APPLY_ROLE_ARN` (los roles salen de `bootstrap/`).

## Limpieza

```bash
cd infra
terraform destroy
```
