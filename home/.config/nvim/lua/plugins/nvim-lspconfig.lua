return {
  "neovim/nvim-lspconfig",
  opts = {
    inlay_hints = { enabled = false },
    servers = {
      ["*"] = {
        capabilities = {
          general = {
            positionEncodings = { "utf-16" },
          },
          workspace = {
            didChangeWatchedFiles = {
              dynamicRegistration = true,
            },
          },
        },
      },
      tofu_ls = {},
    },
  },
}
