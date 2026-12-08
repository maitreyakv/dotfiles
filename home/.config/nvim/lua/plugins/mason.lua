return {
  "mason-org/mason.nvim",
  dependencies = {
    "mason-org/mason-lspconfig.nvim",
  },
  config = function()
    require("mason").setup()
    require("mason-lspconfig").setup({
      ensure_installed = {
        "ltex_plus",
        "nil",
        "prettier",
        "prettierd",
        "rust-analyzer",
        "tofu_ls",
        "ty",
      },
    })
  end,
}
