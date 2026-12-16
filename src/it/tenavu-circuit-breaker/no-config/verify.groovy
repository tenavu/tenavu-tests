// No config element: the application deploys and both tests pass.
def log = new File(basedir, "build.log").text
assert log =~ /Tests:\s+2\b/ && log =~ /Errors:\s+0/ && log =~ /Failures:\s*0/ : "the MUnit tests did not pass"
return true
