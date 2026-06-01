return {
  name = "atoms search remote toolboxes",
  fixtureRoot = "/tmp/opencode/atoms-search-case",
  request = {
    action = "search",
    system = "atoms",
    prompt = "optim",
    flags = {
      "data-root=/tmp/opencode/atoms-search-case/.reqpack-data",
      "cache-root=/tmp/opencode/atoms-search-case/.reqpack-cache",
    },
  },
  fixtureDirs = {
    ".reqpack-cache/atoms/scripts",
    ".reqpack-cache/atoms/tmp",
    ".reqpack-data/atoms/scihome",
  },
  fakeExec = {
    { match = "command -v 'scilab-cli' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "mkdir -p '/tmp/opencode/atoms-search-case/.reqpack-data/atoms' '/tmp/opencode/atoms-search-case/.reqpack-data/atoms/scihome' '/tmp/opencode/atoms-search-case/.reqpack-cache/atoms' '/tmp/opencode/atoms-search-case/.reqpack-cache/atoms/tmp' '/tmp/opencode/atoms-search-case/.reqpack-cache/atoms/scripts'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR='/tmp/opencode/atoms-search-case/.reqpack-cache/atoms/tmp' 'scilab-cli' '-nb' '-nouserstartup' '-noatomsautoload' '-scihome' '/tmp/opencode/atoms-search-case/.reqpack-data/atoms/scihome' '-f' '/tmp/opencode/atoms-search-case/.reqpack-cache/atoms/scripts/atoms-search-optim.sce' '-quit'", exitCode = 0, stdout = "REQPACK|ROW|search|optim|Optimization toolbox\nREQPACK|ROW|search|optimbase|Optimization helpers\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "searched" },
    resultCount = 2,
    resultName = "optim",
  },
}
