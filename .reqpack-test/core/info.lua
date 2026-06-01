return {
  name = "atoms info merges local and remote metadata",
  fixtureRoot = "/tmp/opencode/atoms-info-case",
  request = {
    action = "info",
    system = "atoms",
    prompt = "optim",
    flags = {
      "data-root=/tmp/opencode/atoms-info-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-info-case/.reqpack-cache",
    },
  },
  fixtureDirs = {
    ".reqpack-cache/atoms/scripts",
    ".reqpack-cache/atoms/tmp",
    ".reqpack-data/atoms/scihome",
  },
  fakeExec = {
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-info-case/.reqpack-data/atoms' '/tmp/opencode/atoms-info-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-info-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/scripts/atoms-list-all.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|installed|optim|2.0.0|user|SCIHOME/atoms/optim/2.0.0|I\n", stderr = "", success = true },
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-info-case/.reqpack-data/atoms' '/tmp/opencode/atoms-info-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-info-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-info-case/.reqpack-cache/atoms/scripts/atoms-show-optim.sce' '-quit'", exitCode = 0, stdout = "REQPACK|TEXT|Name: optim\nREQPACK|TEXT|Summary: Optimization toolbox\nREQPACK|TEXT|Description: Toolbox for optimization routines\nREQPACK|TEXT|Version: 2.1.0\nREQPACK|TEXT|License: GPL\nREQPACK|TEXT|Author: Scilab Team\nREQPACK|TEXT|Website: https://atoms.scilab.org/toolboxes/optim\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "listed", "informed" },
    resultCount = 1,
    resultName = "optim",
    resultVersion = "2.0.0",
  },
}
