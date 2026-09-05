return {
    'lewis6991/gitsigns.nvim',
    opts = {
        on_attach = function(bufnr)
            local gs = require 'gitsigns'
            local function map(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
            end
            for key, direction in pairs { [']c'] = 'next', ['[c'] = 'prev' } do
                map('n', key, function()
                    if vim.wo.diff then
                        vim.cmd.normal { key, bang = true }
                    else
                        gs.nav_hunk(direction)
                    end
                end, 'Git: ' .. direction .. ' hunk')
            end
            map('n', '<leader>gp', gs.preview_hunk, 'Git: preview hunk')
            map('n', '<leader>gs', gs.stage_hunk, 'Git: stage hunk')
            map('n', '<leader>gr', gs.reset_hunk, 'Git: reset hunk')
            map('n', '<leader>gb', gs.blame_line, 'Git: blame line')
            for key, action in pairs { ['<leader>gs'] = 'stage_hunk', ['<leader>gr'] = 'reset_hunk' } do
                map('x', key, function()
                    local first, last = vim.fn.line '.', vim.fn.line 'v'
                    gs[action] { math.min(first, last), math.max(first, last) }
                end, 'Git: ' .. (action == 'stage_hunk' and 'stage' or 'reset') .. ' selected lines')
            end
        end,
        signs = {
            add = { text = '+' },
            change = { text = '~' },
            delete = { text = '_' },
            topdelete = { text = '‾' },
            changedelete = { text = '~' },
        },
        signs_staged = {
            add = { text = '+' },
            change = { text = '~' },
            delete = { text = '_' },
            topdelete = { text = '‾' },
            changedelete = { text = '~' },
        },
    },
}
