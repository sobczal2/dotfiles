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
package.preload['mason-null-ls'] = function()
    return { setup = function() end }
end
vim.opt.rtp:prepend(vim.fn.stdpath 'data' .. '/lazy/lazy.nvim')
local lazy = require 'lazy'
local setup = lazy.setup
lazy.setup = function(spec)
    for _, dir in ipairs(vim.fn.glob(vim.fn.stdpath 'data' .. '/lazy/*', false, true)) do
        spec[#spec + 1] = { vim.fn.fnamemodify(dir, ':t'), dir = dir }
    end
    spec[#spec + 1] = { 'nvim-treesitter', opts = { ensure_installed = {}, auto_install = false, parser_install_dir = vim.fn.stdpath 'data' .. '/parsers' } }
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
        '<leader>h',
        '<leader>H',
        '<leader>fh',
        '<leader>?',
        '<leader>fk',
        '<leader>fK',
        '<leader>cf',
        '<leader>ft',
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
    assert(mapped('jk', 'i').rhs == '<Esc>')
    assert(not mapping('<Esc>', 'i').lhs)
    for _, m in ipairs(vim.api.nvim_get_keymap 'n') do
        assert(not vim.keycode(m.lhs):match '^ d.', 'Diagnostic prefix overlap: ' .. m.lhs)
    end
    assert(not mapping('<leader>DC').lhs)
    for i = 0, 9 do
        mapped('<C-' .. i .. '>')
    end
    assert(not mapping('<C-10>').lhs)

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

    -- Exercise deterministic formatting and selecting only one client.
    local format = require 'core.format'
    local original_clients, original_format = vim.lsp.get_clients, vim.lsp.buf.format
    local available = require('null-ls.sources').get_available
    local result, clients, sources = nil, {}, {}
    vim.lsp.get_clients = function()
        return clients
    end
    vim.lsp.buf.format = function(opts)
        result = opts
    end
    require('null-ls.sources').get_available = function()
        return sources
    end
    clients = { { id = 3, name = 'z-server' }, { id = 2, name = 'a-server' }, { id = 4, name = 'null-ls' } }
    sources = { {} }
    assert(format.format() and result.id == 4 and result.async == false)
    sources = {}
    assert(format.format() and result.id == 2)
    clients = {}
    result = nil
    assert(not format.format(nil, true) and result == nil)
    vim.lsp.get_clients, vim.lsp.buf.format = original_clients, original_format
    require('null-ls.sources').get_available = available

    -- Harpoon setup/persistence, sparse lists, root-relative picker paths, slot 10.
    local harpoon = require 'harpoon'
    assert(harpoon.hooks_setup)
    local list = harpoon:list()
    list:clear()
    list:add { value = 'first.lua', context = { row = 1, col = 0 } }
    list:replace_at(10, { value = 'tenth.lua', context = { row = 1, col = 0 } })
    local selected
    local select = list.config.select
    list.config.select = function(item)
        selected = item.value
    end
    mapped('<C-0>').callback()
    assert(selected == 'tenth.lua')
    list.config.select = select
    harpoon:sync()
    local saved = require('harpoon.data').Data:new(harpoon.config):data(harpoon.config.settings.key(), list.name)
    assert(saved[10] and saved[10]:find('tenth.lua', 1, true))
    local pickers = require 'telescope.pickers'
    local new = pickers.new
    local picker_opts, picker_spec
    pickers.new = function(opts, spec)
        picker_opts, picker_spec = opts, spec
        return { find = function() end }
    end
    mapped('<leader>fh').callback()
    assert(picker_opts.cwd == list.config.get_root_dir())
    assert(#picker_spec.finder.results == 2)
    assert(picker_spec.finder.results[2].value:find('/tenth.lua', 1, true))
    list:clear()
    mapped('<leader>fh').callback()
    assert(#picker_spec.finder.results == 0)
    pickers.new = new

    -- Actual keymap picker: populated descriptions, local keys, completion labels,
    -- and an Enter action that closes help without executing the selected key.
    require('lazy').load { plugins = { 'nvim-cmp', 'nvim-dap' } }
    assert(require('nvim-dap-virtual-text').is_enabled())
    assert(require('dap').listeners.after.event_initialized.dapui_config)
    vim.keymap.set('i', '<C-l>', function() end, { buffer = true, desc = 'cmp.utils.keymap.set_map' })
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
    assert(found['Save file'] and found['Local test shortcut'] and found['Snippet: expand or jump forward'])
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
