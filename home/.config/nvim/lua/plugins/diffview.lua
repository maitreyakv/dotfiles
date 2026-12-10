return {
  {
    "dlyongemallo/diffview-plus.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewFileHistory",
    },
    opts = {},
    keys = {
      {
        "<leader>gv",
        "<cmd>DiffviewOpen HEAD<cr>",
        desc = "Review Git Changes",
      },
    },
  },
}
