return {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = vim.fn.executable 'tree-sitter' == 1 and ':TSUpdate' or nil,
    dependencies = {
        {
            'nvim-treesitter/nvim-treesitter-textobjects',
            branch = 'main',
            opts = { select = { lookahead = true } },
            config = function(_, opts)
                require('nvim-treesitter-textobjects').setup(opts)
                for lhs, textobject in pairs {
                    af = { '@function.outer', 'Select around function' },
                    ['if'] = { '@function.inner', 'Select inside function' },
                    ac = { '@class.outer', 'Select around class' },
                    ic = { '@class.inner', 'Select inside class' },
                } do
                    vim.keymap.set({ 'x', 'o' }, lhs, function()
                        require('nvim-treesitter-textobjects.select').select_textobject(textobject[1], 'textobjects')
                    end, { desc = textobject[2] })
                end
            end,
        },
    },
    -- Parser installation is handled by config below using the main branch API.
    opts = {
        ensure_installed = {
            'lua',
            'python',
            'javascript',
            'typescript',
            'vimdoc',
            'vim',
            'regex',
            'terraform',
            'sql',
            'dockerfile',
            'toml',
            'json',
            'java',
            'groovy',
            'go',
            'gitignore',
            'graphql',
            'yaml',
            'make',
            'cmake',
            'markdown',
            'markdown_inline',
            'bash',
            'tsx',
            'css',
            'html',
            'rust',
            'c',
            'typst',
        },
        auto_install = true,
    },
    config = function(_, opts)
        local treesitter = require 'nvim-treesitter'
        treesitter.setup { install_dir = opts.install_dir or vim.fn.stdpath 'data' .. '/site' }

        local function attach(buf)
            if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_buf_is_loaded(buf) then
                return
            end
            local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
            if not lang then
                return false
            end
            local ok, loaded = pcall(vim.treesitter.language.add, lang)
            if not ok or not loaded then
                return false
            end
            vim.treesitter.start(buf, lang)
            if vim.treesitter.query.get(lang, 'indents') then
                vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
            return true
        end

        local function install(languages, on_complete)
            if #languages == 0 then
                return
            end
            if vim.fn.executable 'tree-sitter' == 0 then
                vim.notify_once('Treesitter: install tree-sitter-cli (>= 0.26.1) and restart Neovim to install missing parsers.', vim.log.levels.WARN)
                return
            end
            treesitter.install(languages):await(vim.schedule_wrap(function(err)
                if err then
                    vim.notify('Treesitter parser installation failed: ' .. tostring(err), vim.log.levels.ERROR)
                    return
                end
                on_complete()
            end))
        end

        local available = opts.auto_install and treesitter.get_available() or {}
        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('TreesitterConfig', { clear = true }),
            callback = function(args)
                if attach(args.buf) then
                    return
                end
                local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
                if lang and vim.tbl_contains(available, lang) then
                    install({ lang }, function()
                        attach(args.buf)
                    end)
                end
            end,
        })

        local function attach_loaded_buffers()
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                attach(buf)
            end
        end
        -- Existing parsers still work when the build tool is unavailable.
        attach_loaded_buffers()
        install(opts.ensure_installed, attach_loaded_buffers)
    end,
}
