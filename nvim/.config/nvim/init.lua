require 'core.keymaps'
require 'core.options'
require 'core.autocmds'

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
    local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
    if vim.v.shell_error ~= 0 then
        error('Error cloning lazy.nvim:\n' .. out)
    end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup {
    require 'plugins.catppuccin',
    require 'plugins.lualine',
    require 'plugins.treesitter',
    require 'plugins.telescope',
    require 'plugins.which-key',
    require 'plugins.mini-icons',
    require 'plugins.lspconfig',
    require 'plugins.blink',
    require 'plugins.conform',
    require 'plugins.rustaceanvim',
    require 'plugins.gitsigns',
    require 'plugins.nvim-dap-ui',
}

vim.cmd.colorscheme 'catppuccin'
