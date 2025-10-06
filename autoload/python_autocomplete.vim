" autoload/python_autocomplete.vim - Core functionality (Pure Vimscript)

if exists('g:loaded_python_autocomplete_autoload')
    finish
endif
let g:loaded_python_autocomplete_autoload = 1

let s:save_cpo = &cpo
set cpo&vim

" Disable any Python integration that might interfere
let s:python_disabled = 1

" Static completion databases (no Python required)
let s:python_keywords = [
    \ 'False', 'None', 'True', 'and', 'as', 'assert', 'async', 'await',
    \ 'break', 'class', 'continue', 'def', 'del', 'elif', 'else', 'except',
    \ 'finally', 'for', 'from', 'global', 'if', 'import', 'in', 'is',
    \ 'lambda', 'nonlocal', 'not', 'or', 'pass', 'raise', 'return',
    \ 'try', 'while', 'with', 'yield'
    \ ]

let s:python_builtins = [
    \ 'abs', 'all', 'any', 'ascii', 'bin', 'bool', 'bytearray', 'bytes',
    \ 'callable', 'chr', 'classmethod', 'compile', 'complex', 'delattr',
    \ 'dict', 'dir', 'divmod', 'enumerate', 'eval', 'exec', 'filter',
    \ 'float', 'format', 'frozenset', 'getattr', 'globals', 'hasattr',
    \ 'hash', 'help', 'hex', 'id', 'input', 'int', 'isinstance',
    \ 'issubclass', 'iter', 'len', 'list', 'locals', 'map', 'max',
    \ 'memoryview', 'min', 'next', 'object', 'oct', 'open', 'ord',
    \ 'pow', 'print', 'property', 'range', 'repr', 'reversed', 'round',
    \ 'set', 'setattr', 'slice', 'sorted', 'staticmethod', 'str', 'sum',
    \ 'super', 'tuple', 'type', 'vars', 'zip', '__import__'
    \ ]

let s:python_modules = {
    \ 'os': ['path', 'environ', 'getcwd', 'listdir', 'mkdir', 'rmdir', 'remove', 'rename'],
    \ 'sys': ['argv', 'exit', 'path', 'version', 'platform', 'stdout', 'stderr', 'stdin'],
    \ 'json': ['loads', 'dumps', 'load', 'dump'],
    \ 'time': ['sleep', 'time', 'strftime', 'strptime'],
    \ 'datetime': ['datetime', 'date', 'time', 'timedelta'],
    \ 'math': ['pi', 'e', 'sqrt', 'sin', 'cos', 'tan', 'log', 'exp'],
    \ 'random': ['random', 'randint', 'choice', 'shuffle', 'sample'],
    \ 're': ['match', 'search', 'findall', 'sub', 'split', 'compile'],
    \ 'collections': ['defaultdict', 'Counter', 'OrderedDict', 'namedtuple'],
    \ 'itertools': ['count', 'cycle', 'repeat', 'chain', 'combinations'],
    \ 'functools': ['reduce', 'partial', 'wraps', 'lru_cache'],
    \ }

let s:python_exceptions = [
    \ 'Exception', 'ArithmeticError', 'BufferError', 'LookupError',
    \ 'AssertionError', 'AttributeError', 'EOFError', 'FloatingPointError',
    \ 'ImportError', 'ModuleNotFoundError', 'IndexError', 'KeyError',
    \ 'KeyboardInterrupt', 'MemoryError', 'NameError', 'NotImplementedError',
    \ 'OSError', 'OverflowError', 'RecursionError', 'RuntimeError',
    \ 'StopIteration', 'SyntaxError', 'IndentationError', 'TabError',
    \ 'SystemError', 'SystemExit', 'TypeError', 'UnboundLocalError',
    \ 'UnicodeError', 'ValueError', 'ZeroDivisionError'
    \ ]

let s:common_methods = {
    \ 'string': ['upper', 'lower', 'strip', 'split', 'join', 'replace', 'find', 'startswith', 'endswith', 'format'],
    \ 'list': ['append', 'extend', 'insert', 'remove', 'pop', 'clear', 'index', 'count', 'sort', 'reverse'],
    \ 'dict': ['keys', 'values', 'items', 'get', 'pop', 'update', 'clear', 'copy'],
    \ 'file': ['read', 'write', 'readline', 'readlines', 'close', 'seek', 'tell', 'flush']
    \ }

" Initialize without Python
function! python_autocomplete#init()
    if !exists('b:python_autocomplete_initialized')
        let b:python_autocomplete_initialized = 1
        call s:setup_buffer()
    endif
endfunction

" Setup buffer - Pure Vimscript
function! s:setup_buffer()
    if !g:python_autocomplete_enabled
        return
    endif

    " Use our custom completion function
    setlocal omnifunc=python_autocomplete#omni_complete
    setlocal completefunc=python_autocomplete#complete_func

    " Setup autocommands for auto-triggering
    if g:python_autocomplete_auto_trigger
        augroup PythonAutocomplete
            autocmd! * <buffer>
            autocmd TextChangedI <buffer> call s:check_auto_trigger()
        augroup END
    endif
