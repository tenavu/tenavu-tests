// No table: it deploys and the default table answers.
def log = new File(basedir, "build.log").text
assert log =~ /Tests:\s+1/ && log =~ /Errors:\s+0/ && log =~ /Failures:\s*0/ : "the MUnit test did not pass"
assert !new File(basedir, "src/main/resources/tenavu/errors.yaml").exists()
return true
