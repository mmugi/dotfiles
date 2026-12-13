-- runtimepath で見つかった <root>/lua/mmerr から <root> を取り出す。
local mmerr_path =
  vim.fs.dirname(vim.fs.dirname(vim.api.nvim_get_runtime_file("lua/mmerr", false)[1]))
-- 型注釈で使うプラグインだけ読ませる。
-- lazy/ 全体だと読み込みが重くなるため、増えてきたら lazydev.nvim の導入を検討する。
local lazy_root = vim.fn.stdpath("data") .. "/lazy"

return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".git" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
      workspace = {
        library = {
          vim.env.VIMRUNTIME,
          mmerr_path,
          lazy_root .. "/nvim-tree.lua/lua",
          lazy_root .. "/oil.nvim/lua",
        },
      },
      hint = { enable = true },
      -- 文字列やコメントで出す単語の候補は日本語の文ごと1語になるので切る。単語はバッファの補完で出る。
      completion = { showWord = "Disable" },
    },
  },
}
