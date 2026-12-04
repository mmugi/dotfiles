-- Enable the cursor-related options listed in OPTIONS only in the active window.
-- Inactive windows hide them, but each window keeps its own values,
-- so :set, :setlocal, and :setglobal work the same as without this file.

local OPTIONS = { "cursorcolumn", "cursorline" }

local previous_window_values

local function current_values()
  local values = {}
  for _, name in ipairs(OPTIONS) do
    values[name] = vim.opt_local[name]:get()
  end
  return values
end

local function hide()
  for _, name in ipairs(OPTIONS) do
    vim.opt_local[name] = false
  end
end

local function apply(values)
  for _, name in ipairs(OPTIONS) do
    vim.opt_local[name] = values[name]
  end
end

-- ウィンドウからフォーカスが外れるときに、ローカル値を退避して隠す。
vim.api.nvim_create_autocmd("WinLeave", {
  callback = function()
    previous_window_values = current_values()
    vim.w.hl_cursor_stash = previous_window_values
    hide()
  end,
})

-- ウィンドウにフォーカスされたときに、退避していた値を適用する。
-- :tab split のように、オプション値を引き継いで作られるウィンドウは、
-- 直前のウィンドウの隠す前の値を引き継ぐ。
vim.api.nvim_create_autocmd("WinEnter", {
  callback = function()
    local values = vim.w.hl_cursor_stash or previous_window_values
    vim.w.hl_cursor_stash = nil
    if values then
      apply(values)
    end
  end,
})

-- autocmd の中でウィンドウのフォーカスを移動する場合は WinEnter を発火させないので、
-- 退避した値が戻らない。このパターンを入力待ちで拾う。
vim.api.nvim_create_autocmd("SafeState", {
  callback = function()
    local stash = vim.w.hl_cursor_stash
    if stash then
      vim.w.hl_cursor_stash = nil
      apply(stash)
    end
  end,
})

-- 非アクティブウィンドウのローカル値が変更されたとき、退避しているオプション値を
-- 変更した値で更新して隠し直す。
-- :setglobal はローカル値を変えないので対象外。
vim.api.nvim_create_autocmd("OptionSet", {
  pattern = OPTIONS,
  callback = function(args)
    local stash = vim.w.hl_cursor_stash
    if not stash or vim.v.option_command == "setglobal" then
      return
    end
    stash[args.match] = vim.v.option_new
    vim.w.hl_cursor_stash = stash
    vim.opt_local[args.match] = false
  end,
})

-- 非アクティブウィンドウのバッファ切り替えが発生したときに、
-- 退避しているオプション値を、読み直されたローカル値で更新して隠し直す。
vim.api.nvim_create_autocmd("BufWinEnter", {
  callback = function()
    if vim.w.hl_cursor_stash then
      vim.w.hl_cursor_stash = current_values()
      hide()
    end
  end,
})
