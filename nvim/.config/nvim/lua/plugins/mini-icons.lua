-- One icon provider for everything. Plugins that ask for nvim-web-devicons
-- (lualine, telescope) get mini.icons through its compatibility shim.
return {
    'nvim-mini/mini.icons',
    lazy = true,
    opts = {},
    init = function()
        package.preload['nvim-web-devicons'] = function()
            require('mini.icons').mock_nvim_web_devicons()
            return package.loaded['nvim-web-devicons']
        end
    end,
}
