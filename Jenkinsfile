pipeline {
  agent any
  triggers { pollSCM('H/2 * * * *') }
  environment {
    NODO = 'floci-aws-eks-dev-cluster'
    IMAGEN = "mi-api:jenkins-${env.BUILD_NUMBER}"
  }
  stages {
    stage('Construir') {
      steps { sh 'docker build --provenance=false -t $IMAGEN .' }
    }
    stage('Probar') {
      steps { sh 'docker run --rm $IMAGEN node --check server.js' }
    }
    stage('Importar') {
      steps {
        sh 'docker save $IMAGEN -o imagen.tar'
        sh 'docker cp imagen.tar $NODO:/tmp/imagen.tar'
        sh 'docker exec $NODO ctr -n k8s.io images import /tmp/imagen.tar'
      }
    }
    stage('Desplegar') {
      steps {
        sh 'docker exec $NODO kubectl set image deployment/mi-api mi-api=$IMAGEN'
        sh 'docker exec $NODO kubectl rollout status deployment/mi-api --timeout=90s'
      }
      post {
        failure { sh 'docker exec $NODO kubectl rollout undo deployment/mi-api' }
      }
    }
  }
}