endfunction

" Main completion entry point
function! python_autocomplete#complete()
    let l:line = getline('.')
    let l:col = col('.') - 1
    let l:start_col = s:find_start_column(l:line, l:col)
    let l:base = strpart(l:line, l:start_col, l:col - l:start_col)

    if len(l:base) < g:python_autocomplete_trigger_length
        return ''
    endif

    let l:completions = s:get_all_completions(l:base, l:line, l:col)

    if empty(l:completions)
        return ''
    endif

    call complete(l:start_col + 1, l:completions)
    return ''
endfunction

" Omnifunc implementation
function! python_autocomplete#omni_complete(findstart, base)
    if a:findstart
        let l:line = getline('.')
        let l:col = col('.') - 1
        return s:find_start_column(l:line, l:col)
    else
        let l:line = getline('.')
        let l:col = col('.')
        return s:get_all_completions(a:base, l:line, l:col)
    endif
endfunction

" Complete function implementation
function! python_autocomplete#complete_func(findstart, base)
    return python_autocomplete#omni_complete(a:findstart, a:base)
endfunction

" Find start column for completion
function! s:find_start_column(line, col)
    let l:start = a:col
    while l:start > 0 && a:line[l:start - 1] =~# '\w'
        let l:start -= 1
    endwhile
    return l:start
endfunction

" Get all completions based on context
function! s:get_all_completions(base, line, col)
    let l:context = s:analyze_context(a:line, a:col)
    let l:completions = []

    " Add completions based on context
    if l:context.after_import
        call extend(l:completions, s:get_module_completions(a:base))
    elseif l:context.after_from_import
        call extend(l:completions, s:get_from_import_completions(a:base, l:context.module_name))
    elseif l:context.after_except
        call extend(l:completions, s:get_exception_completions(a:base))
    elseif l:context.after_dot
        call extend(l:completions, s:get_method_completions(a:base, l:context.object_type))
    else
        " General completions
        call extend(l:completions, s:get_keyword_completions(a:base))
        call extend(l:completions, s:get_builtin_completions(a:base))
        call extend(l:completions, s:get_buffer_completions(a:base))
    endif

    " Sort and limit
    call s:sort_completions(l:completions, a:base)

    if len(l:completions) > g:python_autocomplete_max_suggestions
        let l:completions = l:completions[:g:python_autocomplete_max_suggestions - 1]
    endif

    return l:completions
endfunction

" Analyze context without using Python
function! s:analyze_context(line, col)
    let l:context = {
        \ 'after_import': 0,
        \ 'after_from_import': 0,
        \ 'after_except': 0,
        \ 'after_dot': 0,
        \ 'module_name': '',
        \ 'object_type': 'unknown'
        \ }

    let l:line_to_cursor = strpart(a:line, 0, a:col)

    " Check for import context
    if l:line_to_cursor =~# '\<import\s\+\w*$'
        let l:context.after_import = 1
    elseif l:line_to_cursor =~# '\<from\s\+\(\w\+\)\s\+import\s\+\w*$'
        let l:context.after_from_import = 1
        let l:matches = matchlist(l:line_to_cursor, '\<from\s\+\(\w\+\)\s\+import\s\+\w*$')
        if !empty(l:matches)
            let l:context.module_name = l:matches[1]
        endif
    elseif l:line_to_cursor =~# '\<except\s\+\w*$'
        let l:context.after_except = 1
    elseif l:line_to_cursor =~# '\w\+\.\w*$'
        let l:context.after_dot = 1
        " Try to determine object type
        let l:matches = matchlist(l:line_to_cursor, '\(\w\+\)\.\w*$')
        if !empty(l:matches)
            let l:var_name = l:matches[1]
            let l:context.object_type = s:guess_object_type(l:var_name)
        endif
    endif

    return l:context
endfunction

" Guess object type from variable name (heuristic)
function! s:guess_object_type(var_name)
    if a:var_name =~# '\(str\|string\|text\|name\|msg\|message\)$'
        return 'string'
    elseif a:var_name =~# '\(list\|items\|arr\|array\)$'
        return 'list'
    elseif a:var_name =~# '\(dict\|data\|config\|settings\)$'
        return 'dict'
    elseif a:var_name =~# '\(file\|f\)$'
        return 'file'
    else
        return 'unknown'
    endif
endfunction

" Get keyword completions
function! s:get_keyword_completions(base)
    let l:completions = []
    for l:keyword in s:python_keywords
        if l:keyword =~# '^' . escape(a:base, '.*[]^$\\')
            call add(l:completions, {
                \ 'word': l:keyword,
                \ 'kind': 'k',
                \ 'menu': '[keyword]',
                \ 'info': 'Python keyword'
                \ })
        endif
    endfor
    return l:completions
endfunction

" Get builtin completions
function! s:get_builtin_completions(base)
    let l:completions = []
    for l:builtin in s:python_builtins
        if l:builtin =~# '^' . escape(a:base, '.*[]^$\\')
            call add(l:completions, {
                \ 'word': l:builtin,
                \ 'kind': 'f',
                \ 'menu': '[builtin]',
                \ 'info': 'Python built-in function'
                \ })
        endif
    endfor
    return l:completions
