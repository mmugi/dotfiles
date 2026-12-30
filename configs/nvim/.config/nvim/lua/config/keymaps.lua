vim.keymap.set({ "n", "x" }, "c", '"_c')
vim.keymap.set({ "n", "x" }, "C", '"_C')
vim.keymap.set({ "n", "x" }, "x", '"_x')
vim.keymap.set({ "n", "x" }, "X", '"_X')
vim.keymap.set("x", "p", "P")
vim.keymap.set("n", "<C-z>", "u", { desc = "Undo" })

vim.keymap.set("n", "<Leader>n", "<Cmd>tabnext<CR>")
vim.keymap.set("n", "<Leader>p", "<Cmd>tabprevious<CR>")
vim.keymap.set("n", "<Leader><Leader>", "<Cmd>buffers<CR>")
vim.keymap.set("n", "<Leader>c", "<Cmd>set cursorcolumn!<CR>", { desc = "Toggle cursorcolumn" })
-- 空のリストはウィンドウを開かずに通知。
local function toggle_list_window(cmd_prefix, list_name, list)
  if list.winid ~= 0 then
    vim.cmd(cmd_prefix .. "close")
  elseif list.size == 0 then
    vim.notify("No " .. list_name, vim.log.levels.WARN)
  else
    vim.cmd(cmd_prefix .. "open")
  end
end
vim.keymap.set("n", "<Leader>ll", function()
  toggle_list_window("l", "location list", vim.fn.getloclist(0, { winid = 0, size = 0 }))
end, { desc = "Toggle the location list window" })
vim.keymap.set("n", "<Leader>lq", function()
  toggle_list_window("c", "quickfix list", vim.fn.getqflist({ winid = 0, size = 0 }))
end, { desc = "Toggle the quickfix window" })
vim.keymap.set("n", "<Esc><Esc>", "<Cmd>nohlsearch<CR>")
vim.keymap.set("n", "<C-g>", "2<C-g>", { desc = "Show file info with full path and buffer number" })

vim.keymap.set("x", "<C-c>", "y", { desc = "Copy" })
vim.keymap.set("x", "<C-r>", "P", { desc = "Replace with the clipboard" })
vim.keymap.set("n", "s", "<Nop>")
vim.keymap.set({ "n", "x" }, "S", "<Nop>")
local surround_pairs = { ["("] = ")", ["["] = "]", ["{"] = "}", ["<"] = ">" }
local surround_quotes = { ['"'] = true, ["'"] = true, ["`"] = true }

---0 始まりの { row, col }
---@alias SurroundPos [integer, integer]

---@class Surrounding
---@field open_pos SurroundPos
---@field close_pos SurroundPos

---@param prompt string
---@return string?
local function ask_surround_char(prompt)
  vim.api.nvim_echo({ { prompt, "Question" } }, false, {})
  local ok, char = pcall(vim.fn.getcharstr, -1, { cursor = "msg" })
  vim.api.nvim_echo({ { "" } }, false, {})
  if not ok or char == vim.keycode("<Esc>") then
    return nil
  end
  return char
end
---@param pos SurroundPos
---@return string
local function char_at(pos)
  return vim.api.nvim_buf_get_text(0, pos[1], pos[2], pos[1], pos[2] + 1, {})[1]
end
---@param pos SurroundPos
---@param char string
local function replace_char_at(pos, char)
  vim.api.nvim_buf_set_text(0, pos[1], pos[2], pos[1], pos[2] + 1, { char })
end
---@param char string
---@return Surrounding?
local function find_surrounding(char)
  -- 囲いの対の判定はテキストオブジェクトに任せる。
  -- クォートは前後の空白を含まない 2i"、カッコは a( で選択する。
  local open_char, close_char, text_object
  if surround_quotes[char] then
    open_char, close_char, text_object = char, char, "2i" .. char
  else
    for open, close in pairs(surround_pairs) do
      if char == open or char == close then
        open_char, close_char, text_object = open, close, "a" .. open
        break
      end
    end
  end
  if not text_object then
    vim.notify("Unsupported surrounding: " .. char, vim.log.levels.WARN)
    return nil
  end
  local view = vim.fn.winsaveview()
  vim.cmd.normal({ "v" .. text_object, bang = true })
  local selection_start, selection_end = vim.fn.getpos("v"), vim.fn.getpos(".")
  vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
  vim.fn.winrestview(view)
  local open_pos = { selection_start[2] - 1, selection_start[3] - 1 }
  local close_pos = { selection_end[2] - 1, selection_end[3] - 1 }
  -- テキストオブジェクトでの選択に該当しない場合、カーソル位置の1文字だけが選ばれた状態となるため、
  -- 選択文字列の両端が別の位置の囲いかどうかで判定する。
  if
    (open_pos[1] == close_pos[1] and open_pos[2] >= close_pos[2])
    or char_at(open_pos) ~= open_char
    or char_at(close_pos) ~= close_char
  then
    vim.notify("Surrounding not found: " .. char, vim.log.levels.WARN)
    return nil
  end
  return { open_pos = open_pos, close_pos = close_pos }
