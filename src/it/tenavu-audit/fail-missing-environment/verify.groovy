// Missing environment name: the deployment stops with a message that names the property.
def log = new File(basedir, "build.log").text
def expected = "tenavu-audit: tenavu.environment.name is not set"
assert log.contains(expected) : "the build failed, but not because of: " + expected
assert log.contains("Failed to deploy artifact [audit-fail-missing-environment]") : "the runtime did not refuse the application"
assert log.contains("app-test-suite.xml (No tests run)") && log =~ /Tests:\s+0\b/ : "a test ran, so the failure was not at deployment"
return true
