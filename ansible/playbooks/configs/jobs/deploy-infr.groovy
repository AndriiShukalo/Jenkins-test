pipelineJob('deploy-infrastructure') {
    triggers {
        scm('H/10 * * * *')
    }

    definition {
        cpsScm {
            scm {
                git {
                    remote {
                        url('https://github.com/AndriiShukalo/the-great-books-infrastructure-testing-jenkins-pipeline.git')
                    }
                    branch('*/main')
                }
            }

            scriptPath('Jenkinsfile')
        }
    }
}