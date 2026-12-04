return {
  "stevearc/oil.nvim",
  ---@module 'oil'
  ---@type oil.SetupOpts
  opts = {
    keymaps = {
      ["<C-p>"] = {
        "actions.preview",
        opts = { split = "belowright" },
      },
    },
    view_options = {
      show_hidden = true,
    },
  },
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  lazy = false,
}
