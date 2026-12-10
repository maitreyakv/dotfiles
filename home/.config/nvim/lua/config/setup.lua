local packages = vim.deepcopy(LazyVim.opts("mason.nvim").ensure_installed or {})
local servers = require("mason-lspconfig.settings").current.ensure_installed
local mappings = require("mason-lspconfig").get_mappings().lspconfig_to_package

for _, server in ipairs(servers) do
  local package = assert(mappings[server], server)
  table.insert(packages, package)
end

packages = LazyVim.dedup(packages)
table.sort(packages)

if #packages > 0 then
  vim.cmd.MasonInstall(packages)
end
