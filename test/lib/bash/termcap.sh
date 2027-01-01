#!/usr/bin/env bash
#
# Tests for lib/bash/termcap.sh.
#
#   bash test/lib/bash/termcap.sh

set -ueo pipefail

DOTFILES_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
export DOTFILES_PATH

# shellcheck source=/dev/null
source "${DOTFILES_PATH}/test/helper.sh"

# 出力を安定させる。色の有無はテスト内で TERMCAP_COLOR_MODE で切り替える。
export TERMCAP_COLOR_MODE=never

# shellcheck source=/dev/null
source "${DOTFILES_PATH}/lib/bash/import.sh"
import termcap

check_rc 'TERMCAP_COLOR_MODE=never で色なし' 1 termcap::is_color_supported 1
check_rc 'TERMCAP_COLOR_MODE=always で色あり' 0 \
  env TERMCAP_COLOR_MODE=always bash -c \
    "source '${DOTFILES_PATH}/lib/bash/import.sh'; import termcap; termcap::is_color_supported 1"

finish
