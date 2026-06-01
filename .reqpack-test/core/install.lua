return {
  name = "atoms install remote toolbox",
  fixtureRoot = "/tmp/opencode/atoms-install-case",
  request = {
    action = "install",
    system = "atoms",
    flags = {
      "data-root=/tmp/opencode/atoms-install-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-install-case/.reqpack-cache",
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
    { match = "mkdir -p '/tmp/opencode/atoms-install-case/.reqpack-data/atoms' '/tmp/opencode/atoms-install-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-install-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/scripts/atoms-install-signal_processing.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|installed|signal_processing|1.2.3|user|SCIHOME/atoms/signal_processing/1.2.3|I\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    commands = {
      "command -v 'scilab-cli' >/dev/null 2>&1",
      "mkdir -p '/tmp/opencode/atoms-install-case/.reqpack-data/atoms' '/tmp/opencode/atoms-install-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/scripts'",
      "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-install-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-install-case/.reqpack-cache/atoms/scripts/atoms-install-signal_processing.sce' '-quit'",
    },
    events = { "installed", "success" },
  },
}
