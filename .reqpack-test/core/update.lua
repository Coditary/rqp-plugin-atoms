return {
  name = "atoms update selected toolbox",
  fixtureRoot = "/tmp/opencode/atoms-update-case",
  request = {
    action = "update",
    system = "atoms",
    flags = {
      "data-root=/tmp/opencode/atoms-update-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-update-case/.reqpack-cache",
    },
    packages = {
      { name = "optim" },
    },
  },
  fixtureDirs = {
    ".reqpack-cache/atoms/scripts",
    ".reqpack-cache/atoms/tmp",
    ".reqpack-data/atoms/scihome",
  },
  fakeExec = {
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-update-case/.reqpack-data/atoms' '/tmp/opencode/atoms-update-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-update-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-update-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-update-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-update-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-update-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-update-case/.reqpack-cache/atoms/scripts/atoms-updateOne-optim.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|updated|optim|2.1.0|user|SCIHOME/atoms/optim/2.1.0|I\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "updated", "success" },
  },
}
