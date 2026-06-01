return {
  name = "atoms remove toolbox with archive delete",
  fixtureRoot = "/tmp/opencode/atoms-remove-case",
  request = {
    action = "remove",
    system = "atoms",
    flags = {
      "data-root=/tmp/opencode/atoms-remove-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-remove-case/.reqpack-cache",
      "delete-archive",
    },
    packages = {
      { name = "signal_processing", version = "1.2.3" },
    },
  },
  fixtureDirs = {
    ".reqpack-cache/atoms/scripts",
    ".reqpack-cache/atoms/tmp",
    ".reqpack-data/atoms/scihome",
  },
  fakeExec = {
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-remove-case/.reqpack-data/atoms' '/tmp/opencode/atoms-remove-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-remove-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-remove-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-remove-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-remove-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-remove-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-remove-case/.reqpack-cache/atoms/scripts/atoms-remove-signal_processing.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|removed|signal_processing|1.2.3|user|SCIHOME/atoms/signal_processing/1.2.3|I\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "deleted", "success" },
  },
}
