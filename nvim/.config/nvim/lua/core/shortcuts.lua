local M = {}

-- Searchable list of every mapping (all modes, including buffer-local ones).
function M.show()
    require('telescope.builtin').keymaps {
        modes = { 'n', 'i', 'x', 'o', 's', 't' },
        show_plug = false,
        -- Lookup only: don't execute a mapping from an unrelated mode.
        attach_mappings = function(_, map)
            map({ 'i', 'n' }, '<CR>', require('telescope.actions').close)
            return true
        end,
    }
end

return M
