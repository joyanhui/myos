" Single-file Vim config: no plugins, no downloads, no network access; optional external tools only enhance their own feature.
set nocompatible
let mapleader = " "
let maplocalleader = "\\"
set number relativenumber signcolumn=yes termguicolors
set expandtab shiftwidth=2 tabstop=2 softtabstop=2 smartindent autoindent
set nowrap sidescrolloff=8 scrolloff=4
set ignorecase smartcase incsearch hlsearch
set mouse=a clipboard=
set undofile undolevels=10000 noswapfile nobackup
set hidden confirm
set timeoutlen=1000 ttimeoutlen=10 updatetime=200
set wildmenu wildmode=longest:full,full wildoptions=pum
set completeopt=menu,menuone,noselect pumheight=10
set laststatus=2 showtabline=1 splitbelow splitright
set fillchars=foldopen:▾,foldclose:▸,foldsep:│,vert:│
set list listchars=tab:»\ ,trail:·,nbsp:␣
set foldmethod=indent foldlevel=99 foldcolumn=1
let &t_SI = "\e[6 q"
let &t_EI = "\e[2 q"
let &t_SR = "\e[4 q"
syntax enable
filetype plugin indent on
highlight Normal guibg=NONE guifg=#cdd6f4
highlight Comment guifg=#7f849c gui=italic
highlight Keyword guifg=#cba6f7
highlight Statement guifg=#cba6f7
highlight String guifg=#a6e3a1
highlight Number guifg=#fab387
highlight Function guifg=#89b4fa
highlight Type guifg=#f9e2af
highlight Identifier guifg=#cdd6f4
highlight Operator guifg=#89dceb
highlight LineNr guifg=#6c7086
highlight CursorLine guibg=#313244
highlight CursorLineNr guifg=#f5c2e7 gui=bold
highlight Visual guibg=#45475a
highlight Search guibg=#f9e2af guifg=#1e1e2e
highlight IncSearch guibg=#fab387 guifg=#1e1e2e
highlight Pmenu guibg=#313244 guifg=#cdd6f4
highlight PmenuSel guibg=#89b4fa guifg=#1e1e2e
highlight StatusLine guibg=#313244 guifg=#cdd6f4
highlight StatusLineNC guibg=#1e1e2e guifg=#6c7086
highlight TabLine guibg=#1e1e2e guifg=#6c7086
highlight TabLineSel guibg=#313244 guifg=#cdd6f4
highlight VertSplit guifg=#45475a
highlight Folded guibg=#313244 guifg=#a6adc8
highlight ErrorMsg guifg=#f38ba8
highlight WarningMsg guifg=#f9e2af
set statusline=%f\ %m%r%h%w%=%y\ %l:%c\ %p%%
nnoremap <leader>e :Lexplore<CR>
nnoremap <leader>E :Lexplore %:p:h<CR>
nnoremap <leader>ff :call FindFiles()<CR>
nnoremap <leader><space> :call FindFiles()<CR>
nnoremap <leader>/ :call SearchText()<CR>
nnoremap <C-/> :botright terminal<CR>
nnoremap <C-_> :botright terminal<CR>
tnoremap <C-/> <C-\><C-n>:hide<CR>
nnoremap <leader>gg :call FloatTerm('lazygit')<CR>
nnoremap <leader>fy :call Yazi()<CR>
nnoremap <leader>bd :bdelete<CR>
nnoremap <leader>bb :buffer #<CR>
nnoremap <S-h> :bprevious<CR>
nnoremap <S-l> :bnext<CR>
nnoremap <leader>qq :qa<CR>
nnoremap <leader>w :write<CR>
nnoremap <C-s> :write<CR>
inoremap <C-s> <Esc>:write<CR>a
vnoremap <C-s> <Esc>:write<CR>
nnoremap <C-A-Left> :vertical resize -2<CR>
nnoremap <C-A-Right> :vertical resize +2<CR>
nnoremap <leader>cf :call FormatFile()<CR>
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <C-Left> <C-w>h
nnoremap <C-Down> <C-w>j
nnoremap <C-Up> <C-w>k
nnoremap <C-Right> <C-w>l
nnoremap <leader>- <C-w>s
nnoremap <leader>\| <C-w>v
nnoremap <leader>wd <C-w>c
nnoremap j gj
nnoremap k gk
nnoremap <Esc> :nohlsearch<CR>
vnoremap < <gv
vnoremap > >gv
inoremap jk <Esc>
nnoremap <leader>y "+y
vnoremap <leader>y "+y
nnoremap <leader>p "+p
nnoremap <leader>P "+P
inoremap ( ()<Left>
inoremap [ []<Left>
inoremap { {}<Left>
inoremap " ""<Left>
inoremap ' ''<Left>
inoremap ` ``<Left>
function! FindFiles()
  if executable('rg')
    let l:files = systemlist('rg --files --hidden --glob !.git')
  else
    let l:files = glob('**/*', 0, 1)
  endif
  let s:found_files = l:files
  call popup_menu(l:files, {'callback': 'OpenFile', 'title': ' Find Files ', 'border': [], 'minwidth': 60})
endfunction
function! OpenFile(id, result)
  if a:result > 0
    execute 'edit ' . fnameescape(s:found_files[a:result - 1])
  endif
endfunction
function! SearchText()
  let l:query = input('Search: ')
  if empty(l:query) | return | endif
  if executable('rg')
    let l:cmd = 'rg --vimgrep --hidden --glob !.git ' . shellescape(l:query)
  else
    let l:cmd = 'grep -rn ' . shellescape(l:query) . ' .'
  endif
  cexpr system(l:cmd)
  copen
endfunction
function! Yazi()
  if !executable('yazi')
    echohl WarningMsg | echo 'yazi not found' | echohl None
    return
  endif
  let l:tmp = tempname()
  call FloatTerm('yazi --chooser-file=' . l:tmp)
  if filereadable(l:tmp)
    let l:path = readfile(l:tmp)
    if !empty(l:path) | execute 'edit ' . fnameescape(l:path[0]) | endif
  endif
endfunction
function! FormatFile()
  let l:tools = {'lua': 'stylua -', 'nix': 'nixfmt', 'sh': 'shfmt', 'fish': 'fish_indent'}
  let l:tool = get(l:tools, &filetype, '')
  if empty(l:tool) || !executable(split(l:tool)[0])
    return
  endif
  let l:view = winsaveview()
  execute '%!' . l:tool
  call winrestview(l:view)
endfunction
augroup zero_plus
  autocmd!
  autocmd BufWritePre * if &modifiable && &buftype ==# '' | call FormatFile() | endif
  autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line('$') | execute "normal! g'\"" | endif
  autocmd FocusGained * checktime
  autocmd FileType markdown,text setlocal wrap spell& conceallevel=2
  autocmd FileType json setlocal conceallevel=0
augroup END
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 25
let s:tree_dir = ''
let s:tree_items = []
let s:tree_hidden = 0
let s:tree_ignored = 0
function! ToggleTree(dir)
  for l:win in range(1, winnr('$'))
    if getbufvar(winbufnr(l:win), 'zero_tree', 0)
      execute l:win . 'wincmd c'
      return
    endif
  endfor
  let s:tree_dir = empty(a:dir) ? getcwd() : a:dir
  vertical topleft 30new
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted nonumber norelativenumber signcolumn=no foldcolumn=0
  let b:zero_tree = 1
  nnoremap <buffer> <CR> :call TreeOpen()<CR>
  nnoremap <buffer> l :call TreeOpen()<CR>
  nnoremap <buffer> h :call TreeUp()<CR>
  nnoremap <buffer> q :close<CR>
  nnoremap <buffer> R :call TreeRender()<CR>
  nnoremap <buffer> H :let s:tree_hidden = !s:tree_hidden \| call TreeRender()<CR>
  nnoremap <buffer> I :let s:tree_ignored = !s:tree_ignored \| call TreeRender()<CR>
  nnoremap <buffer> <2-LeftMouse> :call TreeOpen()<CR>
  call TreeRender()
endfunction
function! TreeRender()
  let s:tree_items = []
let s:tree_hidden = 0
let s:tree_ignored = 0
  let l:lines = [fnamemodify(s:tree_dir, ':t') . '/']
  for l:name in sort(readdir(s:tree_dir), {a, b -> isdirectory(s:tree_dir . '/' . a) == isdirectory(s:tree_dir . '/' . b) ? (a <# b ? -1 : 1) : (isdirectory(s:tree_dir . '/' . a) ? -1 : 1)})
    if l:name ==# '.git' | continue | endif
    if !s:tree_hidden && l:name[0] ==# '.' | continue | endif
    if !s:tree_ignored && system('git -C ' . shellescape(s:tree_dir) . ' check-ignore -q ' . shellescape(l:name) . '; echo $?') =~# '^0' | continue | endif
    let l:path = s:tree_dir . '/' . l:name
    let l:is_dir = isdirectory(l:path)
    call add(s:tree_items, [l:path, l:is_dir])
    let l:icons = {'go': '', 'lua': '', 'nix': '', 'md': '', 'json': '', 'toml': '', 'yaml': '', 'yml': '', 'sh': '', 'py': '', 'rs': '', 'zig': '', 'nim': '', 'html': '', 'css': '', 'js': '', 'ts': ''}
    let l:icon = l:is_dir ? '' : get(l:icons, fnamemodify(l:name, ':e'), '')
    call add(l:lines, l:icon . ' ' . l:name . (l:is_dir ? '/' : ''))
  endfor
  setlocal modifiable
  silent %delete _
  call setline(1, l:lines)
  setlocal nomodifiable
  for l:i in range(len(s:tree_items))
    let l:status = system('git -C ' . shellescape(s:tree_dir) . ' status --porcelain -- ' . shellescape(fnamemodify(s:tree_items[l:i][0], ':t')))
    let l:hl = l:status =~# '^??' ? 'String' : l:status =~# '^.M\|^M' ? 'WarningMsg' : l:status =~# 'D' ? 'ErrorMsg' : ''
    if !empty(l:hl)
      call prop_add(l:i + 2, 1, {'length': len(getline(l:i + 2)), 'type': 'zero_' . l:hl})
    endif
  endfor
endfunction
function! TreeOpen()
  let l:index = line('.') - 2
  if l:index < 0 || l:index >= len(s:tree_items) | return | endif
  let [l:path, l:is_dir] = s:tree_items[l:index]
  if l:is_dir
    let s:tree_dir = l:path
    call TreeRender()
  else
    wincmd l
    execute 'edit ' . fnameescape(l:path)
  endif
endfunction
function! TreeUp()
  let s:tree_dir = fnamemodify(s:tree_dir, ':h')
  call TreeRender()
endfunction
nnoremap <leader>e :call ToggleTree('')<CR>
nnoremap <leader>E :call ToggleTree(expand('%:p:h'))<CR>

function! FloatTerm(cmd)
  let l:buf = term_start(a:cmd, {'hidden': 1, 'term_finish': 'close'})
  call popup_create(l:buf, {'minwidth': float2nr(&columns * 0.9), 'minheight': float2nr(&lines * 0.9), 'border': [], 'title': ' ' . a:cmd . ' '})
endfunction

highlight ZeroGitNew guifg=#a6e3a1
highlight ZeroGitMod guifg=#f9e2af
highlight ZeroGitDel guifg=#f38ba8
call prop_type_add('zero_String', {'highlight': 'ZeroGitNew'})
call prop_type_add('zero_WarningMsg', {'highlight': 'ZeroGitMod'})
call prop_type_add('zero_ErrorMsg', {'highlight': 'ZeroGitDel'})
