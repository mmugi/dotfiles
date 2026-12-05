vim.keymap.set({ "n", "x" }, "c", '"_c')
vim.keymap.set({ "n", "x" }, "C", '"_C')
vim.keymap.set({ "n", "x" }, "s", '"_s')
vim.keymap.set({ "n", "x" }, "S", '"_S')
vim.keymap.set({ "n", "x" }, "x", '"_x')
vim.keymap.set({ "n", "x" }, "X", '"_X')
vim.keymap.set("x", "p", "P")
vim.keymap.set("n", "<c-z>", "u", { desc = "Undo" })

vim.keymap.set("n", "<leader>n", "<cmd>tabnext<cr>")
vim.keymap.set("n", "<leader>p", "<cmd>tabprevious<cr>")
vim.keymap.set("n", "<leader><leader>", "<cmd>buffers<cr>")
vim.keymap.set("n", "<leader>c", "<cmd>set cursorcolumn!<cr>", { desc = "Toggle cursorcolumn" })
vim.keymap.set("n", "<esc><esc>", "<cmd>nohlsearch<cr>")
vim.keymap.set("n", "<c-g>", "2<c-g>", { desc = "Show file info with full path and buffer number" })

vim.keymap.set("x", "<c-c>", "y", { desc = "Copy" })
vim.keymap.set("x", "<c-r>", "P", { desc = "Replace with the clipboard" })
vim.keymap.set("n", "<leader>yp", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
end, { desc = "Copy the absolute path" })

vim.keymap.set("n", "<c-h>", "<cmd>wincmd h<cr>")
vim.keymap.set("n", "<c-j>", "<cmd>wincmd j<cr>")
vim.keymap.set("n", "<c-k>", "<cmd>wincmd k<cr>")
vim.keymap.set("n", "<c-l>", "<cmd>wincmd l<cr>")

-- 右・下にウィンドウがない場合は増減の符号を反転(端のウィンドウは動く境界線が逆になるため)。
local function resize_window_keys(direction)
  local vertical = direction == "left" or direction == "right"
  local step = (direction == "down" or direction == "right") and 2 or -2
  local has_next = vim.fn.winnr(vertical and "l" or "j") ~= vim.fn.winnr()
  return string.format(
    "<cmd>%sresize %+d<cr>",
    vertical and "vertical " or "",
    has_next and step or -step
  )
end
-- <c-w> のあと timeoutlen の間は <c-hjkl> でのリサイズを継続。
-- 最後に <Plug>(resize-window) を残して次のキーを待ち、来なければ <Nop> で終わる。
vim.keymap.set("n", "<Plug>(resize-window)", "<Nop>")
for direction, key in pairs({ left = "<c-h>", down = "<c-j>", up = "<c-k>", right = "<c-l>" }) do
  for _, prefix in ipairs({ "<c-w>", "<Plug>(resize-window)" }) do
    vim.keymap.set("n", prefix .. key, function()
      return resize_window_keys(direction) .. "<Plug>(resize-window)"
    end, { expr = true, remap = true })
  end
end

vim.keymap.set("i", "<esc>", function()
  return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<c-e>" or "<esc>"
end, { expr = true, desc = "Cancel the selected completion" })
vim.keymap.set("i", "<cr>", function()
  return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<c-y>" or "<cr>"
end, { expr = true, desc = "Accept the selected completion without newline" })

-- Neovim 既定の <Tab> にあるスニペットジャンプは上書きで消えるため、同じ判定をここに入れる。
vim.keymap.set("i", "<tab>", function()
  if vim.fn.pumvisible() == 0 and vim.snippet.active({ direction = 1 }) then
    return "<cmd>lua vim.snippet.jump(1)<cr>"
  end
  return "<c-n>"
end, { expr = true, desc = "Open or select next completion, or jump snippet" })
vim.keymap.set("i", "<s-tab>", function()
  if vim.fn.pumvisible() == 0 and vim.snippet.active({ direction = -1 }) then
    return "<cmd>lua vim.snippet.jump(-1)<cr>"
  end
  return "<c-p>"
end, { expr = true, desc = "Open or select previous completion, or jump snippet back" })

-- マッピングから送った <esc> はコマンドを実行してしまうため <c-c> で抜ける。
vim.keymap.set("c", "<esc>", function()
  return vim.fn.wildmenumode() == 1 and "<c-e>" or "<c-c>"
end, { expr = true, desc = "Close the completion" })
vim.keymap.set("c", "<cr>", function()
  return vim.fn.wildmenumode() == 1 and vim.fn.cmdcomplete_info().selected ~= -1 and "<c-y>"
    or "<cr>"
end, { expr = true, desc = "Accept the selected completion without executing" })

vim.keymap.set("c", "<c-w>", "<c-f>", { desc = "Open command line window" })
vim.keymap.set("c", "<c-b>", "<left>", { desc = "Emacs like left" })
vim.keymap.set("c", "<c-f>", "<right>", { desc = "Emacs like right" })
vim.keymap.set("c", "<c-a>", "<home>", { desc = "Emacs like home" })
--vim.keymap.set('c', '<c-e>', '<end>', { desc = 'Emacs like end' })
--vim.keymap.set('c', '<c-h>', '<bs>', { desc = 'Emacs like bs' })
vim.keymap.set("c", "<c-d>", "<del>", { desc = "Emacs like del" })
vim.keymap.set("c", "<c-k>", function()
  local cmd = vim.fn.getcmdline()
  local pos = vim.fn.getcmdpos()
  vim.fn.setcmdline(string.sub(cmd, 1, pos - 1))
end, { desc = "Emacs like kill-line" })
