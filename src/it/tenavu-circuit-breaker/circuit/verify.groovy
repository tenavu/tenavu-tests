// The three circuit tests pass on the runtime.
def log = new File(basedir, "build.log").text
assert log =~ /Tests:\s+3\b/ && log =~ /Errors:\s+0/ && log =~ /Failures:\s*0/ : "the MUnit tests did not pass"
return true
