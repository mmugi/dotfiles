return {
  "Bekaboo/dropbar.nvim",
  opts = {
    menu = {
      keymaps = {
        ["<Esc>"] = false,
        ["/"] = function()
          require("dropbar.api").fuzzy_find_toggle()
        end,
      },
      win_configs = {
        -- 既定は枠を考えずに開いた行の位置に出すので、上の枠の分だけ中身が1行下にずれる。
        -- 'winborder' に上の枠があるときは1行上に出す。
        row = function(menu)
          if not (menu.prev_menu and menu.prev_menu.clicked_at) then
            return 0
          end
          local has_top_border = not vim.tbl_contains({ "", "none", "shadow" }, vim.o.winborder)
          return menu.prev_menu.clicked_at[1] - vim.fn.line("w0") - (has_top_border and 1 or 0)
        end,
      },
    },
    icons = {
      ui = {
        bar = {
          separator = " > ",
        },
        menu = {
          indicator = ">",
        },
      },
    },
    sources = {
      path = {
        preview = false,
      },
    },
    fzf = {
      prompt = "%#htmlTag#> ",
    },
  },
  config = function(_, opts)
    -- マウスでディレクトリ名をクリックしても開かずに、> と同じく中身のメニューを開く。
    local default_left_mouse = require("dropbar.configs").opts.menu.keymaps["<LeftMouse>"]
    opts.menu.keymaps["<LeftMouse>"] = function()
      local mouse = vim.fn.getmousepos()
      local menu = require("dropbar.utils").menu.get({ win = mouse.winid })
      if not menu then
        default_left_mouse()
        return
      end
      local pos = { mouse.line, mouse.column - 1 }
      vim.api.nvim_win_set_cursor(menu.win, pos)
      local component = menu:get_component_at(pos)
      if not component then
        return
      end
      local indicator = component.entry.components[1]
      local opens_submenu = vim.fn.isdirectory((component.data or {}).path or "") == 1
        and indicator.on_click ~= false
      menu:click_on(opens_submenu and indicator or component, nil, 1, "l")
    end
    require("dropbar").setup(opts)
    -- <esc><esc> の割り当てがあるので、opts の keymaps では <esc> が待たされる。
    -- dropbar は nowait を付けられないため、既定の <esc> を false で消して自分で割り当てる。
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "dropbar_menu",
      callback = function(args)
        vim.keymap.set("n", "<esc>", function()
          local utils = require("dropbar.utils")
          utils.menu.exec("close")
          utils.bar.exec("update_current_context_hl")
        end, { buffer = args.buf, nowait = true })
      end,
    })
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "dropbar_menu_fzf",
      callback = function(args)
        vim.bo[args.buf].autocomplete = false
      end,
    })
    local dropbar_api = require("dropbar.api")
    vim.keymap.set("n", "<leader>l", dropbar_api.pick, { desc = "Pick symbols in winbar" })
    vim.keymap.set(
      "n",
      "[f",
      dropbar_api.goto_context_start,
      { desc = "Go to start of current context" }
    )
    vim.keymap.set("n", "]f", dropbar_api.select_next_context, { desc = "Select next context" })
  end,
}
