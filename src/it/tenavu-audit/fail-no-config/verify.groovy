// The operation with no tenavu-audit:config: no implicit one is made and the runtime refuses the
// application. invoker.properties skips the build's own XML check, which would refuse it first.
def log = new File(basedir, "build.log").text
def expected = "Attribute 'config-ref' must appear on element 'tenavu-audit:audit'"
assert log.contains(expected) : "the build failed, but not because of: " + expected
assert log.contains("Failed to deploy artifact [audit-fail-no-config]") : "the runtime did not refuse the application"
assert log.contains("app-test-suite.xml (No tests run)") && log =~ /Tests:\s+0\b/ : "a test ran, so the failure was not at deployment"
return true
