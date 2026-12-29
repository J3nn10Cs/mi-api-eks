param([Parameter(Mandatory)][string]$version)
$imagen = "mi-api:$version"

function Revisar($paso) {
  if ($LASTEXITCODE -ne 0) { throw "Fallo: $paso" }
}

$nodo = docker ps --format "{{.Names}} {{.Image}}" |
  Where-Object { $_ -match "floci-aws-eks-dev-cluste" } |
  ForEach-Object { ($_ -split " ")[0] } |
  Select-Object -First 1
if (-not $nodo) { throw "No encontre el contenedor floci-aws-eks-dev-cluste" }

docker build --provenance=false -t $imagen .;  Revisar "construir"
docker save $imagen -o mi-api.tar;             Revisar "guardar"
docker cp mi-api.tar "${nodo}:/tmp/mi-api.tar"; Revisar "copiar"
docker exec $nodo ctr -n k8s.io images import /tmp/mi-api.tar; Revisar "importar"

kubectl set image deployment/mi-api "mi-api=$imagen"; Revisar "actualizar"
kubectl rollout status deployment/mi-api --timeout=90s
if ($LASTEXITCODE -ne 0) {
  kubectl rollout undo deployment/mi-api
  throw "La version $version fallo y se revirtio"
}
Write-Host "Desplegada la version $version"