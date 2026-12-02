return {
    'neovim/nvim-lspconfig',
    dependencies = {
        { 'williamboman/mason.nvim', config = true },
        'williamboman/mason-lspconfig.nvim',
        'WhoIsSethDaniel/mason-tool-installer.nvim',
        { 'j-hui/fidget.nvim', opts = {} },
        'saghen/blink.cmp',
    },
    config = function()
        vim.api.nvim_create_autocmd('LspAttach', {
            group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
            callback = function(event)
                local map = function(keys, func, desc, mode)
                    mode = mode or 'n'
                    vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = desc })
                end
                local telescope = require 'telescope.builtin'
                map('gd', telescope.lsp_definitions, '[G]oto [D]efinition')
                map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
                map('gr', telescope.lsp_references, '[G]oto [R]eferences')
                map('gI', telescope.lsp_implementations, '[G]oto [I]mplementation')
                map('<leader>ct', telescope.lsp_type_definitions, '[C]ode: [T]ype Definition')
                map('<leader>cd', telescope.lsp_document_symbols, '[C]ode: [D]ocument Symbols')
                map('<leader>cw', telescope.lsp_dynamic_workspace_symbols, '[C]ode: [W]orkspace Symbols')
                map('<leader>cr', vim.lsp.buf.rename, 'Code: [R]ename')
                if vim.bo[event.buf].filetype ~= 'rust' then
                    map('<leader>ca', vim.lsp.buf.code_action, 'Code: action')
                end
                map('<leader>ca', vim.lsp.buf.code_action, 'Code: action for selection', 'x')
                local client = vim.lsp.get_client_by_id(event.data.client_id)

                if client and client.name == 'ts_ls' then
                    client.server_capabilities.documentFormattingProvider = false
                    client.server_capabilities.documentRangeFormattingProvider = false
                end
            end,
        })

        local capabilities = vim.lsp.protocol.make_client_capabilities()
        capabilities = require('blink.cmp').get_lsp_capabilities(capabilities)
        local servers = {
            clangd = { filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' } },
            ts_ls = {},
            html = { filetypes = { 'html', 'twig', 'handlebars' } },
            cssls = {},
            tailwindcss = {
                root_dir = require('core.tailwind').root_dir,
                filetypes = {
                    'astro',
                    'clojure',
                    'htmldjango',
                    'elixir',
                    'eruby',
                    'haml',
                    'handlebars',
                    'html',
                    'htmlangular',
                    'heex',
                    'liquid',
                    'markdown',
                    'php',
                    'twig',
                    'css',
                    'less',
                    'sass',
                    'scss',
                    'stylus',
                    'javascript',
                    'javascriptreact',
                    'rescript',
                    'typescript',
                    'typescriptreact',
                    'vue',
                    'svelte',
                },
                settings = {
                    tailwindCSS = {
                        files = {
                            exclude = {
                                '**/.git/**',
                                '**/node_modules/**',
                                '**/.hg/**',
                                '**/.svn/**',
                                '**/target/**',
                                '**/dist/**',
                                '**/build/**',
                                '**/.next/**',
                                '**/coverage/**',
                                '**/.venv/**',
                                '**/vendor/**',
                            },
                        },
                    },
                },
            },
            tinymist = {
                settings = {
                    formatterMode = 'typstyle',
                },
            },
            dockerls = {},
            sqlls = {},
            jsonls = {},
            yamlls = { filetypes = { 'yaml' } },
            lua_ls = {
                settings = {
                    Lua = {
                        completion = {
                            callSnippet = 'Replace',
                        },
                        runtime = { version = 'LuaJIT' },
                        workspace = {
                            checkThirdParty = false,
                            library = {
                                '${3rd}/luv/library',
                                unpack(vim.api.nvim_get_runtime_file('', true)),
                            },
                        },
                        diagnostics = { disable = { 'missing-fields' } },
                        format = {
                            enable = false,
                        },
                    },
                },
            },
        }

        local ensure_installed = vim.tbl_keys(servers or {})
        -- Formatters used by conform.nvim.
        vim.list_extend(ensure_installed, { 'stylua', 'prettier', 'shfmt', 'ruff' })
        require('mason-tool-installer').setup { ensure_installed = ensure_installed }

        -- Apply overrides before Mason enables any servers. Rustaceanvim owns Rust.
        for name, server in pairs(servers) do
            server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
            vim.lsp.config(name, server)
        end
        require('mason-lspconfig').setup { automatic_enable = vim.tbl_keys(servers) }
    end,
}
