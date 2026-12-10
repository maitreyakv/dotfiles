return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        hidden = true,
        db = {
          sqlite3_path = "/etc/profiles/per-user/" .. vim.env.USER .. "/lib/libsqlite3.so",
        },
        sources = {
          files = {
            hidden = true,
          },
        },
      },
    },
  },
}
