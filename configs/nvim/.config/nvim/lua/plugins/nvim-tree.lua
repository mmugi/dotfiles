return {
  "nvim-tree/nvim-tree.lua",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  cmd = { "NvimTreeToggle", "NvimTreeFindFile" },
  keys = {
    {
      "<leader>e",
      function()
        if vim.bo.filetype == "NvimTree" then
          vim.cmd.wincmd("p")
          -- 直前のウィンドウが閉じていると（g? のヘルプなど）、wincmd p でツリーから移動しないので
          -- 代わりに wincmd w で移動する。
          if vim.bo.filetype == "NvimTree" then
            vim.cmd.wincmd("w")
          end
        else
          vim.cmd.NvimTreeFindFile()
        end
      end,
      desc = "NvimTree focus toggle",
      mode = "n",
    },
    { "<leader>E", "<cmd>NvimTreeToggle<cr>", desc = "NvimTree toggle", mode = "n" },
  },
  opts = function()
    -- ディレクトリ: 配下のファイルに変更がある場合はドットを表示
    -- ファイル: 状態を表す文字を表示
    local CONFLICTS =
      { DD = true, AU = true, UD = true, UA = true, DU = true, AA = true, UU = true }
    local HL_BY_LETTER = {
      M = "NvimTreeGitDirtyIcon",
      T = "NvimTreeGitDirtyIcon",
      A = "NvimTreeGitNewIcon",
      U = "NvimTreeGitNewIcon",
      D = "NvimTreeGitDeletedIcon",
      R = "NvimTreeGitRenamedIcon",
      C = "NvimTreeGitStagedIcon",
      ["!"] = "NvimTreeGitMergeIcon",
    }

    ---@param xy string
    ---@return string?
    local function letter(xy)
      if xy == "!!" then
        return nil
      elseif xy == "??" then
        return "U"
      elseif CONFLICTS[xy] then
        return "!"
      end
      -- 作業ツリーの変更を優先し、なければインデックスの変更を返す
      local worktree = xy:sub(2, 2)
      return worktree ~= " " and worktree or xy:sub(1, 1)
    end

    ---@param node nvim_tree.api.Node
    ---@return nvim_tree.api.highlighted_string?
    local function git_icon(node)
      local status = node.git_status
      if not status then
        return nil
      end

      if status.file == "!!" then
        return { str = "", hl = { "NvimTreeGitIgnoredIcon" } }
      end

      if node.type == "directory" then
        local dir = status.dir or {}
        local statuses = { { status.file }, dir.direct or {}, dir.indirect or {} }
        local changed = vim.iter(statuses):flatten():any(function(xy)
          local l = letter(xy)
          -- 削除(D)したファイルはツリーに表示されないため、ディレクトリ表示には反映させない。
          return l ~= nil and l ~= "D"
        end)
        if changed then
          return { str = "•", hl = { "NvimTreeGitFolderDirtyHL" } }
        end
        return nil
      end

      local xy = status.file
      local l = xy and letter(xy)
      if not xy or not l then
        return nil
      end
      -- 作業ツリーに変更がなくステージだけの場合は、変更の種類ではなくステージ済みの色にする
      local staged = xy:sub(2, 2) == " "
      return { str = l, hl = { staged and "NvimTreeGitStagedIcon" or HL_BY_LETTER[l] } }
    end

    -- 組み込みの "Git" デコレーターの代わりに、git の状態の表示を制御する。
    -- git_icon() の結果を、右端の記号(icons)と名前の色(highlight_group)の両方に使用する。
    ---@class (exact) GitLetterDecorator: nvim_tree.api.Decorator
    local GitLetterDecorator = require("nvim-tree.api").Decorator:extend()

    function GitLetterDecorator:new()
      self.enabled = true
      self.highlight_range = "name"
      self.icon_placement = "right_align"
    end

    function GitLetterDecorator:icons(node)
      local icon = git_icon(node)
      if icon and icon.str ~= "" then
        return { icon }
      end
    end

    function GitLetterDecorator:highlight_group(node)
      local icon = git_icon(node)
      return icon and icon.hl[1]
    end

    return {
      -- oil を上書きしないように。
      hijack_netrw = false,
      on_attach = function(bufnr)
        require("nvim-tree.api").map.on_attach.default(bufnr)
        -- 右クリックで表示されるデフォルトのポップアップメニューに、2回目の右クリックが
        -- 吸われることで <2-RightMouse> の CD が動作しなかった。
        -- 1回目の右クリックをカーソル移動に割り当てることで解消。
        vim.keymap.set("n", "<RightMouse>", "<LeftMouse>", { buffer = bufnr, desc = "Move cursor" })
        -- ジャンプリストで別のバッファへ移ると、ツリーのウィンドウに開いてしまうため無効にする。
        vim.keymap.set("n", "<C-o>", "<Nop>", { buffer = bufnr, desc = "Disable jump back" })
        local api = require("nvim-tree.api")
        vim.keymap.set("n", "o", function()
          local node = api.tree.get_node_under_cursor() --[[@as nvim_tree.api.DirectoryNode?]]
          -- ディレクトリ（へのリンク）以外では何もしない。
          if not (node and node.nodes) then
            return
          end
          if node.open then
            api.node.collapse(node)
          else
            api.node.expand(node)
          end
        end, { buffer = bufnr, desc = "Toggle expand/collapse recursively" })
        local function has_git_changes(node)
          local icon = git_icon(node)
          return icon ~= nil and icon.str ~= ""
        end
        vim.keymap.set("n", "O", function()
          local node = api.tree.get_node_under_cursor() --[[@as nvim_tree.api.DirectoryNode?]]
          if not (node and node.nodes) then
            return
          end
          if node.open then
            api.node.collapse(node)
          elseif has_git_changes(node) then
            api.node.expand(node, {
              expand_until = function(_, n)
                return has_git_changes(n)
              end,
            })
          end
        end, { buffer = bufnr, desc = "Toggle expand/collapse git changed recursively" })
      end,
      view = {
        signcolumn = "no",
      },
      renderer = {
        decorators = {
          GitLetterDecorator,
          "Open",
          "Hidden",
          "Modified",
          "Bookmark",
          "Diagnostics",
          "Copied",
          "Cut",
        },
        indent_markers = { enable = true },
        highlight_modified = "name",
        root_folder_label = ":t",
        hidden_display = "all",
        icons = {
          -- デフォルトでは signcolumn に表示されるため変更。
          bookmarks_placement = "after",
          glyphs = {
            bookmark = "@",
            modified = "*",
            folder = { arrow_closed = ">", arrow_open = "-" },
          },
        },
      },
      modified = { enable = true },
      filters = { git_ignored = false },
      actions = {
        -- 既定で "shadow" となるため、winborder 設定への参照に変更。
        file_popup = { open_win_config = { border = vim.o.winborder } },
      },
    }
  end,
  config = function(_, opts)
    require("nvim-tree").setup(opts)

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("NvimTreeFilterWinhl", { clear = true }),
      pattern = "NvimTreeFilter",
      callback = function()
        -- フィルターの入力欄は float なので、確定後の表示に合わせる。
        vim.opt_local.winhighlight:append({ NormalFloat = "NvimTreeLiveFilterValue" })
      end,
    })

    vim.api.nvim_create_autocmd("QuitPre", {
      group = vim.api.nvim_create_augroup("NvimTreeCloseWithLastWindow", { clear = true }),
      callback = function()
        if vim.bo.filetype == "NvimTree" or vim.api.nvim_win_get_config(0).relative ~= "" then
          return
        end
        local others = vim.tbl_filter(function(win)
          return vim.api.nvim_win_get_config(win).relative == ""
            and vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "NvimTree"
        end, vim.api.nvim_tabpage_list_wins(0))
        -- ツリー以外の最後のウィンドウを閉じるときは、ツリーも一緒に閉じる。
        if #others == 1 then
          require("nvim-tree.api").tree.close()
        end
      end,
    })
  end,
}
