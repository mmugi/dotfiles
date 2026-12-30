return {
  "lewis6991/gitsigns.nvim",
  lazy = false,
  keys = {
    { "<Leader>ga", "<Cmd>Gitsigns stage_hunk<CR>", mode = "n" },
    { "<Leader>gd", "<Cmd>Gitsigns preview_hunk<CR>", mode = "n" },
    { "<Leader>gD", "<Cmd>Gitsigns diffthis<CR>", mode = "n" },
    { "]g", "<Cmd>Gitsigns nav_hunk next target=all<CR>", mode = "n" },
    { "[g", "<Cmd>Gitsigns nav_hunk prev target=all<CR>", mode = "n" },
    { "<Leader>gR", "<Cmd>Gitsigns reset_hunk<CR>", mode = "n" },
    { "<Leader>gu", "<Cmd>Gitsigns undo_stage_hunk<CR>", mode = "n" },
  },
}
