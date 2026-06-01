return {
  name = "atoms install local archive",
  fixtureRoot = "/tmp/opencode/atoms-install-local-case",
  request = {
    action = "installLocal",
    system = "atoms",
    flags = {
      "data-root=/tmp/opencode/atoms-install-local-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-install-local-case/.reqpack-cache",
    },
    localPath = "/tmp/opencode/atoms-install-local-case/local/demo_toolbox_1.0-1.bin.zip",
  },
  fixtureDirs = {
    ".reqpack-cache/atoms/scripts",
    ".reqpack-cache/atoms/tmp",
    ".reqpack-data/atoms/scihome",
    "local",
  },
  fixtureFiles = {
    { path = "local/demo_toolbox_1.0-1.bin.zip", content = "zip" },
  },
  fakeExec = {
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-install-local-case/.reqpack-data/atoms' '/tmp/opencode/atoms-install-local-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-install-local-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-install-local-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-install-local-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-install-local-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-install-local-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-install-local-case/.reqpack-cache/atoms/scripts/atoms-installLocal-tmp-opencode-atoms-install-local-case-local-demo_toolbox_1.0-1.bin.zip.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|installed|demo_toolbox|1.0-1|user|SCIHOME/atoms/demo_toolbox/1.0-1|I\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "installed", "success" },
  },
}
