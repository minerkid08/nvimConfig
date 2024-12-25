local harpoon = require("harpoon")

harpoon:setup()

vim.keymap.set("n", "<leader>hm", function() harpoon:list():add() end)
vim.keymap.set("n", "<leader>hc", function() harpoon:list():clear() end)
vim.keymap.set("n", "<leader>fh", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
