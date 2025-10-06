" ftplugin/python.vim - Python-specific settings (No Python required)

if exists('b:did_python_autocomplete_ftplugin')
    finish
endif
let b:did_python_autocomplete_ftplugin = 1

" Ensure no Python integration
if has('python') || has('python3')
    " Explicitly disable Python omnifunc that might interfere
    setlocal omnifunc=""
endif

" Initialize our plugin
call python_autocomplete#init()

" Key mappings
if !exists('g:python_autocomplete_no_mappings')
    " Manual trigger
    inoremap <buffer> <silent> <C-Space> <C-X><C-O>
    inoremap <buffer> <silent> <C-@> <C-X><C-O>

    " Optional: trigger on dot (can be disabled)
    if get(g:, 'python_autocomplete_trigger_on_dot', 1)
        inoremap <buffer> <expr> . '.' . (col('.') > 1 ? "\<C-X>\<C-O>" : '')
    endif
endif

" Completion settings
setlocal completeopt=menu,menuone,noselect,noinsert
setlocal pumheight=15

" Disable any Python-based completion that might interfere
setlocal omnifunc=python_autocomplete#omni_complete
