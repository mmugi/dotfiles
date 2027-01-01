#!/usr/bin/env bash
#
# Tests for lib/bash/theme.sh.
#
#   bash test/lib/bash/theme.sh

set -ueo pipefail

DOTFILES_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
export DOTFILES_PATH

# shellcheck source=/dev/null
source "${DOTFILES_PATH}/test/helper.sh"

# 出力を安定させる。色の有無はテスト内で TERMCAP_COLOR_MODE で切り替える。
export TERMCAP_COLOR_MODE=never

# shellcheck source=/dev/null
source "${DOTFILES_PATH}/lib/bash/import.sh"
import theme
theme::load

check_rc 'theme::load 既定テーマ' 0 theme::load
check_rc 'theme::load 存在しないテーマ' 1 theme::load nosuchtheme

# 回帰: 前回の内容が残らないよう nameref 経由でクリアされる
STYLE=( ['dummy']='x' )
theme::_apply_styles 1
check '前回のキーが残らない' '' "${STYLE[dummy]:-}"
# shellcheck disable=SC2154  # 定義されていないことを確認するテスト
check 'init_map というグローバル変数を作らない' '' "$(declare -p init_map 2>/dev/null || true)"

# 色が無効でもキーは揃える。欠けていると参照側が :- を書かないと set -u で落ちる。
check '色なしでもキーは揃う' '1' "$(( ${#STYLE[@]} > 0 ? 1 : 0 ))"
check '色なしでは値が空になる' '' "${STYLE[msg_highlight]}"

TERMCAP_COLOR_MODE=always theme::_apply_styles 1
check '色ありでは値が入る' '1' "$(( ${#STYLE[msg_highlight]} > 0 ? 1 : 0 ))"
theme::load

finish
