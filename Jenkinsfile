pipeline {
  agent any
  triggers { githubPush() }
  stages {
    stage('Docker Check') {
      steps {
        sh 'docker version'
        sh 'docker compose version'
      }
    }
  }
}