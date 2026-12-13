return {
  "petertriho/nvim-scrollbar",
  lazy = false,
  keys = {
    { "<leader>j", "<cmd>ScrollbarJump<cr>", desc = "Scrollbar jump", mode = "n" },
    { "<leader>J", "<cmd>ScrollbarPeek<cr>", desc = "Scrollbar peek", mode = "n" },
    { "<leader>k", "<cmd>ScrollbarGlance<cr>", desc = "Scrollbar glance", mode = "n" },
    { "<leader>m", "<cmd>MinimapToggle<cr>", desc = "Minimap toggle", mode = "n" },
  },
  opts = {
    providers = {
      cursor = { scrollbar = false },
      gitsigns = true,
      qflist = true,
      loclist = true,
      jumplist = { scrollbar = false },
      treesitter = false,
    },
    scrollbar = {
      profiles = {
        -- 右端は git の記号が使うので左に出す
        {
          match = { filetypes = { "NvimTree" } },
          placement = { anchor = "NW" },
          layout = { columns = { { "track", "thumb", { types = { "Search" } } } } },
        },
      },
      floats = {
        -- true だと :Telescope builtin から開いたピッカーで results と preview が
        -- 枠のウィンドウに隠れる。nvim-scrollbar が修正されるまでオフ。
        telescope = false,
      },
      hover = true,
      hide_on_cursor = "row",
      overlap = {
        -- デフォルト値(true)は 'wrapcolumn' で折り返させる。'wrapcolumn' が使えない
        -- Neovim バージョンでは wrap 時に本文がバーの下に隠れてしまう。
        reserve = "virtual_text",
      },
      layout = {
        columns = {
          { "track", { types = { "Mark", "GitAdd", "GitChange", "GitDelete" } } },
          { "track", "thumb", { types = { "Warn", "Error", "Qflist", "Loclist", "Search" } } },
        },
      },
      marks = {
        Search = { priority = 0 },
        Loclist = { priority = 1 },
        Error = { text = "•" },
        Warn = { text = "•" },
        Info = { text = "•" },
        Hint = { text = "•" },
        GitDelete = { text = "┃" },
      },
    },
    minimap = {
      enabled = true,
      show = false,
      window = {
        border = "rounded",
      },
    },
    glance = {
      -- picker = "telescope" だと、telescope.nvim が無いときにエラーとなり
      -- builtin にフォールバックしない。
      picker = function(ctx)
        local glance = require("scrollbar.glance")
        if pcall(require, "telescope.pickers") then
          glance.telescope(ctx)
        else
          glance.builtin(ctx)
        end
      end,
      entries = "type",
      builtin = {
        keys = {
          preview = {
            focus_list = "<tab>",
          },
        },
      },
    },
  },
}
