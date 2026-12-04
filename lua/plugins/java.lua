-- jdtls needs Java 25 or newer to start (it quit with exit code 13 on Java 21).
-- Only the language server runs on the newer JDK; projects keep targeting the
-- `java` found on PATH.

local MIN_VERSION = 25

local function jdk_version(path) return tonumber(path:match "openjdk%-(%d+)") end

-- $JDTLS_JAVA_HOME wins; otherwise look for a new enough JDK in the Nix store
local function server_java()
  local home = vim.env.JDTLS_JAVA_HOME
  if home and vim.fn.executable(home .. "/bin/java") == 1 then return home .. "/bin/java" end

  local best, best_version = nil, MIN_VERSION - 1
  for _, path in ipairs(vim.fn.glob("/nix/store/*-openjdk-[0-9]*/bin/java", true, true)) do
    local version = jdk_version(path)
    if version and version > best_version then
      best, best_version = path, version
    end
  end
  return best
end

---@type LazySpec
return {
  "mfussenegger/nvim-jdtls",
  optional = true,
  opts = function(_, opts)
    local java = server_java()
    if not java then
      vim.notify("jdtls needs Java " .. MIN_VERSION .. "+. Set JDTLS_JAVA_HOME.", vim.log.levels.WARN)
      return opts
    end
    opts.cmd[1] = java

    local project_java = vim.uv.fs_realpath(vim.fn.exepath "java")
    local version = project_java and jdk_version(project_java)
    if version and version < MIN_VERSION then
      opts.settings.java.configuration.runtimes = {
        { name = "JavaSE-" .. version, path = (project_java:gsub("/bin/java$", "")), default = true },
      }
    end
    return opts
  end,
}
