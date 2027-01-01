#!/usr/bin/env bash
#
# Tests for lib/bash/cmd.sh.
#
#   bash test/lib/bash/cmd.sh

set -ueo pipefail

DOTFILES_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
export DOTFILES_PATH

# shellcheck source=/dev/null
source "${DOTFILES_PATH}/test/helper.sh"

# 出力を安定させる。色の有無はテスト内で TERMCAP_COLOR_MODE で切り替える。
export TERMCAP_COLOR_MODE=never

# shellcheck source=/dev/null
source "${DOTFILES_PATH}/lib/bash/import.sh"
import cmd theme
theme::load

check_rc 'cmd::check 存在するコマンド' 0 cmd::check bash
check_rc 'cmd::check 存在しないコマンド' 1 cmd::check __no_such_command__
check_rc 'cmd::check 引数なしは失敗する' 1 cmd::check
check_rc 'cmd::check 引数が多いと失敗する' 1 cmd::check bash sh

# 見つからないことは戻り値だけでなく表示でも知らせる。
check 'cmd::check は not found を知らせる' '1' \
  "$(cmd::check __no_such_command__ 2>&1 | grep -c 'command not found')"

# 回帰: cmd::check がグローバルな usage 関数を定義しない
cmd::check bash >/dev/null || true
check 'cmd::check が usage 関数を漏らさない' '' "$(declare -F usage 2>/dev/null || true)"

finish
