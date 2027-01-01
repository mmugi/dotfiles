#!/usr/bin/env bash
#
# Tests for lib/bash/escseq.sh.
#
#   bash test/lib/bash/escseq.sh

set -ueo pipefail

DOTFILES_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
export DOTFILES_PATH

# 出力を安定させる。色の有無はテスト内で TERMCAP_COLOR_MODE で切り替える。
# NO_COLOR は TERMCAP_COLOR_MODE より優先されるため、実行環境の値を持ち込まない。
export TERMCAP_COLOR_MODE=never
unset NO_COLOR

# shellcheck source=/dev/null
source "${DOTFILES_PATH}/test/helper.sh"
# shellcheck source=/dev/null
source "${DOTFILES_PATH}/lib/bash/import.sh"
import escseq

check 'escseq::sgr --bold' \
  "$(printf '\033[1m')" "$(escseq::sgr --bold)"

check 'escseq::sgr 真彩色(16進)' \
  "$(printf '\033[38;2;255;0;0m')" "$(escseq::sgr --fg-tc '#ff0000')"

check 'escseq::sgr 真彩色(R:G:B)' \
  "$(printf '\033[38;2;255;0;0m')" "$(escseq::sgr --fg-tc '255:0:0')"

# 前景と背景の違いは先頭のコードだけ。表から引く値を取り違えると入れ替わる。
check 'escseq::sgr 背景の真彩色' \
  "$(printf '\033[48;2;0;0;255m')" "$(escseq::sgr --bg-tc '#0000ff')"

check 'escseq::sgr 8bit色' \
  "$(printf '\033[38;5;42m')" "$(escseq::sgr --fg-256 42)"

check 'escseq::sgr 引数なしはreset' \
  "$(printf '\033[0m')" "$(escseq::sgr)"

check_rc 'escseq::sgr 不正オプションは失敗する' 1 escseq::sgr --nosuchoption
check_rc 'escseq::sgr 不正な16進は失敗する' 1 escseq::sgr --fg-tc 'zzzzzz'
check_rc 'escseq::sgr 引数不足は失敗する' 1 escseq::sgr --fg-tc

# 回帰: escseq::sgr が呼び出し側の IFS を破壊しない
_ifs_before="$IFS"
escseq::sgr --bold >/dev/null
check 'escseq::sgr が IFS を保つ' "$(printf '%q' "$_ifs_before")" "$(printf '%q' "$IFS")"

finish
