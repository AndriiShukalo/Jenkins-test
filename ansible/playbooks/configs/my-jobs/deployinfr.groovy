pipelineJob('deploy-infrastructure') {
    triggers {
        scm('H/10 * * * *')
    }

    definition {
        cpsScm {
            scm {
                git {
                    remote {
                        url('https://github.com/devops-team02/the-great-books-infrastructure.git')
                    }
                    branch('*/main')
                }
            }

            scriptPath('Jenkinsfile')
        }
    }
}