if &compatible || exists('g:loaded_wsl_copy_paste')
  finish
endif

if !(has('unix') && exists('$WSLENV'))
  finish
endif
let g:loaded_wsl_copy_paste = 1

let s:keepcpo = &cpoptions
set cpoptions&vim

let s:sid = expand('<SID>')

" To send to clipboard {{{
if executable('clip.exe')
  " Operator function; the argument is the motion type, or visualmode() with
  " a second argument when called from Visual mode.
  function! s:SetClip(type, ...) abort
    let selection = &selection
    set selection=inclusive
    try
      " Register 9 is scratch, like in s:GetClip(); '+' is not always there.
      if a:0
        silent normal! gv"9y
      elseif a:type ==# 'line'
        silent normal! '[V']"9y
      elseif a:type ==# 'char'
        silent normal! `[v`]"9y
      else
        silent execute "normal! `[\<C-v>`]\"9y"
      endif
    finally
      let &selection = selection
    endtry

    " From https://stackoverflow.com/questions/44480829/how-to-copy-to-clipboard-in-vim-of-bash-on-windows/50281147#50281147
    call system('clip.exe', @9)
  endfunction

  " Return g@ to apply s:SetClip() to the following motion.
  function! s:Operator() abort
    let &operatorfunc = s:sid . 'SetClip'
    return 'g@'
  endfunction

  nnoremap <silent><expr> cy  <SID>Operator()
  nnoremap <silent><expr> cyy <SID>Operator() . '_'
  nnoremap <silent><expr> cY  <SID>Operator() . '$'
  xnoremap <silent>       Y   :<C-U>call <SID>SetClip(visualmode(), 1)<CR>
endif
" }}}

" To receive from clipboard {{{
if executable('pwsh.exe')
  let s:pwsh = 'pwsh.exe'
elseif executable('powershell.exe')
  let s:pwsh = 'powershell.exe'
endif

if exists('s:pwsh')
  let s:cmd = s:pwsh . ' -NoProfile -command '
        \ . shellescape('[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;Get-Clipboard')

  " Put the Windows clipboard into register 9; the clipboard register + fails!
  function! s:GetClip() abort
    " From https://superuser.com/questions/1291425/windows-subsystem-linux-make-vim-use-the-clipboard/1666502#1666502
    let clipboard = system(s:cmd)
    if v:shell_error
      echohl WarningMsg
      echomsg 'wsl-copy-paste: ' . s:pwsh . ' failed to read the clipboard'
      echohl None
      return 0
    endif
    let clipboard = substitute(clipboard, '\r\n', '\n', 'g')
    let clipboard = substitute(clipboard, '\n$', '', '')
    call setreg('9', clipboard)
    return 1
  endfunction

  " Paste with a:cmd (p or P) the Windows clipboard, a:count times.
  function! s:Paste(cmd, count, visual) abort
    if !s:GetClip()
      return
    endif
    execute 'normal! ' . (a:visual ? 'gv' : '') . (a:count ? a:count : '') . '"9' . a:cmd
    if !a:visual
      silent! call repeat#set('c' . a:cmd, a:count)
    endif
  endfunction

  nnoremap <silent> cp :<C-U>call <SID>Paste('p', v:count, 0)<CR>
  nnoremap <silent> cP :<C-U>call <SID>Paste('P', v:count, 0)<CR>
  xnoremap <silent> P  :<C-U>call <SID>Paste('p', 0, 1)<CR>
endif
" }}}

let &cpoptions = s:keepcpo
unlet s:keepcpo
