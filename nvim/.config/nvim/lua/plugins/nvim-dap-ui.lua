return {
    'mfussenegger/nvim-dap',
    dependencies = {
        'nvim-neotest/nvim-nio',
        'rcarriga/nvim-dap-ui',
        'theHamsta/nvim-dap-virtual-text',
    },
    keys = {
        {
            '<leader>Db',
            function()
                require('dap').toggle_breakpoint()
            end,
            desc = 'Debug: Toggle breakpoint',
        },
        {
            '<leader>Dc',
            function()
                require('dap').continue()
            end,
            desc = 'Debug: Continue',
        },
        {
            '<leader>Dq',
            function()
                require('dap').terminate()
            end,
            desc = 'Debug: Terminate',
        },
        {
            '<leader>Do',
            function()
                require('dap').step_over()
            end,
            desc = 'Debug: Step over',
        },
        {
            '<leader>Di',
            function()
                require('dap').step_into()
            end,
            desc = 'Debug: Step into',
        },
        {
            '<leader>DO',
            function()
                require('dap').step_out()
            end,
            desc = 'Debug: Step out',
        },
        {
            '<F9>',
            function()
                require('dap').toggle_breakpoint()
            end,
            desc = '[D]ebug [B]reakpoint Toggle',
        },
        {
            '<leader>DB',
            function()
                require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
            end,
            desc = '[D]ebug Conditional [B]reakpoint',
        },
        {
            '<leader>Dl',
            function()
                require('dap').set_breakpoint(nil, nil, vim.fn.input 'Log point message: ')
            end,
            desc = '[D]ebug [L]og Point',
        },
        {
            '<F5>',
            function()
                require('dap').continue()
            end,
            desc = '[D]ebug [C]ontinue',
        },
        {
            '<leader>Dp',
            function()
                require('dap').pause()
            end,
            desc = '[D]ebug [P]ause',
        },
        {
            '<leader>Dr',
            function()
                require('dap').restart()
            end,
            desc = '[D]ebug [R]estart',
        },
        {
            '<S-F5>',
            function()
                require('dap').terminate()
            end,
            desc = '[D]ebug [Q]uit',
        },
        {
            '<F10>',
            function()
                require('dap').step_over()
            end,
            desc = '[D]ebug Step [O]ver',
        },
        {
            '<F11>',
            function()
                require('dap').step_into()
            end,
            desc = '[D]ebug Step [I]nto',
        },
        {
            '<S-F11>',
            function()
                require('dap').step_out()
            end,
            desc = '[D]ebug Step [O]ut',
        },
        {
            '<leader>Du',
            function()
                require('dapui').toggle()
            end,
            desc = '[D]ebug [U]I Toggle',
        },
        {
            '<leader>De',
            function()
                require('dapui').eval()
            end,
            mode = { 'n', 'v' },
            desc = '[D]ebug [E]valuate Expression',
        },
        {
            '<leader>DR',
            function()
                require('dap').repl.toggle()
            end,
            desc = '[D]ebug REPL Toggle',
        },
        {
            '<leader>Df',
            function()
                require('dap').focus_frame()
            end,
            desc = '[D]ebug Focus [F]rame',
        },
        {
            '<leader>Dw',
            function()
                require('dap.ui.widgets').hover()
            end,
            desc = '[D]ebug [W]idgets Hover',
        },
    },
    config = function()
        local dap, dapui = require 'dap', require 'dapui'

        -- Setup DAP UI
        dapui.setup()
        require('nvim-dap-virtual-text').setup()

        -- Automatically open/close DAP UI
        dap.listeners.after.event_initialized['dapui_config'] = function()
            dapui.open()
        end
        dap.listeners.before.event_terminated['dapui_config'] = function()
            dapui.close()
        end
        dap.listeners.before.event_exited['dapui_config'] = function()
            dapui.close()
        end

        vim.fn.sign_define('DapBreakpoint', { text = '🛑', texthl = '', linehl = '', numhl = '' })
    end,
}
