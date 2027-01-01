# shellcheck shell=sh
#
# Shared helpers for the test scripts. Not a test itself: each test sources
# this file, calls the check functions, and ends with finish.
#
# Written in POSIX sh because test/deploy.sh also runs under dash.

# テスト対象が読む環境変数を消し、実行環境の値で結果が変わらないようにする。
# テストで使う値は、このファイルを読み込んだあとに設定すること。
for _name in $(env | sed -nE \
  's/^((LOG|MSG_PREFIX|TERMCAP)[A-Z0-9_]*|DOTFILES_(BRANCH|IGNOREFILE|IMPORT_PATH)|NO_COLOR|GIT_(DIR|WORK_TREE|INDEX_FILE))=.*/\1/p')
do
  unset "$_name"
done

_tests=0
_failed=0
_esc=$(printf '\033')

_show() {
  # 失敗の表示で端末の色が変わらないよう、ESC を文字にして出す。
  printf '%s\n' "$1" | sed "s/${_esc}/\\\\033/g"
}

check() {
  # usage: check <説明> <期待値> <実際値>
  _tests=$(( _tests + 1 ))
  if [ "$2" = "$3" ]; then
    printf 'ok   %d - %s\n' "$_tests" "$1"
  else
    _failed=$(( _failed + 1 ))
    printf 'FAIL %d - %s\n      expected: [%s]\n      actual:   [%s]\n' \
      "$_tests" "$1" "$(_show "$2")" "$(_show "$3")"
  fi
}

check_rc() {
  # usage: check_rc <説明> <期待する終了コード> <コマンド...>
  _desc="$1"
  _expected="$2"
  shift 2
  _rc=0
  "$@" >/dev/null 2>&1 || _rc=$?
  check "$_desc" "$_expected" "$_rc"
}

check_match() {
  # usage: check_match <説明> <含まれるべき文字列> <実際の出力>
  case "$3" in
    *"$2"*) check "$1" 'match' 'match' ;;
    *)      check "$1" "…${2}… を含む" "$3" ;;
  esac
}

check_nomatch() {
  # usage: check_nomatch <説明> <含まれてはいけない文字列> <実際の出力>
  case "$3" in
    *"$2"*) check "$1" "…${2}… を含まない" "$3" ;;
    *)      check "$1" 'match' 'match' ;;
  esac
}

finish() {
  # 結果をまとめて終了する。テストの最後に呼ぶ。
  printf '\n'
  if [ "$_failed" -ne 0 ]; then
    printf '%d/%d failed\n' "$_failed" "$_tests"
    exit 1
  fi
  printf 'all %d tests passed\n' "$_tests"
  exit 0
}
