pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Setup') {
            steps {
                sh 'python3 -m venv venv'
                sh 'venv/bin/pip install -r requirements.txt pytest'
            }
        }

        stage('Test') {
            steps {
                sh 'venv/bin/pytest'
            }
        }

        stage('Deploy') {
            steps {
                sh 'JENKINS_NODE_COOKIE=dontKillMe DATA_DIR=data nohup venv/bin/flask --app app run --port 5001 &'
            }
        }

        stage('Verify') {
            steps {
                sh 'sleep 5'
                sh 'curl http://localhost:5001'
                sh 'echo $BUILD_NUMBER > version.txt'
                archiveArtifacts 'version.txt'
            }
        }
    }
}
