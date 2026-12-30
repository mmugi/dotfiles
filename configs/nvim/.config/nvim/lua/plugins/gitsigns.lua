return {
  "lewis6991/gitsigns.nvim",
  lazy = false,
  keys = {
    { "<leader>ga", "<cmd>Gitsigns stage_hunk<cr>", mode = "n" },
    { "<leader>gd", "<cmd>Gitsigns preview_hunk<cr>", mode = "n" },
    { "<leader>gD", "<cmd>Gitsigns diffthis<cr>", mode = "n" },
    { "]g", "<cmd>Gitsigns nav_hunk next target=all<cr>", mode = "n" },
    { "[g", "<cmd>Gitsigns nav_hunk prev target=all<cr>", mode = "n" },
    { "<leader>gR", "<cmd>Gitsigns reset_hunk<cr>", mode = "n" },
    { "<leader>gu", "<cmd>Gitsigns undo_stage_hunk<cr>", mode = "n" },
  },
}
