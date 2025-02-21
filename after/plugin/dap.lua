local dap = require("dap");
local ui = require("dapui");

package.path = package.path .. ";" .. vim.fn.stdpath("config") .. "/?.lua";

require("dapui").setup();
require("nvim-dap-virtual-text").setup();

vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint);

vim.keymap.set("n", "<leader>de", function()
  require("dapui").eval(nil, { enter = true })
end
);

vim.keymap.set("n", "<leader>dc", dap.continue);
vim.keymap.set("n", "<leader>dsi", dap.step_into);
vim.keymap.set("n", "<leader>dso", dap.step_out);
vim.keymap.set("n", "<leader>df", dap.step_over);
vim.keymap.set("n", "<leader>dr", dap.restart);

dap.listeners.before.attach.dapui_config = function()
  ui.open()
end

dap.listeners.before.launch.dapui_config = function()
  ui.open()
end

dap.listeners.before.event_terminated.dapui_config = function()
  ui.close()
end

dap.listeners.before.event_exited.dapui_config = function()
  ui.close()
end

dap.adapters.gdb = {
  type = "executable",
  command = "gdb",
  args = { "--interpreter=dap", "--eval-command", "set print pretty on" }
}

dap.configurations.c = {
  {
    name = "Launch",
    type = "gdb",
    request = "launch",
    program = function()
      local cwd = vim.fn.getcwd();
      local file = io.open(cwd .. "/project.json");
      if (file ~= nil) then
        local json = require("json");
        local data = file:read("*all");
        file:close();
        local projects = json.parse(data);
        if (projects ~= nil) then
          local str = "";
          for k, v in pairs(projects.projects) do
            if (type(v) == "string") then
              str = str .. tostring(k) .. ": " .. v .. '\n';
            else
              str = str .. tostring(k) .. ": " .. v.name .. '\n';
            end
          end
          local id = tonumber(vim.fn.input(str .. "Select Project "));
          local project = {};
          if (type(projects.projects[id]) == "table") then
            project = projects.projects[id];
          else
            local projectFile = io.open(cwd .. "/" .. projects.projects[id] .. "/project.json");
            if (projectFile ~= nil) then
              local projectData = projectFile:read("*all");
              project = json.parse(projectData);
            else
              print("\ncant find project's project.json");
              return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
            end
          end
          local file = cwd .. "/" .. project.name .. "/bin/" .. project.out;
          return file;
        end
      end
      return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
    end,
    cwd = "${workspaceFolder}",
    stopAtBeginningOfMainSubprogram = false,
  },
}

dap.configurations.cpp = dap.configurations.c;
