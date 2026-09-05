local function map(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { silent = true, buffer = true, desc = desc })
end
map('<leader>a', '<cmd>RustLsp codeAction<CR>', 'Rust code action')
map('<leader>ca', '<cmd>RustLsp codeAction<CR>', 'Code: Rust action')
map('K', function()
    vim.cmd.RustLsp { 'hover', 'actions' }
end, 'Rust hover actions')
map('<leader>DC', '<cmd>RustLsp debug<CR>', 'Debug current Rust target')
map('<leader>Ds', '<cmd>RustLsp debuggables<CR>', 'Debug: select Rust target')
map('<leader>DL', '<cmd>RustLsp! debug<CR>', 'Debug last Rust target')
map('<leader>rc', '<cmd>RustLsp run<CR>', 'Run current Rust target')
map('<leader>rs', '<cmd>RustLsp runnables<CR>', 'Run: select Rust target')
map('<leader>rl', '<cmd>RustLsp! run<CR>', 'Run last Rust target')
map('<leader>ts', '<cmd>RustLsp testables<CR>', 'Test: select Rust target')
map('<leader>tl', '<cmd>RustLsp! testables<CR>', 'Test last Rust target')
-- Filetype changes must not leave Rust shortcuts in unrelated buffers.
local undo = {}
for _, key in ipairs {
    '<leader>a',
    '<leader>ca',
    'K',
    '<leader>DC',
    '<leader>Ds',
    '<leader>DL',
    '<leader>rc',
    '<leader>rs',
    '<leader>rl',
    '<leader>ts',
    '<leader>tl',
} do
    undo[#undo + 1] = "execute 'silent! nunmap <buffer> " .. key .. "'"
end
vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. ' | ' or '') .. table.concat(undo, ' | ')
