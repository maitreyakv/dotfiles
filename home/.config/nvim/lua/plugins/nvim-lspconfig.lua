return {
  "neovim/nvim-lspconfig",
  -- Fixes a bug with filetype detection/LSP loading
  -- https://github.com/LazyVim/starter/issues/161
  lazy = false,
  opts = {
    inlay_hints = { enabled = false },
    servers = {
      tofu_ls = {},
    },
  },
}
