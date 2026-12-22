-- https://github.com/mfussenegger/nvim-dap
-- https://github.com/rcarriga/nvim-dap-ui

return { -- Debugger
  "mfussenegger/nvim-dap",
  cmd = "DapInstallAdapters",
  keys = {
    {
      "<F7>",
      function()
        require("dapui").toggle()
      end,
      desc = "[Debugger] Toggle last session result",
    },
    {
      "<F5>",
      function()
        require("dap").continue()
      end,
      desc = "[Debugger] Continue",
    },
    {
      "<F1>",
      function()
        require("dap").step_into()
      end,
      desc = "[Debugger] Step into",
    },
    {
      "<F2>",
      function()
        require("dap").step_over()
      end,
      desc = "[Debugger] Step over",
    },
    {
      "<F3>",
      function()
        require("dap").step_out()
      end,
      desc = "[Debugger] Step out",
    },
    {
      "<leader>bb",
      function()
        require("dap").toggle_breakpoint()
      end,
      desc = "[Debugger] Toggle breakpoint",
    },
    {
      "<leader>bc",
      function()
        require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end,
      desc = "[Debugger] Set breakpoint condition",
    },
  },
  dependencies = {
    "rcarriga/nvim-dap-ui",
    -- config = true runs mason.setup(), which initialises the package
    -- registry. Without it install_adapters below can only see packages that
    -- are already installed.
    { "mason-org/mason.nvim", config = true },
    "theHamsta/nvim-dap-virtual-text",
    "nvim-neotest/nvim-nio",
  },
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")

    dapui.setup()
    require("nvim-dap-virtual-text").setup({})

    -- mason-nvim-dap's ensure_installed silently does nothing against
    -- mason.nvim v2, so drive the registry directly instead.
    local function install_adapters(names)
      local ok, registry = pcall(require, "mason-registry")

      if not ok then
        return
      end

      registry.refresh(function()
        for _, name in ipairs(names) do
          -- not `package`: that name shadows Lua's standard library table
          local found, pkg = pcall(registry.get_package, name)

          if not found then
            -- Silently skipping here once hid a genuine misconfiguration
            -- for a whole stage, so say so loudly instead.
            vim.notify("DAP adapter not found in the Mason registry: " .. name, vim.log.levels.WARN)
          elseif not pkg:is_installed() then
            vim.notify("Installing DAP adapter: " .. name, vim.log.levels.INFO)
            pkg:install()
          end
        end
      end)
    end

    vim.api.nvim_create_user_command("DapInstallAdapters", function()
      -- codelldb is picked up automatically by rustaceanvim
      install_adapters({ "js-debug-adapter", "codelldb", "netcoredbg" })
    end, { desc = "Install missing DAP adapters with Mason" })

    require("pcf.dap.javascript").setup()
    require("pcf.dap.dotnet").setup()

    -- Auto open/close dap-ui
    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end
  end,
}
