-- map leader
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- disable spacebar default behaviour
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true, desc = 'Leader prefix' })

local function opts(desc)
    return { noremap = true, silent = true, desc = desc }
end

-- save
vim.keymap.set('n', '<C-s>', '<cmd> w <CR>', opts 'Save file')
vim.keymap.set('n', '<leader>sn', '<cmd>noautocmd w <CR>', opts 'Save without autocommands')

-- remap escape
vim.keymap.set('i', 'jk', '<Esc>', opts 'Leave insert mode')

-- quit
vim.keymap.set('n', '<C-q>', '<cmd> q <CR>', opts 'Quit window')

-- delete single character without copying into register
vim.keymap.set('n', 'x', '"_x', opts 'Delete character without yanking')

-- vertical scroll and center
vim.keymap.set('n', '<C-d>', '<C-d>zz', opts 'Scroll down and center')
vim.keymap.set('n', '<C-u>', '<C-u>zz', opts 'Scroll up and center')

-- find and center
vim.keymap.set('n', 'n', 'nzzzv', opts 'Next search match and center')
vim.keymap.set('n', 'N', 'Nzzzv', opts 'Previous search match and center')

-- resize with arrows
vim.keymap.set('n', '<Up>', ':resize -2<CR>', opts 'Decrease window height')
vim.keymap.set('n', '<Down>', ':resize +2<CR>', opts 'Increase window height')
vim.keymap.set('n', '<Left>', ':vertical resize -2<CR>', opts 'Decrease window width')
vim.keymap.set('n', '<Right>', ':vertical resize +2<CR>', opts 'Increase window width')

-- buffers
vim.keymap.set('n', '<Tab>', ':bnext<CR>', opts 'Next buffer')
vim.keymap.set('n', '<S-Tab>', ':bprevious<CR>', opts 'Previous buffer')
vim.keymap.set('n', '<leader>x', '<cmd>confirm bdelete<CR>', opts 'Close buffer (confirm unsaved changes)') -- close buffer
vim.keymap.set('n', '<leader>b', '<cmd> enew <CR>', opts 'New buffer') -- new buffer

-- window management
vim.keymap.set('n', '<leader>|', '<C-w>v', opts 'Split vertically') -- split window vertically
vim.keymap.set('n', '<leader>-', '<C-w>s', opts 'Split horizontally') -- split window horizontally
vim.keymap.set('n', '<leader>se', '<C-w>=', opts 'Equalize splits') -- make split windows equal width & height
vim.keymap.set('n', '<leader>xs', ':close<CR>', opts 'Close split') -- close current split window

-- navigate between splits
vim.keymap.set('n', '<C-k>', ':wincmd k<CR>', opts 'Focus upper split')
vim.keymap.set('n', '<C-j>', ':wincmd j<CR>', opts 'Focus lower split')
vim.keymap.set('n', '<C-h>', ':wincmd h<CR>', opts 'Focus left split')
vim.keymap.set('n', '<C-l>', ':wincmd l<CR>', opts 'Focus right split')

-- tabs
vim.keymap.set('n', '<leader>to', ':tabnew<CR>', opts 'New tab') -- open new tab
vim.keymap.set('n', '<leader>tx', ':tabclose<CR>', opts 'Close tab') -- close current tab
vim.keymap.set('n', '<leader>tn', ':tabn<CR>', opts 'Next tab') --  go to next tab
vim.keymap.set('n', '<leader>tp', ':tabp<CR>', opts 'Previous tab') --  go to previous tab

-- toggle line wrapping
vim.keymap.set('n', '<leader>lw', '<cmd>set wrap!<CR>', opts 'Toggle line wrapping')

-- stay in indent mode
vim.keymap.set('v', '<', '<gv', opts 'Indent left and keep selection')
vim.keymap.set('v', '>', '>gv', opts 'Indent right and keep selection')

-- keep last yanked when pasting
vim.keymap.set('v', 'p', '"_dP', opts 'Paste without replacing yank register')

-- diagnostic keymaps
vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Open floating diagnostic message' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostics list' })

vim.keymap.set('n', '<leader>cf', function()
    require('core.format').format()
end, opts 'Code: format buffer')
