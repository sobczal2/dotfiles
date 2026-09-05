return {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = { { '<leader>ft', '<cmd>TodoTelescope<CR>', desc = 'Find TODO comments' } },
    opts = { signs = false },
}
