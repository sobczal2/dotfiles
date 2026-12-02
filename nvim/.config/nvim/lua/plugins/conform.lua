-- Formatting. Dedicated formatters where configured; otherwise one language
-- server (see core/format.lua). Format-on-save only runs the dedicated ones,
-- as before, so e.g. TypeScript and Rust files are not reformatted on save.
return {
    'stevearc/conform.nvim',
    event = 'BufWritePre',
    cmd = 'ConformInfo',
    opts = {
        formatters_by_ft = {
            lua = { 'stylua' },
            markdown = { 'prettier' },
            sh = { 'shfmt' },
            bash = { 'shfmt' },
            python = { 'ruff_fix', 'ruff_organize_imports', 'ruff_format' },
        },
        formatters = {
            prettier = { prepend_args = { '--print-width', '120', '--prose-wrap', 'always' } },
            shfmt = { prepend_args = { '-i', '4' } },
        },
        format_on_save = { timeout_ms = 1000, lsp_format = 'never' },
    },
}
