import jenkins.model.Jenkins
import hudson.security.*
import hudson.plugins.git.GitSCM
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
def j = Jenkins.get()
jenkins.model.JenkinsLocationConfiguration.get().setUrl('http://127.0.0.1:8181/')
if (!(j.securityRealm instanceof HudsonPrivateSecurityRealm)) {
    def realm = new HudsonPrivateSecurityRealm(false)
    realm.createAccount('fielddesk-admin', new File(j.rootDir, 'admin-password').text.trim())
    j.setSecurityRealm(realm)
}
def strategy = new FullControlOnceLoggedInAuthorizationStrategy()
strategy.setAllowAnonymousRead(false)
j.setAuthorizationStrategy(strategy)
j.setNumExecutors(1)
j.save()
['fielddesk-main':'main','fielddesk-test-drill':'demo/test-drill'].each { name, branch ->
    if (!j.getItem(name)) {
        def job = j.createProject(WorkflowJob, name)
        def scm = new GitSCM('https://github.com/humaafzal709-lang/fielddesk-devops.git')
        scm.branches = [new hudson.plugins.git.BranchSpec('*/'+branch)]
        job.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')
        job.save()
    }
}
