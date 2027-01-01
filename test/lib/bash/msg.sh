#!/usr/bin/env bash
#
# Tests for lib/bash/msg.sh.
#
#   bash test/lib/bash/msg.sh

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
import msg theme
theme::load

check 'msg 基本出力' '[>] hello' "$(msg 'hello')"
check 'msg --no-prefix' 'hello' "$(msg --no-prefix 'hello')"
check 'msg -n は改行しない' '1' "$(( $(msg -n 'x' | wc -l) == 0 ? 1 : 0 ))"
check 'msg::ok のプレフィックス' '[^] done' "$(msg::ok 'done')"
check 'msg::error のプレフィックス' '[x] oops' "$(msg::error 'oops')"
check 'msg 空文字でもプロンプトは出る' '[>] ' "$(msg -- '')"

check 'msg::newline は改行だけ出す' '1' "$(msg::newline | wc -l | tr -d ' ')"
check '名前空間なしの newline は定義しない' '' "$(type -t newline 2>/dev/null || true)"

check_rc 'msg 不正オプションは失敗する' 1 msg --nosuchoption -- 'x'
check_rc 'msg --prefix の値が無ければ失敗する' 1 msg --prefix

# 本文は解釈しない。タグに見える文字列もそのまま出る。
check 'msg はタグを解釈しない' '[>] a <hl>b</hl> c' "$(msg 'a <hl>b</hl> c')"

# 回帰: 本文のバックスラッシュを解釈しない (printf %b をやめた)
check 'msg がバックスラッシュを保つ' \
  'path\with\backslash' "$(msg --no-prefix -- 'path\with\backslash')"
check 'msg が \n を改行にしない' 'a\nb' "$(msg --no-prefix -- 'a\nb')"
check 'msg が \\ を畳まない' 'a\\b' "$(msg --no-prefix -- 'a\\b')"

# プレフィックスは最初の行だけ。続く行は同じ幅の空白で揃える。
check 'プレフィックスは最初の行だけに付く' "$(printf '[>] a\n    b')" \
  "$(msg -- "$(printf 'a\nb')")"

# 字下げの幅はプレフィックスに追従する
check '字下げはプレフィックスの幅に合わせる' "$(printf '##### a\n      b')" \
  "$(msg --prefix='#####' -- "$(printf 'a\nb')")"

# --no-prefix では字下げもしない
check '--no-prefix では字下げもしない' "$(printf 'a\nb')" \
  "$(msg --no-prefix -- "$(printf 'a\nb')")"

# 色は呼び出し側が STYLE を埋めて組み立てる。色ありでしか確認できない
#   ため、ここだけテーマを読み直す。
TERMCAP_COLOR_MODE=always theme::load

_msg_rst="${STYLE[rst]}"
_msg_hl="${STYLE[msg_highlight]}"
_msg_normal="${STYLE[normal]}"
_msg_bold="${STYLE[bold]}"

# base style は行の頭に置く。本文は書き換えない。
check '行頭に base style を置く' "${_msg_normal}x${_msg_rst}" \
  "$(msg --no-prefix -- 'x')"

# 呼び出し側が埋めたスタイルはそのまま出る。rst は素直にリセットする
# (base style に戻す、といった書き換えはしない)。
check '呼び出し側のスタイルをそのまま通す' \
  "${_msg_normal}a ${_msg_hl}b${_msg_rst} c${_msg_rst}" \
  "$(msg --no-prefix -- "a ${_msg_hl}b${_msg_rst} c")"

# --base-style は行の頭に置くだけ。本文は書き換えない。
check '--base-style は行頭に置く' \
  "${STYLE[msg_ok]}x${_msg_rst}" \
  "$(msg --no-prefix --base-style='msg_ok' -- 'x')"

# --opt=value と --opt value は同じ結果になる。
check '--base-style=X と --base-style X が一致する' \
  "$(msg --no-prefix --base-style 'msg_ok' -- 'x')" \
  "$(msg --no-prefix --base-style='msg_ok' -- 'x')"
check '--prefix=X と --prefix X が一致する' \
  "$(msg --prefix '##' -- 'x')" "$(msg --prefix='##' -- 'x')"

# 値の区切りに = を使う形でも、-- 以降の本文は巻き込まない。
check '-- 以降の本文を分割しない' '1' "$(msg -- '--a=b' | grep -c -- '--a=b')"

# 回帰: 強調を base のスタイルで閉じるとリセットを通らないため、呼び出し側が
#   重ねた属性 (bold など) が残る。rst で閉じると一緒に落ちてしまう。
_msg_out="$(msg --no-prefix -- "${_msg_bold}a ${_msg_hl}b${_msg_normal} c")"
_msg_less="${_msg_out//${_msg_bold}/}"

check 'base で閉じれば重ねた属性が残る' '1' \
  "$(( (${#_msg_out} - ${#_msg_less}) / ${#_msg_bold} ))"
check 'base で閉じればリセットは行末だけ' '1' \
  "$(( $(printf '%s' "$_msg_out" | grep -oF "$_msg_rst" | wc -l | tr -d ' ') ))"

# 複数行でも行ごとに base style を置く。
check '行ごとに base style を置く' \
  "$(printf '%sa%s\n%sb%s' "$_msg_normal" "$_msg_rst" "$_msg_normal" "$_msg_rst")" \
  "$(msg --no-prefix -- "$(printf 'a\nb')")"

# msg::notice などが色を付けるのはプレフィックスだけ。本文は既定の base に
#   なるため、呼び出し側は戻り先 (normal) を知ったうえで組み立てられる。
check 'msg::notice が色を付けるのはプレフィックスだけ' \
  "${STYLE[msg_notice]}[~]${_msg_rst} ${_msg_normal}hello${_msg_rst}" \
  "$(msg::notice 'hello')"

# -R は行を組み立てたあとに囲むため、呼び出し側が本文へ埋めたシーケンスも
#   取りこぼさない。裸のまま残すと readline が表示幅に数えて位置がずれる。
_msg_count() { printf '%s' "$2" | tr -dc "$1" | wc -c | tr -d ' '; }

_msg_r="$(msg -n -R --no-prefix -- "a ${_msg_hl}b")"

check '-R が本文のシーケンスも囲む' \
  "$(_msg_count $'\033' "$_msg_r")" "$(_msg_count $'\x01' "$_msg_r")"
check '-R の SOH と STX が対になる' \
  "$(_msg_count $'\x01' "$_msg_r")" "$(_msg_count $'\x02' "$_msg_r")"
check '-R なしでは印を付けない' '0' \
  "$(_msg_count $'\x01' "$(msg -n --no-prefix -- "a ${_msg_hl}b")")"

theme::load

finish
