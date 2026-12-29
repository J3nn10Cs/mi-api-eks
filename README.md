# mi-api

API mínima en Node.js para practicar el ciclo completo de despliegue en local: empaquetar con Docker, desplegar en Kubernetes y crear infraestructura con Terraform contra un emulador de AWS.

## Qué se ha hecho

- **API HTTP** (`server.js`), sin dependencias externas.
- **Imagen de contenedor** (`Dockerfile`) basada en `node:22-alpine`.
- **Script de despliegue** (`deploy.ps1`) con versionado de imagen y rollback automático.
- **Repositorio ECR** definido con Terraform (`terraform/main.tf`) sobre un AWS emulado en `localhost:4566`.

## La API

Escucha en el puerto `3000` y responde lo mismo a cualquier ruta y método:

```json
{ "mensaje": "Hola desde la version 4", "pod": "<hostname>" }
```

El campo `pod` muestra qué instancia atendió la petición, útil para ver el reparto de tráfico cuando hay varias réplicas. Cada petición se registra en la consola con fecha, método y URL.

Para ejecutarla sin contenedor:

```powershell
node server.js
```

## Despliegue

### Requisitos

- PowerShell
- Docker
- `kubectl` apuntando al clúster local
- Un contenedor en ejecución cuyo nombre contenga `floci-aws-eks-dev-cluste` (el nodo del clúster)
- Un Deployment llamado `mi-api`, con un contenedor también llamado `mi-api`, ya creado en el clúster

### Uso

```powershell
.\deploy.ps1 -version <version>
```

### Qué hace el script

1. Localiza el contenedor del nodo del clúster.
2. Construye la imagen `mi-api:<version>`.
3. La guarda en `mi-api.tar` y la copia al nodo.
4. La importa en containerd (`ctr -n k8s.io images import`), sin pasar por un registro.
5. Actualiza la imagen del Deployment.
6. Espera el rollout hasta 90 segundos. Si falla, ejecuta `kubectl rollout undo` y termina con error.

## Infraestructura con Terraform

Crea el repositorio ECR `mi-api` en la región `us-east-1` y devuelve su URL en la salida `url_repositorio`. Necesita el emulador de AWS escuchando en `localhost:4566`.

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

Las credenciales `test` / `test` de `main.tf` son valores ficticios para el emulador. Con una cuenta real de AWS no deben escribirse en el código.

## Limitaciones actuales y siguientes pasos

- El script de despliegue **no usa el repositorio ECR**: importa la imagen directamente en el nodo.
- Los manifiestos de Kubernetes (Deployment y Service) no están en esta carpeta, así que el entorno no se puede recrear solo con estos archivos.
- No hay pruebas automatizadas.
- La carpeta no es un repositorio Git. Al crearlo, conviene excluir `mi-api.tar`, `terraform/.terraform/` y `terraform/terraform.tfstate`.
