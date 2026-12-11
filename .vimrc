" nocompatible resets a few things when set
" so only set if needed
if &compatible
	set nocompatible
endif

" not for vim.tiny
if has("eval")
	syntax on		" syntax highlighting
endif

" presentation
set background=dark	" better colors for dark themes
set ruler		" show cursor position
set number		" show line numbers
set showmatch		" bracket matching
set t_Co=256		" no really we have colors here (for airline on certain platforms)
set notitle		" don't update the window title
" experimental

set tabstop=4 shiftwidth=4 softtabstop=4

" behaviour
set breakindent		" visual indenting
set linebreak		" do not visually break lines in the middle of words
set autoindent		" copy indenting from current line
set smartindent 	" smart indenting for coding
set autoread		" reloads file only if unmodified in vim
set belloff=all         " stop yelling at me
set wildmenu		" command line tab completion
set wildignorecase	" ignore case when tab completing paths
set whichwrap+=<,>,h,l	" allow moving to next line from the ends
set backspace=indent,eol,start	" 'normal' backspace behavior
set mouse=		" disable mouse/touch controls
set clipboard=		" unjoin from system clipboard on windows for consistent cross-platform behaviour
set viminfo+=!		" make sure it can save viminfo
set viminfo-=<50	" unlimited saved register size
set updatetime=1000	" swap / CursorHold more often
set confirm		" ask to save changes

