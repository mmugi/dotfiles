--local custom_openers = {
--  man = { command = "tab Man" },
--  help = { command = "tab help" },
--}
--
--local function custom_open(kind)
--  return function(prompt_bufnr)
--    local actions = require("telescope.actions")
--    local actions_state = require("telescope.actions.state")
--
--    local entry = actions_state.get_selected_entry()
--    local opener = custom_openers[kind]
--
--    if not opener then
--      actions.close(prompt_bufnr)
--      error("Unknown telescope opener: " .. tostring(kind))
--    end
--
--    actions.close(prompt_bufnr)
--
--    vim.cmd(opener.command .. " " .. entry.value)
--    vim.cmd.only()
--  end
--end

return {
  "nvim-telescope/telescope.nvim",
  version = "*",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  cmd = "Telescope",
  keys = {
    { "<Leader><Leader>", "<Cmd>Telescope buffers<CR>", desc = "Telescope buffers", mode = "n" },
    { "<Leader>fg", "<Cmd>Telescope live_grep<CR>", desc = "Telescope live grep", mode = "n" },
    { "<Leader>ff", "<Cmd>Telescope find_files<CR>", desc = "Telescope find files", mode = "n" },
    {
      "<Leader>fF",
      function()
        local dir = vim.fn.input({
          prompt = "Dir: ",
          default = vim.fn.expand("%:p:h") .. "/",
          completion = "dir",
        })
        if dir ~= "" then
          require("telescope.builtin").find_files({ cwd = dir })
        end
      end,
      desc = "Telescope find files in dir",
      mode = "n",
    },
    { "<Leader>fo", "<Cmd>Telescope oldfiles<CR>", desc = "Telescope oldfiles", mode = "n" },
    { "<Leader>gc", "<Cmd>Telescope git_commits<CR>", desc = "Telescope git commits", mode = "n" },
    { "<Leader>gs", "<Cmd>Telescope git_status<CR>", desc = "Telescope git status", mode = "n" },
    { "<Leader>gS", "<Cmd>Telescope git_stash<CR>", desc = "Telescope git stash", mode = "n" },
    { "<Leader>M", "<Cmd>Telescope man_pages<CR>", desc = "Telescope man pages", mode = "n" },
    { "<Leader>H", "<Cmd>Telescope help_tags<CR>", desc = "Telescope help tags", mode = "n" },
    {
      "<Leader>r",
      "<Cmd>Telescope command_history<CR>",
      desc = "Telescope command history",
      mode = "n",
    },
    {
      "<Leader>/",
      "<Cmd>Telescope search_history<CR>",
      desc = "Telescope search history",
      mode = "n",
    },
    { "<Leader>q", "<Cmd>Telescope quickfix<CR>", desc = "Telescope quickfix", mode = "n" },
    {
      "<Leader>Q",
      "<Cmd>Telescope quickfixhistory<CR>",
      desc = "Telescope quickfix history",
      mode = "n",
    },
  },
  opts = {
    defaults = {
      sorting_strategy = "ascending",
      layout_strategy = "flex",
      layout_config = {
        prompt_position = "top",
        width = 0.9,
        flex = { flip_columns = 165 },
        horizontal = { preview_width = 0.55, preview_cutoff = 0 },
        vertical = { preview_height = 0.4, mirror = true, preview_cutoff = 0 },
      },
      multi_icon = "*",
      entry_prefix = "  ",
      --path_display = {
      --  filename_first = { reverse_directories = false }
      --},
      file_ignore_patterns = { "%.git/" },
    },
    pickers = {
      live_grep = { additional_args = { "--follow", "--hidden" } },
      find_files = {
        -- stylua: ignore
        find_command = vim.fn.executable("fd") == 1 and {
          "fd",
          "--type", "f",
          "--color", "never",
          "--exclude", ".git",
          "--exclude", "/Library",
        } or nil,
        follow = true,
        hidden = true,
      },
      builtin = { previewer = false, theme = "dropdown", use_default_opts = true },
      commands = { theme = "dropdown" },
      command_history = { theme = "dropdown" },
      search_history = { theme = "dropdown" },
      vim_options = { theme = "dropdown" },
      --help_tags = { mappings = { i = { ["<CR>"] = custom_open("help") } } },
      --man_pages = { mappings = { i = { ["<CR>"] = custom_open("man") } } },
      buffers = { select_current = true },
      colorscheme = { enable_preview = true },
      marks = { mark_type = "local" },
      registers = { theme = "dropdown" },
      keymaps = { theme = "dropdown" },
      filetypes = { theme = "dropdown" },
      quickfixhistory = {
        attach_mappings = function()
          require("telescope.actions.set").select:replace(function(prompt_bufnr)
            local nr = require("telescope.actions.state").get_selected_entry().nr
            require("telescope.actions").close(prompt_bufnr)
            vim.cmd(nr .. "chistory")
          end)
          return true
        end,
      },
    },
  },
  config = function(_, opts)
    local actions = require("telescope.actions")
    local send_to_qflist = actions.smart_send_to_qflist + actions.open_qflist
    local toggle_and_move_down = actions.toggle_selection + actions.move_selection_worse
    opts.defaults.mappings = {
      n = {
        ["<Esc>"] = require("telescope.actions").close,
        ["<M-q>"] = send_to_qflist,
      },
      i = {
        ["<Esc>"] = require("telescope.actions").close,
        ["<M-q>"] = send_to_qflist,
        -- emacs like keymaps
        ["<C-f>"] = { "<Right>", type = "command" },
        ["<C-b>"] = { "<Left>", type = "command" },
        ["<C-a>"] = { "<Home>", type = "command" },
        ["<C-e>"] = { "<End>", type = "command" },
        ["<C-k>"] = { "<C-o>D", type = "command" },
      },
    }
    -- 既定の <Tab> はステージの切り替えなので、他のピッカーとそろえる
    opts.pickers.git_status = {
      mappings = {
        n = { ["<Tab>"] = toggle_and_move_down },
        i = { ["<Tab>"] = toggle_and_move_down },
      },
    }
    require("telescope").setup(opts)
    pcall(require("telescope").load_extension, "fzf")

    -- 絞り込みは generic_sorter に任せ、スコアを一定にして履歴の順に並べる。
    -- quickfix の履歴は古い順に来るので、番号の大きいものほどスコアを小さくして新しい順にする。
    local builtin = require("telescope.builtin")
    for _, name in ipairs({ "command_history", "search_history", "quickfixhistory" }) do
      local picker = builtin[name]
      builtin[name] = function(picker_opts)
        picker_opts = picker_opts or {}
        local sorter = require("telescope.config").values.generic_sorter(picker_opts)
        local score = sorter.scoring_function
        sorter.scoring_function = function(self, prompt, line, entry, ...)
          if score(self, prompt, line, entry, ...) < 0 then
            return -1
          end
          return name == "quickfixhistory" and 1 / entry.nr or 1
        end
        picker_opts.sorter = sorter
        picker(picker_opts)
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "TelescopePrompt",
      callback = function()
        vim.opt_local.cursorline = false
        vim.opt_local.autocomplete = false
      end,
    })
  end,
}
