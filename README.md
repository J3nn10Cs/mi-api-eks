# mi-api

API mínima en Node.js para practicar en local el ciclo de despliegue: Docker, Kubernetes, CI/CD con Jenkins y Terraform contra un emulador de AWS (Floci).

## Qué incluye

- **API HTTP** (`server.js`), sin dependencias externas.
- **Imagen de contenedor** (`Dockerfile`) basada en `node:22-alpine`.
- **Pipeline de CI/CD** (`Jenkinsfile`).
- **Script de despliegue manual** (`deploy.ps1`) con rollback automático.
- **Repositorio ECR** definido con Terraform (`terraform/main.tf`).

## Flujo

![Diagrama de la arquitectura de mi-api: CI/CD con Jenkins y despliegue en EKS emulado con Floci](docs/modelado_api.jpeg)

```
git push -> GitHub -> Jenkins -> Docker -> Kubernetes (EKS emulado)
```

## La API

Escucha en el puerto `3000` y responde lo mismo a cualquier ruta y método:

```json
{ "mensaje": "<mensaje de server.js>", "pod": "<hostname>" }
```

El campo `pod` indica qué réplica atendió la petición. Cada petición se registra en la consola.

Para probarla en el clúster:

```powershell
kubectl port-forward service/mi-api 8081:80
```

## Requisitos

- Docker y PowerShell
- `kubectl` y AWS CLI
- Floci en ejecución (`localhost:4566`) con el clúster `dev-cluster`
- Contenedor del nodo: `floci-aws-eks-dev-cluster`
- Deployment y Service `mi-api` creados en el clúster:

```powershell
kubectl create deployment mi-api --image=mi-api:1.0 --replicas=3
kubectl expose deployment mi-api --port=80 --target-port=3000
```

La imagen `mi-api:1.0` debe haberse construido e importado antes en el nodo.

## CI/CD con Jenkins

Jenkins corre en Docker (`localhost:8080`) con acceso al socket de Docker. Revisa el repositorio cada 2 minutos aproximadamente (`pollSCM`).

| Etapa | Qué hace |
|---|---|
| Checkout SCM | Descarga el código de GitHub |
| Construir | Crea la imagen `mi-api:jenkins-<número>` |
| Probar | Revisa la sintaxis con `node --check` |
| Importar | Carga la imagen en el nodo del clúster |
| Desplegar | Actualiza el Deployment; si falla, ejecuta `rollout undo` |

El token de GitHub se guarda en las credenciales de Jenkins, nunca en el repositorio. Dar a Jenkins el socket de Docker le otorga control total sobre Docker: usar solo en local.

## Despliegue manual

```powershell
.\deploy.ps1 -version <version>
```

## Terraform

Crea el repositorio ECR `mi-api` en el emulador.

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

Las credenciales `test` / `test` son ficticias

## Limitaciones y siguientes pasos

- El ECR aún no se usa: la imagen se importa directamente en el nodo.
- Faltan los manifiestos YAML del Deployment y el Service.
- Solo se comprueba la sintaxis; no hay pruebas funcionales.
- Faltan readiness y liveness probes.
- El Dockerfile de Jenkins no está incluido en este repositorio.