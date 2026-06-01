return {
  name = "atoms list installed toolboxes",
  fixtureRoot = "/tmp/opencode/atoms-list-case",
  request = {
    action = "list",
    system = "atoms",
    flags = {
      "data-root=/tmp/opencode/atoms-list-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-list-case/.reqpack-cache",
    },
  },
  fixtureDirs = {
    ".reqpack-cache/atoms/scripts",
    ".reqpack-cache/atoms/tmp",
    ".reqpack-data/atoms/scihome",
  },
  fakeExec = {
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-list-case/.reqpack-data/atoms' '/tmp/opencode/atoms-list-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-list-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-list-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-list-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-list-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-list-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-list-case/.reqpack-cache/atoms/scripts/atoms-list-all.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|installed|signal_processing|1.2.3|user|SCIHOME/atoms/signal_processing/1.2.3|I\nREQPACK|ROW|installed|optim|2.0.0|allusers|SCI/contrib/optim/2.0.0|A\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "listed" },
    resultCount = 2,
    resultName = "signal_processing",
    resultVersion = "1.2.3",
  },
}
