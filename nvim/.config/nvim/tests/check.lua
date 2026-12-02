vim.go.loadplugins = true
local config = assert(vim.env.NVIM_TEST_CONFIG)
vim.opt.rtp:prepend(config)
vim.opt.rtp:append(config .. '/after')
package.path = config .. '/lua/?.lua;' .. config .. '/lua/?/init.lua;' .. package.path

local failures = {}
vim.notify = function(msg, level)
    if level and level >= vim.log.levels.ERROR then
        failures[#failures + 1] = tostring(msg)
    end
end
-- Keep validation offline and avoid installing language servers/formatters.
package.preload['mason-tool-installer'] = function()
    return { setup = function() end }
end
vim.opt.rtp:prepend(vim.fn.stdpath 'data' .. '/lazy/lazy.nvim')
local lazy = require 'lazy'
local setup = lazy.setup
lazy.setup = function(spec)
    for _, dir in ipairs(vim.fn.glob(vim.fn.stdpath 'data' .. '/lazy/*', false, true)) do
        spec[#spec + 1] = { vim.fn.fnamemodify(dir, ':t'), dir = dir }
    end
    spec[#spec + 1] = { 'nvim-treesitter', opts = { ensure_installed = {}, auto_install = false, install_dir = vim.fn.stdpath 'data' .. '/parsers' } }
    return setup(spec, {
        root = vim.fn.stdpath 'data' .. '/unused',
        install = { missing = false },
        local_spec = false,
        checker = { enabled = false },
        change_detection = { enabled = false },
    })
end
-- Mason normally refreshes the package registry during setup.
vim.opt.rtp:prepend(vim.fn.stdpath 'data' .. '/lazy/mason.nvim')
require('mason-registry').refresh = function(callback)
    if callback then
        callback(false, {})
    end
end

local function check()
    for _, file in ipairs(vim.fn.glob(config .. '/**/*.lua', false, true)) do
        assert(loadfile(file), file)
    end
    dofile(config .. '/init.lua')
    vim.wait(100)
    vim.api.nvim_exec_autocmds('User', { pattern = 'VeryLazy' })
    assert(#failures == 0, table.concat(failures, '\n'))

    -- language.add() returns nil for unsupported filetypes on Neovim 0.12.
    -- Explorer and scratch buffers must never try to start a missing parser.
    for _, filetype in ipairs { 'netrw', 'nvim_test_missing_parser' } do
        local buf = vim.api.nvim_create_buf(false, true)
        vim.bo[buf].filetype = filetype
        vim.api.nvim_exec_autocmds('FileType', { buffer = buf })
        assert(not vim.treesitter.highlighter.active[buf], 'Unexpected parser for ' .. filetype)
        vim.api.nvim_buf_delete(buf, { force = true })
    end

    -- A missing CLI must not launch builds, including when opening an SQL file.
    local treesitter = require 'nvim-treesitter'
    local original_install, original_executable, original_notice = treesitter.install, vim.fn.executable, vim.notify_once
    local notice
    treesitter.install = function()
        error 'Treesitter attempted installation without its CLI'
    end
    vim.fn.executable = function(command)
        return command == 'tree-sitter' and 0 or original_executable(command)
    end
    vim.notify_once = function(message, level)
        assert(level == vim.log.levels.WARN)
        notice = message
    end
    local spec = dofile(config .. '/lua/plugins/treesitter.lua')
    assert(not spec.build, 'Treesitter build requires the CLI')
    local opts = { ensure_installed = { 'sql' }, auto_install = true, install_dir = vim.fn.stdpath 'data' .. '/parsers' }
    spec.config(nil, opts)
    local sql = vim.api.nvim_create_buf(false, true)
    vim.bo[sql].filetype = 'sql'
    vim.api.nvim_exec_autocmds('FileType', { buffer = sql })
    assert(notice and notice:find('tree-sitter-cli', 1, true))
    vim.api.nvim_buf_delete(sql, { force = true })
    treesitter.install, vim.fn.executable, vim.notify_once = original_install, original_executable, original_notice
    opts.ensure_installed, opts.auto_install = {}, false
    spec.config(nil, opts)

    local function mapping(lhs, mode)
        return vim.fn.maparg(lhs, mode or 'n', false, true)
    end
    local function mapped(lhs, mode)
        local m = mapping(lhs, mode)
        assert(m.lhs and m.desc and m.desc ~= '', 'Missing/descless mapping: ' .. lhs)
        return m
    end
    for _, lhs in ipairs {
        '<C-s>',
        '<C-q>',
        '<C-h>',
        '<C-j>',
        '<C-k>',
        '<C-l>',
        '<Tab>',
        '<S-Tab>',
        '<leader>d',
        '<leader>q',
        '<leader>ff',
        '<leader>gf',
        '<leader>fg',
        '<leader>?',
        '<leader>fk',
        '<leader>fK',
        '<leader>cf',
        '<leader>Db',
        '<leader>DB',
        '<leader>Dl',
        '<leader>Dc',
        '<leader>Dp',
        '<leader>Dr',
        '<leader>Dq',
        '<leader>Do',
        '<leader>Di',
        '<leader>DO',
        '<leader>Du',
        '<leader>De',
        '<leader>DR',
        '<leader>Df',
        '<leader>Dw',
        '<F5>',
        '<F9>',
        '<F10>',
        '<F11>',
        '<S-F5>',
        '<S-F11>',
    } do
        mapped(lhs)
    end
    assert(mapped('<leader>x').rhs:lower() == '<cmd>confirm bdelete<cr>')
    assert(mapped('<leader>sc').rhs:lower() == '<cmd>close<cr>')
    assert(not mapping('<leader>xs').lhs)
    for _, m in ipairs(vim.api.nvim_get_keymap 'n') do
        assert(not vim.keycode(m.lhs):match '^ x.', 'Buffer-close prefix overlap: ' .. m.lhs)
    end
    assert(mapped('jk', 'i').rhs == '<Esc>')
    assert(not mapping('<Esc>', 'i').lhs)
    for _, m in ipairs(vim.api.nvim_get_keymap 'n') do
        assert(not vim.keycode(m.lhs):match '^ d.', 'Diagnostic prefix overlap: ' .. m.lhs)
    end
    assert(not mapping('<leader>DC').lhs)
    -- Removed plugins (Harpoon, Flash, todo-comments, ToggleTerm) leave their keys free.
    for _, lhs in ipairs { '<leader>h', '<leader>H', '<leader>fh', '<leader>ft', 's', '<C-1>', '<C-0>', '<C-`>' } do
        assert(not mapping(lhs).lhs, 'Unexpected mapping: ' .. lhs)
    end

    local wk = require 'which-key.config'
    assert(wk.options.delay == 200)
    assert(not wk.triggers.modes.i)
    assert(vim.o.timeoutlen == 300)
    assert(#wk.issues == 0, vim.inspect(wk.issues))

    -- Configured capabilities/settings survive Mason setup; no extra Rust server.
    local automatic = require('mason-lspconfig.settings').current.automatic_enable
    assert(vim.tbl_contains(automatic, 'ts_ls') and not vim.tbl_contains(automatic, 'rust_analyzer'))
    assert(vim.lsp.config.lua_ls.settings.Lua.format.enable == false)
    assert(vim.lsp.config.ts_ls.capabilities.textDocument.completion.completionItem.snippetSupport)
    assert(vim.tbl_contains(vim.lsp.config.html.filetypes, 'handlebars'))
    assert(not vim.tbl_contains(vim.lsp.config.html.filetypes, 'hbs'))
    local known_filetypes = vim.fn.getcompletion('', 'filetype')
    for _, name in ipairs(automatic) do
        for _, filetype in ipairs(vim.lsp.config[name].filetypes or {}) do
            assert(vim.tbl_contains(known_filetypes, filetype), name .. ': unknown filetype ' .. filetype)
        end
    end

    -- Tailwind v4 stays inside its frontend package; plain Git repos do not
    -- start Tailwind, and v3 configurations remain supported.
    local project = vim.fn.stdpath 'cache' .. '/tailwind-root-test'
    vim.fn.mkdir(project .. '/.git', 'p')
    vim.fn.mkdir(project .. '/frontend/src', 'p')
    vim.fn.writefile({ '{"dependencies":{"react":"*"}}' }, project .. '/frontend/package.json')
    local tailwind = require 'core.tailwind'
    assert(tailwind.root(project .. '/frontend/src/app.tsx') == nil)
    vim.fn.writefile({ '{"devDependencies":{"tailwindcss":"^4"}}' }, project .. '/frontend/package.json')
    assert(tailwind.root(project .. '/frontend/src/app.tsx') == project .. '/frontend')
    vim.fn.mkdir(project .. '/legacy/src', 'p')
    vim.fn.writefile({ 'module.exports = {}' }, project .. '/legacy/tailwind.config.cjs')
    assert(tailwind.root(project .. '/legacy/src/app.tsx') == project .. '/legacy')
    assert(vim.tbl_contains(vim.lsp.config.tailwindcss.settings.tailwindCSS.files.exclude, '**/target/**'))
    for _, name in ipairs(automatic) do
        vim.lsp.enable(name, false)
    end

    -- Rust mappings are local, survive LspAttach, and are undone on filetype change.
    vim.g.rustaceanvim = { server = { auto_attach = false } }
    vim.cmd.enew()
    vim.bo.filetype = 'rust'
    dofile(config .. '/after/ftplugin/rust.lua')
    assert(mapped('<leader>DC').buffer == 1)
    assert(mapped('<leader>DL').rhs:find('RustLsp! debug', 1, true))
    local original_get = vim.lsp.get_client_by_id
    vim.lsp.get_client_by_id = function()
        return { name = 'rust_analyzer' }
    end
    vim.api.nvim_exec_autocmds('LspAttach', { buffer = 0, data = { client_id = 42 } })
    assert(mapped('<leader>ca').rhs:find('RustLsp codeAction', 1, true))
    assert(mapped('<leader>ca', 'x').callback)
    vim.lsp.get_client_by_id = original_get
    vim.cmd(vim.b.undo_ftplugin)
    assert(not mapping('<leader>DC').lhs)
    assert(not mapping('<leader>DL').lhs)
    vim.cmd.enew()
    assert(not mapping('<leader>DC').lhs)

    -- Formatting: conform's dedicated formatters win; otherwise exactly one language
    -- server, chosen deterministically. Format-on-save never falls back to LSP.
    local conform = require 'conform'
    local conform_opts = require('lazy.core.config').plugins['conform.nvim'].opts
    assert(conform_opts.format_on_save.lsp_format == 'never')
    assert(vim.tbl_contains(conform_opts.formatters_by_ft.python, 'ruff_format'))
    local format = require 'core.format'
    local original_clients, original_format = vim.lsp.get_clients, vim.lsp.buf.format
    local original_list, original_conform = conform.list_formatters_to_run, conform.format
    local result, conform_result, clients, formatters = nil, nil, {}, {}
    vim.lsp.get_clients = function()
        return clients
    end
    vim.lsp.buf.format = function(opts)
        result = opts
    end
    conform.list_formatters_to_run = function()
        return formatters
    end
    conform.format = function(opts)
        conform_result = opts
        return true
    end
    clients = { { id = 3, name = 'z-server' }, { id = 2, name = 'a-server' } }
    formatters = { { name = 'stylua' } }
    assert(format.format() and conform_result.lsp_format == 'never' and result == nil)
    formatters = {}
    assert(format.format() and result.id == 2 and result.async == false)
    clients, result = {}, nil
    assert(not format.format(nil, true) and result == nil)
    vim.lsp.get_clients, vim.lsp.buf.format = original_clients, original_format
    conform.list_formatters_to_run, conform.format = original_list, original_conform

    -- File previews must work with Treesitter's main branch and retain highlighting.
    require('telescope.builtin').find_files {
        cwd = config,
        find_command = { 'rg', '--files', '-g', 'telescope.lua', 'lua/plugins' },
    }
    local file_prompt = vim.api.nvim_get_current_buf()
    local file_picker = require('telescope.actions.state').get_current_picker(file_prompt)
    assert(vim.wait(3000, function()
        local state = file_picker.previewer and file_picker.previewer.state
        return state and state.bufnr and vim.treesitter.highlighter.active[state.bufnr] ~= nil
    end), 'Telescope file preview did not attach Treesitter highlighting')
    require('telescope.actions').close(file_prompt)
    local preview = vim.api.nvim_create_buf(false, true)
    require('telescope.previewers.utils').highlighter(preview, 'nvim_test_missing_parser')
    assert(vim.bo[preview].syntax == 'nvim_test_missing_parser', 'Missing preview parser must fall back to syntax')
    vim.api.nvim_buf_delete(preview, { force = true })

    -- Actual keymap picker: populated descriptions and local keys,
    -- and an Enter action that closes help without executing the selected key.
    require('lazy').load { plugins = { 'blink.cmp', 'nvim-dap' } }
    assert(require('lazy.core.config').plugins['nvim-dap'].url:find('mfussenegger/nvim-dap', 1, true))
    assert(require('nvim-dap-virtual-text').is_enabled())
    assert(require('dap').listeners.after.event_initialized.dapui_config)
    vim.keymap.set('n', '<leader>zz', function()
        error 'Help executed a listed action'
    end, { buffer = true, desc = 'Local test shortcut' })
    require('core.shortcuts').show()
    local prompt = vim.api.nvim_get_current_buf()
    local picker = require('telescope.actions.state').get_current_picker(prompt)
    assert(vim.wait(1000, function()
        return picker.manager and picker.manager:num_results() > 0
    end))
    local found = {}
    for entry in picker.manager:iter() do
        found[entry.desc] = true
    end
    assert(found['Save file'] and found['Local test shortcut'])
    local enter = mapping('<CR>', 'i')
    assert(enter.callback)
    enter.callback()
    assert(vim.bo.buftype ~= 'prompt')

    assert(#failures == 0, table.concat(failures, '\n'))
    print 'Neovim configuration checks passed'
end
local ok, err = xpcall(check, debug.traceback)
if not ok then
    io.stderr:write(err .. '\n')
    vim.cmd 'cquit 1'
end
vim.cmd 'qa!'
