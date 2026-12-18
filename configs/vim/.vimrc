" :options

" 24 multi-byte characters
" before any line with non-ascii characters, such as listchars
set encoding=utf-8
scriptencoding utf-8

" 2 moving around, searching and patterns
set incsearch
set nowrapscan
set ignorecase

" 4 displaying text
set list
set listchars=tab:>-,trail:-,extends:»,precedes:«,nbsp:%
set number

" 5 syntax, highlighting and spelling
filetype plugin indent on
syntax enable
set background=dark
set hlsearch
set cursorline
silent! colorscheme quiet
highlight Normal ctermbg=NONE
highlight CursorLine term=underline cterm=underline ctermbg=NONE gui=underline guibg=NONE
highlight CursorLineNr ctermbg=NONE guibg=NONE

" 6 multiple windows
set laststatus=2
set statusline=\ %F\ %m%r%h%w%=%{&fileencoding.'\ '}
set hidden
set splitbelow
set splitright

" 8 terminal
" do not use the kitty keyboard protocol: https://github.com/vim/vim/issues/11811
if exists('+keyprotocol')
  set keyprotocol=
  let &term = &term
endif

" 9 using the mouse
set mouse=a
" vim cannot tell that tmux supports sgr and stays at xterm, which reports no drags
if &term =~# '^tmux'
  set ttymouse=sgr
endif

" 11 messages and info
set showcmd
set noruler
set belloff=all

" 12 selecting text
set clipboard=unnamed,unnamedplus

" 13 editing text
set backspace=indent,eol,start
set nrformats=bin,hex
set completeopt=menu,menuone,noinsert
silent! set completeopt+=popup
silent! set completeopt+=fuzzy

" 14 tabs and indenting
set tabstop=4
set shiftwidth=2
set smarttab
set softtabstop=0
set expandtab
set autoindent

" 17 mapping
set ttimeout ttimeoutlen=50

" 20 command line editing
set wildmenu
silent! set wildmode=longest,full
silent! set wildoptions=pum
silent! set wildoptions+=fuzzy

" highlight trailing whitespace in normal file buffers
highlight default link ErrTrailingWhitespace Error
augroup vimrc_trailing_whitespace
  autocmd!
  autocmd BufEnter,BufWinEnter,WinEnter *
    \ execute &buftype == '' ? 'match ErrTrailingWhitespace /\s\+$/' : 'match none'
augroup END

" keymaps
let mapleader = "\<space>"
let maplocalleader = "\\"

nnoremap c "_c
nnoremap C "_C
nnoremap s "_s
nnoremap S "_S
nnoremap x "_x
nnoremap X "_X

xnoremap c "_c
xnoremap C "_C
xnoremap s "_s
xnoremap S "_S
xnoremap x "_x
xnoremap X "_X
xnoremap p P

nnoremap <silent> <esc><esc> :nohlsearch<cr>
nnoremap <c-g> 2<c-g>

nnoremap <silent> <leader>m
  \ :exec &mouse!="" ? "set mouse=" : "set mouse=a"<cr>
  \:let &number = &mouse != ''<cr>
  \:echo 'mouse:'.(&mouse!='' ? 'enabled' : 'disabled')<cr>

" in the wildmenu, <cr> only accepts the selection and stays in the command line
cnoremap <expr> <cr> wildmenumode() ? "\<c-y>" : "\<cr>"

" disabled: before 8.2.4551, mapping <esc> breaks keys sent as escape sequences, such as arrow keys
" in the wildmenu, <esc> only cancels the selection and stays in the command line
" <esc> sent from a mapping executes the command, so quit with <c-c>
"cnoremap <expr> <esc> wildmenumode() ? "\<c-e>" : "\<c-c>"

" emacs-like cursor movement and deletion in the command line
cnoremap <c-b> <left>
cnoremap <c-f> <right>
cnoremap <c-a> <home>
cnoremap <c-d> <del>
cnoremap <c-k> <c-\>estrpart(getcmdline(), 0, getcmdpos() - 1)<cr>
