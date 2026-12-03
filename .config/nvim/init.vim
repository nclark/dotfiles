  if &compatible
  set nocompatible
endif

set encoding=utf8

source ~/.config/nvim/plugins.vim

let mapleader=";"
filetype on
filetype indent on
filetype plugin on
syntax on

set termguicolors
set background=dark
colorscheme PaperColor

set showcmd
set ruler
set textwidth=100
set formatoptions-=t " turn off autowarp. !!fmt for life
set number
set noeb vb t_vb= "die in a fire, visual bell
set tabstop=2
set shiftwidth=2
set expandtab
set cursorline

" folding - http://www.linode.com/wiki/index.php/Vim_Tutorial
set foldenable
set foldmethod=indent
set foldlevel=100
set foldopen-=undo
set foldminlines=0

" autosave
autocmd BufLeave,FocusLost * silent! wall

" source neovim config when it changes
augroup AutoCommands
  autocmd BufWritePost ~/.config/nvim/init.vim source ~/.config/nvim/init.vim
  autocmd BufWritePost ~/.config/nvim/plugins.vim source ~/.config/nvim/plugins.vim
  autocmd BufWritePost ~/.config/nvim/keymap.vim source ~/.config/nvim/keymap.vim
  autocmd BufWritePost ~/.config/nvim/ftkeymap.vim source ~/.config/nvim/ftkeymap.vim
  autocmd BufWritePost ~/.config/nvim/lua/lsp_setup.lua luafile ~/.config/nvim/lua/lsp_setup.lua
  autocmd BufWritePost ~/.config/nvim/vimwiki.vim source ~/.config/nvim/vimwiki.vim
augroup END

" WIP - autowrap markdow files
" au BufRead, BufNewFile *.md setlocal tw=72 fo=cqt wm=0

source ~/.config/nvim/keymap.vim
source ~/.config/nvim/ftkeymap.vim

lua require('lsp_setup')

" Load todo.txt plugin for todo files
autocmd BufRead,BufNewFile,BufEnter todo.txt,defer.txt,archive.txt lua dofile(vim.fn.expand('~/.config/nvim/ftplugin/todo.lua'))


" firenvim: neovim inside browser text boxes
" the browser extension reads this on startup, so it must be set unconditionally.
" takeover 'always' = every <textarea> becomes nvim. Press <C-e> in the browser to toggle manually.
let g:firenvim_config = {
  \ 'globalSettings': { 'alt': 'all' },
  \ 'localSettings': {
  \   '.*': { 'cmdline': 'neovim', 'priority': 0, 'selector': 'textarea', 'takeover': 'always' },
  \ }
  \ }
if exists('g:started_by_firenvim')
  set guifont=Menlo:h16
  set laststatus=0
  set nonumber
  set textwidth=0
  let g:airline#extensions#tabline#enabled = 0
  " ;z = grow the frame to ~most of the browser window. :q or ;Z shrinks back.
  nnoremap <leader>z :set lines=45 columns=180<CR>
  nnoremap <leader>Z :set lines=12 columns=80<CR>
  " ;h = hide the frame and hand focus back to the page (refocus the box to bring it back)
  nnoremap <leader>h :call firenvim#hide_frame()<CR>
  " sync buffer back to the page on every write (autosave already runs on FocusLost)
  au TextChanged * ++nested write
  au TextChangedI * ++nested write
endif

" GhostText (nvim-ghost): server on port 4001 starts with every terminal nvim.
" Never run it inside firenvim frames -- they'd fight over the port.
if exists('g:started_by_firenvim')
  let g:nvim_ghost_disabled = 1
endif
let g:nvim_ghost_super_quiet = 1
augroup nvim_ghost_user_autocommands
  au!
  au User *github.com,*gitlab.com,*stackoverflow.com,*reddit.com,*trello.com setfiletype markdown
augroup END
