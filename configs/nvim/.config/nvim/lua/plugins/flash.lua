return {
  "folke/flash.nvim",
  ---@type Flash.Config
  opts = {
    label = { uppercase = false, before = true, after = false },
    modes = { char = { enabled = false } },
    prompt = { enabled = false },
  },
  keys = {
    {
      "<leader>j",
      mode = { "n", "x", "o" },
      function()
        -- backdrop が LSP の参照ハイライトの bg に重なると文字が読めない
        vim.lsp.buf.clear_references()
        -- 検索ハイライトは FlashMatch より優先されるので、flash の間だけ消す
        local hlsearch = vim.v.hlsearch
        vim.v.hlsearch = 0
        require("flash").jump()
        vim.v.hlsearch = hlsearch
      end,
      desc = "Flash",
    },
  },
}
