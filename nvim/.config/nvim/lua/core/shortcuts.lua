local M = {}

-- cmp uses its own desc as an internal marker. Describe its keys in the picker
-- without replacing that marker and breaking its mapping/fallback bookkeeping.
local completion = {
    ['<C-N>'] = 'Completion: next item',
    ['<C-P>'] = 'Completion: previous item',
    ['<C-B>'] = 'Completion: scroll documentation up',
    ['<C-F>'] = 'Completion: scroll documentation down',
    ['<C-Y>'] = 'Completion: confirm item',
    ['<C-Space>'] = 'Completion: show suggestions',
    ['<C-@>'] = 'Completion: show suggestions',
    ['<C-L>'] = 'Snippet: expand or jump forward',
    ['<C-H>'] = 'Snippet: jump backward',
    ['<C-E>'] = 'Completion: cancel',
}

function M.show()
    local make_entry = require('telescope.make_entry').gen_from_keymaps { width_lhs = 20 }
    require('telescope.builtin').keymaps {
        modes = { 'n', 'i', 'x', 'o', 's', 't' },
        show_plug = false,
        entry_maker = function(entry)
            if entry.desc == 'cmp.utils.keymap.set_map' and completion[entry.lhs] then
                entry = vim.tbl_extend('force', {}, entry, { desc = completion[entry.lhs] })
            end
            return make_entry(entry)
        end,
        -- Lookup only: don't execute a mapping from an unrelated mode.
        attach_mappings = function(_, map)
            map({ 'i', 'n' }, '<CR>', require('telescope.actions').close)
            return true
        end,
    }
end

return M
