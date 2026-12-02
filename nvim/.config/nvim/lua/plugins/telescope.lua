local function builtin(name, opts)
    return function()
        require('telescope.builtin')[name](opts or {})
    end
end

local function shortcuts()
    require('core.shortcuts').show()
end

return {
    'nvim-telescope/telescope.nvim',
    tag = 'v0.2.2',
    dependencies = { 'nvim-lua/plenary.nvim' },
    cmd = 'Telescope',
    keys = {
        { '<leader>ff', builtin 'find_files', desc = 'Find files' },
        { '<leader>gf', builtin 'git_files', desc = 'Git files' },
        { '<leader>fg', builtin 'live_grep', desc = 'Find text in project' },
        { '<leader>fb', builtin 'buffers', desc = 'Find buffers' },
        { '<leader>fr', builtin 'oldfiles', desc = 'Find recent files' },
        { '<leader>fd', builtin 'diagnostics', desc = 'Find diagnostics' },
        { '<leader>?', shortcuts, desc = 'Search shortcuts' },
        { '<leader>fk', shortcuts, desc = 'Find shortcuts' },
    },
}