endfunction

" Get module completions
function! s:get_module_completions(base)
    let l:completions = []
    for l:module in keys(s:python_modules)
        if l:module =~# '^' . escape(a:base, '.*[]^$\\')
            call add(l:completions, {
                \ 'word': l:module,
                \ 'kind': 'm',
                \ 'menu': '[module]',
                \ 'info': 'Python standard library module'
                \ })
        endif
    endfor
    return l:completions
endfunction

" Get from-import completions
function! s:get_from_import_completions(base, module_name)
    let l:completions = []
    if has_key(s:python_modules, a:module_name)
        for l:item in s:python_modules[a:module_name]
            if l:item =~# '^' . escape(a:base, '.*[]^$\\')
                call add(l:completions, {
                    \ 'word': l:item,
                    \ 'kind': 'f',
                    \ 'menu': '[' . a:module_name . ']',
                    \ 'info': 'From ' . a:module_name . ' module'
                    \ })
            endif
        endfor
    endif
    return l:completions
endfunction

" Get exception completions
function! s:get_exception_completions(base)
    let l:completions = []
    for l:exception in s:python_exceptions
        if l:exception =~# '^' . escape(a:base, '.*[]^$\\')
            call add(l:completions, {
                \ 'word': l:exception,
                \ 'kind': 'x',
                \ 'menu': '[exception]',
                \ 'info': 'Python exception class'
                \ })
        endif
    endfor
    return l:completions
endfunction

" Get method completions
function! s:get_method_completions(base, object_type)
    let l:completions = []

    if has_key(s:common_methods, a:object_type)
        let l:methods = s:common_methods[a:object_type]
    else
        " Default to string methods if unknown
        let l:methods = s:common_methods['string']
    endif

    for l:method in l:methods
        if l:method =~# '^' . escape(a:base, '.*[]^$\\')
            call add(l:completions, {
                \ 'word': l:method,
                \ 'kind': 'm',
                \ 'menu': '[method]',
                \ 'info': 'Method for ' . a:object_type
                \ })
        endif
    endfor

    return l:completions
endfunction

" Get buffer completions
function! s:get_buffer_completions(base)
    let l:completions = []
    let l:words = {}
    let l:min_length = max([g:python_autocomplete_trigger_length, 3])

    " Collect words from buffer
    for l:lnum in range(max([1, line('.') - 100]), min([line('$'), line('.') + 100]))
        let l:line = getline(l:lnum)
        let l:start = 0
        while 1
            let l:match = matchstr(l:line, '\<\w\{' . l:min_length . ',}\>', l:start)
            if empty(l:match)
                break
            endif
            let l:start = stridx(l:line, l:match, l:start) + len(l:match)

            if l:match =~# '^' . escape(a:base, '.*[]^$\\') && l:match !=# a:base
                let l:words[l:match] = 1
            endif
        endwhile
    endfor

    for l:word in keys(l:words)
        call add(l:completions, {
            \ 'word': l:word,
            \ 'kind': 'v',
            \ 'menu': '[buffer]',
            \ 'info': 'Word from current buffer'
            \ })
    endfor

    return l:completions
endfunction

" Sort completions
function! s:sort_completions(completions, base)
    call sort(a:completions, function('s:compare_completions'))
endfunction

function! s:compare_completions(comp1, comp2)
    let l:word1 = a:comp1.word
    let l:word2 = a:comp2.word

    " Exact matches first
    if l:word1 ==# l:word2
        return 0
    endif

    " Case-sensitive prefix match
    return l:word1 <# l:word2 ? -1 : 1
endfunction

" Auto-trigger check
function! s:check_auto_trigger()
    if !g:python_autocomplete_enabled || pumvisible()
        return
    endif

    let l:line = getline('.')
    let l:col = col('.') - 1
    let l:start_col = s:find_start_column(l:line, l:col)
    let l:base = strpart(l:line, l:start_col, l:col - l:start_col)

    if len(l:base) >= g:python_autocomplete_trigger_length
        call feedkeys("\<C-X>\<C-O>", 'n')
    endif
endfunction

" Control functions
function! python_autocomplete#enable()
    let g:python_autocomplete_enabled = 1
    call s:setup_buffer()
    echo "Python Autocomplete: Enabled"
endfunction

function! python_autocomplete#disable()
    let g:python_autocomplete_enabled = 0
    augroup PythonAutocomplete
        autocmd! * <buffer>
    augroup END
    echo "Python Autocomplete: Disabled"
endfunction

function! python_autocomplete#toggle()
    if g:python_autocomplete_enabled
        call python_autocomplete#disable()
    else
        call python_autocomplete#enable()
    endif
endfunction

function! python_autocomplete#status()
    if g:python_autocomplete_enabled
        echo "Python Autocomplete: Enabled"
    else
        echo "Python Autocomplete: Disabled"
    endif
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
