local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, {})
vim.keymap.set("n", "<leader>fg", builtin.git_files, {})
require("telescope").load_extension("ui-select")


local cwd = vim.fn.getcwd();
local file = io.open(cwd .. "/tsIgnore.json");
if (file ~= nil) then
	local json = require("json");
	local data = file:read("*all");
	file:close();
	local patterns = json.parse(data);
	require("telescope").setup({
		defaults = {
			file_ignore_patterns = patterns
		}
	})
end