" not for vim.tiny
if has("eval")

	" keep these files out of a OneDrive folder
	" for performance
	let s:vimDataDir = expand("~/.vim/")
	if s:vimDataDir =~? 'OneDrive' && !empty($LOCALAPPDATA)
		let s:vimDataDir = substitute($LOCALAPPDATA, '\\', '/', 'g') . '/vim/'
	endif

	let &viminfo .= ',n' . s:vimDataDir . 'viminfo'

	" these setting vars are comma delineated
	" which means any paths assigned to them need to have the commas escaped
	" you're right, commas should *never* be in your home dir
	" but some things cannot be controlled
	let s:vimDirCommaless=escape(s:vimDataDir, ',')
	let &undodir=s:vimDirCommaless . 'undodir'	" where to save undo history
	set undofile			" enable persistent undo
	let &backupdir=s:vimDirCommaless . 'backupdir'  " backups
	set backup
	let &directory=s:vimDirCommaless . 'swap'

	" swap in a comma escaped home dir into rtp
	" \V match as literal, not regex
	" \=escape insert literally
	let s:home=expand('~')
	if s:home =~ ','
		let &rtp = substitute(&rtp, '\V' . escape(s:home, '\'), '\=escape(s:home, ",")', 'g')
	endif
endif

" filenames can have space, comma, ampersand... sigh
set isfname+=32
set isfname+=38
set isfname+=44

" searching
set incsearch		" search as you type
set hlsearch		" highlight all search results
set magic		" special characters available in pattern matching
set ignorecase		" ignore case in searching
set smartcase		" only use case sensitive search when capitals are included in
set infercase		" infer completion case
set report=0		" always show 'x lines changed' messages
set commentstring=#%s	" default comment string, is changed downstream as needed

" performance improvment experiment
" set lazyredraw
" autocmd VimEnter * redraw!

" color tweaks
" fewer screaming colors
" designed to match with base16 Midnight Synth terminal theme
hi! TODO	ctermbg=green
" hi SpellRare	ctermbg=DarkMagenta
hi SpellLocal	ctermbg=235
hi SpellBad	ctermbg=240
" hi Search	cterm=reverse term=reverse gui=reverse ctermbg=none ctermfg=none
hi  Search	ctermfg=0 ctermbg=9 " cterm=reverse no longer works
hi! MatchParen	cterm=underline ctermbg=none ctermfg=none
hi! Error	ctermbg=darkred
hi! normal	ctermbg=none	" don't wipe out terminal backgrounds
hi! EndOfBuffer	ctermbg=none
hi! NonText	ctermbg=none
hi! link IncSearch Search
hi! link ErrorMsg Error

" spellcheck
set spellcapcheck=	" turn off capitalization check. too bad this doesn't exist for SpellLocal
set spellsuggest+=10	" limit spell suggest for small screens

" use tab to accept auto completions instead of ctrl+y
" matches visual studio
inoremap <expr> <Tab> pumvisible() ? "\<C-y>" : "\<Tab>"

" not for vim.tiny
if has("eval")
	" iterate over custom spellfiles
	let spellPaths = ''
	" glob isn't working with full paths under termux
	" keeping as a fallback
	if expand('~') =~? 'termux' && executable('find')
		let s:spellFileList = split(system('find "$HOME/.vim/spell" -type f -iname "*.add" | sort'), '\n')
	else
		let s:spellFileList = sort(glob(expand('~/.vim/spell') . '/*.add', 1, 1))
	endif

	call filter(s:spellFileList, 'filereadable(v:val)')

	" compile the file if needed
	for s:d in s:spellFileList
		if !filereadable(s:d . '.spl') || getftime(s:d) > getftime(s:d . '.spl')
			echo 'updated spell file: ' . fnamemodify(s:d, ':t:r')
			silent exec 'mkspell! ' . fnameescape(s:d)
		endif
	endfor

	" update the spell file setting
	if !empty(s:spellFileList)
		let &spellfile = join(map(copy(s:spellFileList), 'escape(v:val, ",")'), ',')
	endif

	" custom date insert command
	" accepts an integer date offset
	function DateStampFunc(...)
		let days = get(a:, 1, 0)
		let daySeconds = days * 24 * 60 * 60
		return strftime('%Y-%m-%d', ( localtime() + daySeconds ))
	endfunction

	function! GitAddMeFunc(bang)
		" write if changed
		:update

		if a:bang == 0
			" echo "regular add"
			Git add %:p
		else
			" echo "force add"
			Git add --force %:p
		endif
		" echo a:bang
	endfunction

	function BaShebang()
		" don't add a shebang to 
		" .bashrc, .bash_alias, etc
		if expand("%:t") =~ '^\.bash'
			return
		endif
		silent! ShebangInsert bash
	endfunction

	command -bar -nargs=? Date put =DateStampFunc(<args>)
	command RunMe update | !"%:p"
	" TODO: throws "too many args" when called more than once after writing changes on the first run
	command -bang GitAddMe :call GitAddMeFunc(<bang>0)

	function! Footnote() range
	  for lnum in range(a:firstline, a:lastline)
		let line = getline(lnum)
		let date = matchstr(line, '\<\d\{4}-\d\{2}-\d\{2}\>')
		if date !=# ''
		  call setline(lnum, line . '[^owh-' . date . ']')
		endif
	  endfor
	endfunction

	nnoremap <leader>f :call Footnote()<CR>
	vnoremap <leader>f :call Footnote()<CR>

	function! YankUrl()
	  let url = matchstr(expand('<cWORD>'), 'https\?://[^>)\]]*')
	  let b64 = substitute(system('base64 -w0', url), '\n', '', 'g')
	  call writefile(["\e]52;c;" . b64 . "\x07"], '/dev/tty', 'b')
	endfunction
	nnoremap <leader>u :call YankUrl()<CR>

	" create some internal dirs if they don't exist
	" with support for multiple values
	" and escaped commas
	let s:dirsToMake=&undodir . ',' . &backupdir . ',' . &directory

	" split on comma not preceded by backslash
	for dir in split(s:dirsToMake, '\(\\\)\@<!,')
		" unescape the path
		let s:dir = substitute(dir, '\\,', ',', 'g')

		" mkdir if it doesn't exist
		if !isdirectory(s:dir)
			call mkdir(s:dir, "p")
		endif
	endfor
endif

if has('autocmd')
augroup FileTypeSpecificAutocommands
	au!

	" autocommand filetypes
	" makes sure these filetypes have appropriate syntax highlighting and comment chars
	autocmd BufNewFile,BufRead *.gitconfig_local set filetype=gitconfig
	autocmd BufNewFile,BufRead *.vimrc_local set filetype=vim
	autocmd BufNewFile,BufRead *.bash_* set filetype=bash
	autocmd BufNewFile,BufRead *.add set filetype=text
	autocmd BufNewFile,BufRead *.vssettings set filetype=xml
	autocmd BufNewFile,BufRead *.gui set filetype=xml
	autocmd BufNewFile,BufRead *.bqsql set filetype=sql
	autocmd BufNewFile,BufRead *.hlsl set filetype=c
	autocmd BufNewFile,BufRead *.MD set filetype=markdown " uppercase markdown is still markdown

	" don't prompt to save piped content
	autocmd StdinReadPost * set nomodified

	" guess / recognize piped json from starting and closing braces
	function! s:DetectJSON()
		if &filetype ==# ''
			let l:first = getline(1)
			let l:last  = getline('$')
			if l:first =~# '^\s*[{[]' && l:last =~# '[}\]]\s*$'
				setfiletype json
			endif
		endif
	endfunction

	autocmd StdinReadPost * call s:DetectJSON()

	" autocommand actions
	autocmd FileType cs setlocal tabstop=4 shiftwidth=4 softtabstop=4 expandtab
	autocmd FileType markdown,text setlocal keywordprg=dict
	autocmd Filetype markdown,text setlocal spell spelllang=en_us	" turn on spell check
	autocmd FileType text hi Search ctermfg=magenta " text theme is white, so reverse search colors make white cursor painful
	autocmd BufRead,BufNewFile ~/bin*/* silent! ShebangInsert bash
	" if this gets annoying, use a function with an "if filereadable(expand('%'))" test to check for newness
	" file type and BufNewFile autocommands cannot be combined
	autocmd FileType sh,python silent! ShebangInsert
	autocmd FileType bash call BaShebang()
	" create missing dirs
	autocmd BufWritePre * if !isdirectory(expand('<afile>:p:h')) | call mkdir(expand('<afile>:p:h'), 'p') | endif

	" doesn't work
	" autocmd FileChangedRO * echohl WarningMsg | echo "read-only file" | echohl None
	" works but disables the readonly flag entirely
	" autocmd! InsertEnter * if &readonly | set noreadonly | endif

augroup end

" auto reload vimrc on save
augroup myvimrc
	au!
	" using silent here as the update called in GitAddMeFunc causes this to throw an error
	au BufWritePost .vimrc silent! source $MYVIMRC
augroup END

endif " has('autocmd')

" github.com/junegunn/vim-plug
" run :PlugInstall / :PlugClean after changing plugin lists
if filereadable(expand("~/.vim/plug.vim"))
	" explicitly source plug
	" as auto plugin loading is broken on certain platforms
	source ~/.vim/plug.vim

	" plugins
	call plug#begin(s:vimDataDir . 'plugged')

	Plug 'tpope/vim-sensible'	" tpope's sensible defaults
	Plug 'tpope/vim-sleuth'		" hueristic file options
	Plug 'tpope/vim-eunuch',	{ 'on': ['Delete', 'Mkdir', 'SudoWrite']}
	Plug 'tomtom/tcomment_vim'	" gcc/gc to comment
	Plug 'vim-airline/vim-airline'	" fancy status line
	Plug 'vim-airline/vim-airline-themes'
	" Plug 'airblade/vim-gitgutter'	" git in the gutter, freezing on excessively large repos
	Plug 'mhinz/vim-signify'	" git in the gutter
	Plug 'tpope/vim-fugitive'	" git commands, namely :Git add
	Plug 'preservim/vim-markdown',	{ 'for': 'markdown' }
	Plug 'ycm-core/YouCompleteMe',	{ 'do': './install.py' }	" intellisense
	" Plug 'sirver/ultisnips'
	Plug 'jlcrochet/vim-razor',	{ 'for': 'razor' }
	Plug 'datamadsen/vim-compiler-plugin-for-dotnet', { 'for': ['cs', 'razor']}
	Plug 'tpope/vim-dispatch',	{ 'on': ['Make', 'Dispatch']} " async :Make
	" Plug 'sbdchd/vim-shebang'	" :ShebangInsert
	Plug 'buckmanc/vim-shebang',	{ 'branch': 'blank_line_dev', 'on': 'ShebangInsert' }
	Plug 'glensc/vim-syntax-lighttpd', { 'for': 'lighttpd' }
	Plug 'isobit/vim-caddyfile', { 'for': 'caddyfile' }
	" TODO limit ale scope to certain categories somehow
	" Plug 'dense-analysis/ale'
	Plug 'christoomey/vim-titlecase' " gzz to title case current line, or gz and a motion

	call plug#end()


	" airline config
	set noshowmode			" airline shows mode
	" let g:airline_theme='simple' " works well enough with differing terminal themes
	" let g:airline_theme='distinguished'
	" let g:airline_theme='minimalist' " real good but a little hard to read
	" let g:airline_theme='monochrome' " as simple as it gets
	let g:airline_theme='raven'
	" explicit extension paths for systems with slow file system scans
	let g:airline_extensions = ['quickfix', 'term', 'branch', 'fugitiveline', 'whitespace', 'wordcount', 'keymap', 'searchcount']
	let g:airline_powerline_fonts = 1
	" let g:airline#extensions#tabline#formatter = 'unique_tail_improved'
	let g:airline#extensions#tabline#formatter = 'unique_tail'
	let g:airline_section_c_only_filename = 1

	let g:airline_detect_spell=0
	let g:airline_skip_empty_sections = 1
	let g:airline_section_z = '%p%%%'
	let g:airline#extensions#hunks#enabled=0	" turn off changes, leave only branch name in section b
	let g:airline_whitespace_checks= [ 'indent', 'trailing', 'mixed-indent-file', 'conflicts' ]
	" fix airline delay on mode change
	" affects gcc command
	" set timeoutlen=500

	" < 80 mobile landscape
	" < 40 mobile portrait
	let g:airline#extensions#default#section_truncate_width = {
	\ 'a': 0,
	\ 'b': 80,
	\ 'c': 0,
	\ 'x': 40,
	\ 'z': 80,
	\ 'warning': 40,
	\ 'error': 40,
	\ 'wordcount': 0,
	\ }

	let g:airline#extensions#default#layout = [
	\ [ 'a', 'b', 'c' ],
	\ [ 'x', 'y', 'z', 'error', 'warning' ]
	\ ]

	" gitgutter/signify config
	" wipe the conspicuous colors from the gutter
	hi LineNr	ctermfg=darkblue
	hi SignColumn	ctermbg=NONE cterm=NONE guibg=NONE gui=NONE
	hi! DiffChange	ctermfg=darkmagenta ctermbg=none
	hi! link DiffAdd DiffChange
	hi! link DiffDelete DiffChange

	" let g:gitgutter_diff_args = '-w'  " ignore whitespace changes
	let g:signify_sign_change = '~'
	let g:signify_vcs_cmds = {
				\ 'git': 'git diff -w --no-color --no-ext-diff -U0 -- %f' }

	" ycm config
	" let g:ycm_auto_hover="
	" aggressively trigger semantic completion
	" let g:ycm_semantic_triggers =  {
	" 			\   'c,cs,cpp,objc': [ 're!\w{3}', '_' ],
	" 			\ }

	" misc/obvi config
	let g:vim_markdown_folding_disabled = 1
	let g:dotnet_compiler_errors_only = 1
	" let g:plug_window = '0tabnew'
	let g:plug_window = 'enew'

	" ycm suggested ultisnips remappings
	" UltiSnips triggering :
	"  - ctrl-j to expand
	"  - ctrl-j to go to next tabstop
	"  - ctrl-k to go to previous tabstop
	" let g:UltiSnipsExpandTrigger = '<C-j>'
	" let g:UltiSnipsJumpForwardTrigger = '<C-j>'
	" let g:UltiSnipsJumpBackwardTrigger = '<C-k>'

	let g:shebang#blank_line = 1
	let g:shebang#shebangs = {
				\ 'sh': '#!/usr/bin/env bash',
				\ 'termux': '#!/data/data/com.termux/files/usr/bin/bash',
				\ 'pwsh':	'#!/usr/bin/env pwsh',
				\ 'powershell':	'#!/usr/bin/env pwsh',
				\ 'ps1':	'#!/usr/bin/env pwsh',
				\ }
	" let g:ale_linters = {
	"     \ 'markdown': ['harper'],
	"     \ 'text': ['harper'],
	"     \}
	" let g:ale_markdown_harper_config = {
	" \   'harper-ls': {
	" \       'diagnosticSeverity': 'warning',
	" \       'dialect': 'American',
	" \       'linters': {
	" \           'SpellCheck': v:false,
	" \           'SentenceCapitalization': v:true,
	" \           'RepeatedWords': v:true,
	" \           'LongSentences': v:true,
	" \           'AnA': v:true,
	" \           'Spaces': v:true,
	" \           'SpelledNumbers': v:false,
	" \           'WrongQuotes': v:false,
	" \       },
	" \   },
	" \}
endif " vim-plug exists

" default position restoration from /etc/vim/vimrc
" au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif

" the below is the position restoration stolen from /etc/vim
" via git for Windows (git-extra/vimrc)
"
" Only do this part when compiled with support for autocommands.
if has("autocmd")
augroup gfwPositionRestore
    au!

    " Set UTF-8 as the default encoding for commit messages
    autocmd BufReadPre COMMIT_EDITMSG,MERGE_MSG,git-rebase-todo setlocal fileencoding=utf-8

    " Remember the positions in files with some git-specific exceptions"
    autocmd BufReadPost *
      \ if line("'\"") > 0 && line("'\"") <= line("$")
      \           && &filetype !~# 'commit\|gitrebase'
      \           && expand("%") !~ "ADD_EDIT.patch"
      \           && expand("%") !~ "addp-hunk-edit.diff" |
      \   exe "normal! g`\"" |
      \ endif

      autocmd BufNewFile,BufRead *.patch set filetype=diff

      autocmd Filetype diff
      \ highlight WhiteSpaceEOL ctermbg=red |
      \ match WhiteSpaceEOL /\(^+.*\)\@<=\s\+$/
augroup end
endif " has("autocmd")

if filereadable(expand('~/.vimrc_local'))
	source ~/.vimrc_local
endif
