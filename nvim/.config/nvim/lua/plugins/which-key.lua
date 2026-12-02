return {
    'folke/which-key.nvim',
    dependencies = {
        'nvim-mini/mini.icons',
    },
    event = 'VeryLazy',
    opts = {
        preset = 'modern',
        delay = 200,
        triggers = { { '<auto>', mode = 'nxsot' } },
        spec = {
            { '<leader>f', group = 'Find' },
            { '<leader>g', group = 'Git' },
            { '<leader>c', group = 'Code' },
            { '<leader>D', group = 'Debug' },
            { '<leader>r', group = 'Run' },
            { '<leader>t', group = 'Tabs / Tests' },
            { '<leader>s', group = 'Save / Splits' },
            { '<leader>l', group = 'Layout' },
        },
    },
    keys = {
        {
            '<leader>fK',
            function()
                require('which-key').show { global = false }
            end,
            desc = 'Find buffer-local shortcuts',
        },
    },
}
