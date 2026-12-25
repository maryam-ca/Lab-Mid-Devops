pipeline {
  agent any
  triggers { githubPush() }
  options { disableConcurrentBuilds() }

  environment {
    IMAGE_TAG    = "${BUILD_NUMBER}"
    IMAGE        = "submission-portal:${BUILD_NUMBER}"
    DOCKER_TEST  = "portal-docker-test-${BUILD_NUMBER}"
    COMPOSE_TEST = "portal-compose-test-${BUILD_NUMBER}"
  }

  stages {
    stage('Docker Check') {
      steps {
        sh 'docker version'
        sh 'docker compose version'
      }
    }

    stage('Build') {
      steps {
        sh 'rm -rf results && mkdir -p results'
        sh 'docker build -t $IMAGE .'
      }
    }

    stage('Test with Docker') {
      steps {
        sh 'docker run --name $DOCKER_TEST $IMAGE npm run test:ci'
      }
      post {
        always {
          sh 'docker cp $DOCKER_TEST:/tmp/results.xml results/docker.xml || true'
        }
      }
    }

    stage('Test with Compose') {
      steps {
        sh 'docker compose run -T --name $COMPOSE_TEST test npm run test:ci'
      }
      post {
        always {
          sh 'docker cp $COMPOSE_TEST:/tmp/results.xml results/compose.xml || true'
        }
      }
    }

    stage('Deploy') {
      steps {
        sh 'docker compose up -d --no-build portal'
      }
    }

    stage('Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) {
          sh '''
            set +x
            echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
            docker tag "$IMAGE" "$DH_USER/submission-portal:$GIT_COMMIT"
            docker push "$DH_USER/submission-portal:$GIT_COMMIT"
          '''
        }
      }
      post {
        always {
          sh 'docker logout || true'
        }
      }
    }

    stage('Health Check') {
      steps {
        sh 'docker compose up -d --no-build --wait --wait-timeout 90 portal'
        sh 'curl --fail --silent --show-error --retry 5 --retry-connrefused http://host.docker.internal:3000/api/submissions'
      }
    }
  }

  post {
    always {
      junit testResults: 'results/*.xml', allowEmptyResults: true
      sh 'docker rm -f $DOCKER_TEST $COMPOSE_TEST || true'
    }
  }
}