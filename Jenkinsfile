pipeline {
    agent any // This means the pipeline can run on any available Jenkins agent/node
    
    tools {
        // Tells Jenkins to use the Maven tool configured with the name 'Maven-Latest'
        maven 'Maven-Latest'
    }

    stages {
        // Stage 1: Get the source code
        stage('Git Checkout') {
            steps {
                echo "Cloning the repository..."
                // This command checks out your code from GitHub
                git branch: 'main', url: 'https://github.com/YoussefBenGhorbel/taskmaster-api.git'
            }
        }

        // Stage 2: Build the application and run tests
        stage('Build & Unit Test') {
            steps {
                echo "Building the application with Maven..."
                // 'sh' executes a shell command. 'mvn install' compiles and runs tests.
                sh 'mvn clean install'
            }
        }
    }
}