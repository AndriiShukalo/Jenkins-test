pipelineJob('deploy-app') {
    triggers {
        scm('H/10 * * * *')
    }

    definition {
        cpsScm {
            scm {
                git {
                    remote {
                        url('https://github.com/devops-team02/the-great-books.git')
                    }
                    branch('*/main')
                }
            }

            scriptPath('infrastructure/Jenkinsfile')
        }
    }
}