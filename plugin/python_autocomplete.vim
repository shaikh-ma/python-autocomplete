" python_autocomplete.vim - Python autocompletion plugin (Pure Vimscript)
" Version: 1.1
" Author: Assistant

if exists('g:loaded_python_autocomplete')
    finish
endif
let g:loaded_python_autocomplete = 1

" Ensure we don't accidentally trigger Python
if !has('eval')
    echohl ErrorMsg
    echomsg 'Python Autocomplete: This plugin requires Vim with +eval feature'
    echohl None
    finish
endif

" Default configuration
if !exists('g:python_autocomplete_enabled')
    let g:python_autocomplete_enabled = 1
endif

if !exists('g:python_autocomplete_trigger_length')
    let g:python_autocomplete_trigger_length = 2
endif

if !exists('g:python_autocomplete_max_suggestions')
    let g:python_autocomplete_max_suggestions = 20
endif

if !exists('g:python_autocomplete_auto_trigger')
    let g:python_autocomplete_auto_trigger = 1
endif

" Commands
command! -nargs=0 PyACEnable call python_autocomplete#enable()
command! -nargs=0 PyACDisable call python_autocomplete#disable()
command! -nargs=0 PyACToggle call python_autocomplete#toggle()
command! -nargs=0 PyACStatus call python_autocomplete#status()

" Ensure no Python integration is used
set omnifunc=""
