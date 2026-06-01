return {
  name = "atoms outdated compares installed with show",
  fixtureRoot = "/tmp/opencode/atoms-outdated-case",
  request = {
    action = "outdated",
    system = "atoms",
    flags = {
      "data-root=/tmp/opencode/atoms-outdated-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-outdated-case/.reqpack-cache",
    },
  },
  fixtureDirs = {
    ".reqpack-cache/atoms/scripts",
    ".reqpack-cache/atoms/tmp",
    ".reqpack-data/atoms/scihome",
  },
  fakeExec = {
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-outdated-case/.reqpack-data/atoms' '/tmp/opencode/atoms-outdated-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-outdated-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/scripts/atoms-list-all.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|installed|optim|2.0.0|user|SCIHOME/atoms/optim/2.0.0|I\n", stderr = "", success = true },
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-outdated-case/.reqpack-data/atoms' '/tmp/opencode/atoms-outdated-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-outdated-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-outdated-case/.reqpack-cache/atoms/scripts/atoms-show-optim.sce' '-quit'", exitCode = 0, stdout = "REQPACK|TEXT|Name: optim\nREQPACK|TEXT|Summary: Optimization toolbox\nREQPACK|TEXT|Version: 2.1.0\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "outdated" },
    resultCount = 1,
    resultName = "optim",
    resultVersion = "2.0.0",
  },
}
