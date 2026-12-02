-- Completion. Keys match the previous nvim-cmp setup.
return {
    'saghen/blink.cmp',
    version = '1.*', -- release tags ship a prebuilt fuzzy matcher
    event = { 'InsertEnter', 'CmdlineEnter' },
    opts = {
        keymap = {
            preset = 'none',
            ['<C-n>'] = { 'select_next', 'fallback' },
            ['<C-p>'] = { 'select_prev', 'fallback' },
            ['<C-y>'] = { 'select_and_accept', 'fallback' },
            ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
            ['<C-e>'] = { 'hide', 'fallback' },
            ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
            ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
            ['<C-l>'] = { 'snippet_forward' },
            ['<C-h>'] = { 'snippet_backward' },
        },
        completion = {
            list = { selection = { preselect = true, auto_insert = false } },
            documentation = { auto_show = true, auto_show_delay_ms = 300 },
        },
        signature = { enabled = true },
        sources = { default = { 'lsp', 'path', 'snippets' } },
        fuzzy = { implementation = 'prefer_rust_with_warning' },
    },
}