end
---@param surrounding Surrounding
---@param open_char string
---@param close_char string
local function replace_surrounding(surrounding, open_char, close_char)
  -- 後ろの囲いから置き換えることで、前の囲い文字の座標がずれないようにする。
  replace_char_at(surrounding.close_pos, close_char)
  replace_char_at(surrounding.open_pos, open_char)
  vim.api.nvim_win_set_cursor(0, { surrounding.open_pos[1] + 1, surrounding.open_pos[2] })
end
-- 矩形選択は行ごとに囲む。
vim.keymap.set("x", "s", function()
  local mode = vim.fn.mode()
  local regions = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
  vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
  local open_char = ask_surround_char("Which character to surround with? ")
  if not open_char then
    return
  end
  local close_char = surround_pairs[open_char] or open_char
  if mode ~= vim.keycode("<C-v>") then
    regions = { { regions[1][1], regions[#regions][2] } }
  end
  for _, region in ipairs(regions) do
    local start_row, start_col = region[1][2] - 1, region[1][3] - 1
    local end_row, end_col = region[2][2] - 1, region[2][3]
    vim.api.nvim_buf_set_text(0, end_row, end_col, end_row, end_col, { close_char })
    vim.api.nvim_buf_set_text(0, start_row, start_col, start_row, start_col, { open_char })
  end
end, { desc = "Surround the selection" })
vim.keymap.set("n", "sd", function()
  local char = ask_surround_char("Which surrounding to delete? ")
  if not char then
    return
  end
  local surrounding = find_surrounding(char)
  if surrounding then
    replace_surrounding(surrounding, "", "")
  end
end, { desc = "Delete the surrounding" })
vim.keymap.set("n", "sr", function()
  local char = ask_surround_char("Which surrounding to replace? ")
  if not char then
    return
  end
  local surrounding = find_surrounding(char)
  if not surrounding then
    return
  end
  local namespace = vim.api.nvim_create_namespace("surround")
  local close_pos = surrounding.close_pos
  vim.hl.range(0, namespace, "IncSearch", surrounding.open_pos, { close_pos[1], close_pos[2] + 1 })
  vim.cmd.redraw()
  local open_char = ask_surround_char("Which character to replace it with? ")
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  if open_char then
    replace_surrounding(surrounding, open_char, surround_pairs[open_char] or open_char)
  end
end, { desc = "Replace the surrounding" })

vim.keymap.set("n", "<Leader>yp", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
end, { desc = "Copy the absolute path" })

vim.keymap.set("n", "<C-h>", "<Cmd>wincmd h<CR>")
vim.keymap.set("n", "<C-j>", "<Cmd>wincmd j<CR>")
vim.keymap.set("n", "<C-k>", "<Cmd>wincmd k<CR>")
vim.keymap.set("n", "<C-l>", "<Cmd>wincmd l<CR>")

-- 右・下にウィンドウがない場合は増減の符号を反転(端のウィンドウは動く境界線が逆になるため)。
local function resize_window_keys(direction)
  local vertical = direction == "left" or direction == "right"
  local step = (direction == "down" or direction == "right") and 2 or -2
  local has_next = vim.fn.winnr(vertical and "l" or "j") ~= vim.fn.winnr()
  return string.format(
    "<Cmd>%sresize %+d<CR>",
    vertical and "vertical " or "",
    has_next and step or -step
  )
end
-- <C-w> のあと timeoutlen の間は <C-hjkl> でのリサイズを継続。
-- 最後に <Plug>(resize-window) を残して次のキーを待ち、来なければ <Nop> で終わる。
vim.keymap.set("n", "<Plug>(resize-window)", "<Nop>")
for direction, key in pairs({ left = "<C-h>", down = "<C-j>", up = "<C-k>", right = "<C-l>" }) do
  for _, prefix in ipairs({ "<C-w>", "<Plug>(resize-window)" }) do
    vim.keymap.set("n", prefix .. key, function()
      return resize_window_keys(direction) .. "<Plug>(resize-window)"
    end, { expr = true, remap = true })
  end
end

vim.keymap.set("i", "<Esc>", function()
  return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<C-e>" or "<Esc>"
end, { expr = true, desc = "Cancel the selected completion" })
vim.keymap.set("i", "<CR>", function()
  return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<C-y>" or "<CR>"
end, { expr = true, desc = "Accept the selected completion without newline" })

-- 候補が1つに絞れていれば確定する。
-- 補完を開くキーの処理中は候補がまだないので、開いたあとに vim.schedule でもう一度判定する。
local function only_match_accept_keys(info, select_key)
  if #info.matches ~= 1 then
    return nil
  end
  return info.selected == -1 and select_key .. "<C-y>" or "<C-y>"
end
local function insert_only_match_accept_keys()
  return vim.fn.pumvisible() == 1
    and only_match_accept_keys(vim.fn.complete_info({ "matches", "selected" }), "<C-n>")
end
local function cmdline_only_match_accept_keys()
  return vim.fn.wildmenumode() == 1 and only_match_accept_keys(vim.fn.cmdcomplete_info(), "<C-z>")
end
local function accept_only_match_later(get_keys)
  vim.schedule(function()
    local keys = get_keys()
    if keys then
      vim.api.nvim_feedkeys(vim.keycode(keys), "n", false)
    end
  end)
end

-- Neovim 既定の <Tab> にあるスニペットジャンプは上書きで消えるため、同じ判定をここに入れる。
vim.keymap.set("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then
    return insert_only_match_accept_keys() or "<C-n>"
  end
  if vim.snippet.active({ direction = 1 }) then
    return "<Cmd>lua vim.snippet.jump(1)<CR>"
  end
  accept_only_match_later(insert_only_match_accept_keys)
  return "<C-n>"
end, { expr = true, desc = "Open, select or accept the only completion, or jump snippet" })
vim.keymap.set("i", "<S-Tab>", function()
  if vim.fn.pumvisible() == 0 and vim.snippet.active({ direction = -1 }) then
    return "<Cmd>lua vim.snippet.jump(-1)<CR>"
  end
  return "<C-p>"
end, { expr = true, desc = "Open or select previous completion, or jump snippet back" })

-- マッピングから送った <Esc> はコマンドを実行してしまうため <C-c> で抜ける。
vim.keymap.set("c", "<Esc>", function()
  return vim.fn.wildmenumode() == 1 and "<C-e>" or "<C-c>"
end, { expr = true, desc = "Close the completion" })
-- マッピングから送った <Tab> は補完を始めないので 'wildcharm' の <C-z> を送る。
vim.keymap.set("c", "<Tab>", function()
  if vim.fn.wildmenumode() == 1 then
    return cmdline_only_match_accept_keys() or "<C-z>"
  end
  accept_only_match_later(cmdline_only_match_accept_keys)
  return "<C-z>"
end, { expr = true, desc = "Open, select or accept the only completion" })
vim.keymap.set("c", "<CR>", function()
  return vim.fn.wildmenumode() == 1 and vim.fn.cmdcomplete_info().selected ~= -1 and "<C-y>"
    or "<CR>"
end, { expr = true, desc = "Accept the selected completion without executing" })

vim.keymap.set("c", "<C-w>", "<C-f>", { desc = "Open command line window" })
vim.keymap.set("c", "<C-b>", "<Left>", { desc = "Emacs like left" })
vim.keymap.set("c", "<C-f>", "<Right>", { desc = "Emacs like right" })
vim.keymap.set("c", "<C-a>", "<Home>", { desc = "Emacs like home" })
--vim.keymap.set('c', '<C-e>', '<End>', { desc = 'Emacs like end' })
--vim.keymap.set('c', '<C-h>', '<BS>', { desc = 'Emacs like bs' })
vim.keymap.set("c", "<C-d>", "<Del>", { desc = "Emacs like del" })
vim.keymap.set("c", "<C-k>", function()
  local cmd = vim.fn.getcmdline()
  local pos = vim.fn.getcmdpos()
  vim.fn.setcmdline(string.sub(cmd, 1, pos - 1))
end, { desc = "Emacs like kill-line" })
