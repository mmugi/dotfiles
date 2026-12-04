-- Enable the cursor-related options listed in OPTIONS only in the active window.
-- Inactive windows hide them, but each window keeps its own values,
-- so :set, :setlocal, and :setglobal work the same as without this file.
--
-- How it works:
-- - An inactive window keeps its real values in w:hl_cursor_stash and has the
--   options turned off. The active window has its real values and no stash.
-- - Focus changes are checked on SafeState instead of WinEnter/WinLeave, so
--   switches made with noautocmd or inside autocmds are caught as well.
--   When focus has moved, or a window may be shown while inactive (a new
--   window, or one whose stash was put back), the window that was active and
--   every inactive non-floating window without a stash get stashed and hidden,
--   then the active window gets its stash back.
-- - Floating windows are hidden only after focus leaves them, because plugins
--   may show unfocused floats that rely on their own cursorline.
-- - Neovim saves window options with the buffer when it leaves a window or the
--   window closes, and restores them when the buffer is shown again. The stash
--   is put back before that happens, so hidden values are never saved.
-- - Setting an option in an inactive window updates its stash instead.

local OPTIONS = { "cursorcolumn", "cursorline" }

local active_window
local recheck_windows = false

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

local function unstash(win)
  vim.api.nvim_win_call(win, function()
    local stash = vim.w.hl_cursor_stash
    if stash then
      vim.w.hl_cursor_stash = nil
      apply(stash)
    end
  end)
end

local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

-- 隠していない非アクティブなウィンドウができたときに、次の SafeState で再チェックさせるために使う。
-- SafeState は、コマンドやマッピング、先行入力を処理し終えて、キー入力を待つ直前に発火し、
-- autocmd で前回と今のアクティブなウィンドウを比べてフォーカスの移動を判定する。
-- コマンドの途中で何度ウィンドウを移っても判定に利用されるのは最後のウィンドウだけなので、
-- :vsplit | wincmd p のように作ってすぐ戻る場合に移動判定されなくなる。
vim.api.nvim_create_autocmd("WinNew", {
  callback = function()
    recheck_windows = true
  end,
})

-- バッファがウィンドウから離れるとき、そのときのウィンドウの値がバッファに記憶され、
-- 次にそのバッファを開いたときに読み直される。隠したまま離れると隠した値（false）が記憶され、
-- 開き直したときにアクティブなのに隠れたままになるので、離れる直前に退避していた本当の値を
-- ウィンドウに戻しておく。隠したまま離れるのは、移った直後に SafeState より先にバッファを替えるとき
-- （nvim-tree の <CR> など）と非アクティブなウィンドウのバッファを win_execute() などで替えるとき。
-- BufLeave はどちらでも発火する。
vim.api.nvim_create_autocmd("BufLeave", {
  callback = function()
    unstash(vim.api.nvim_get_current_win())
    -- 非アクティブなウィンドウでは、値を戻したことで見えてしまうので次の SafeState で隠し直す。
    recheck_windows = true
  end,
})

-- ウィンドウが閉じるときも、表示していたバッファに値が記憶されるので、閉じる直前に戻す。
vim.api.nvim_create_autocmd("WinClosed", {
  callback = function(args)
    unstash(tonumber(args.match))
  end,
})

vim.api.nvim_create_autocmd("SafeState", {
  callback = function()
    local win = vim.api.nvim_get_current_win()
    -- フォーカスが移っておらず、隠し直すウィンドウもなければ何もしない。
    if win == active_window and not recheck_windows then
      return
    end
    recheck_windows = false
    -- 非アクティブなウィンドウの値を退避して隠す。退避済みのウィンドウはもう隠れているので飛ばす。
    -- フロートは、直前までアクティブだったものだけを対象にする。隠すのが入力待ちの直前なので、
    -- :tab split のように値を引き継いで作られるウィンドウには隠す前の値が引き継がれる。
    for _, w in ipairs(vim.api.nvim_list_wins()) do
      if
        w ~= win
        and not vim.w[w].hl_cursor_stash
        and (w == active_window or not is_float(w))
      then
        vim.api.nvim_win_call(w, function()
          vim.w.hl_cursor_stash = current_values()
          hide()
        end)
      end
    end
    active_window = win
    -- 今のウィンドウに退避していた値があれば戻す。
    local stash = vim.w.hl_cursor_stash
    if stash then
      vim.w.hl_cursor_stash = nil
      apply(stash)
    end
  end,
})

-- 非アクティブウィンドウのローカル値が変更されたとき、退避しているオプション値を
-- 変更した値で更新して隠し直す。:setglobal はローカル値を変えないので対象外。
vim.api.nvim_create_autocmd("OptionSet", {
  pattern = OPTIONS,
  callback = function(args)
    local stash = vim.w.hl_cursor_stash
    if not stash or vim.v.option_command == "setglobal" then
      return
    end
    stash[args.match] = vim.v.option_new
    vim.w.hl_cursor_stash = stash
    hide()
  end,
})
