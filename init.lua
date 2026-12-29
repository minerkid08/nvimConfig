-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out,                            "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.keymap.set("n", "<leader>ft", vim.cmd.Ex)

vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = false
vim.opt.smartindent = false

vim.cmd("set relativenumber number")
vim.cmd("set mouse=")

-- Setup lazy.nvim
require("lazy").setup({
	spec = {
		-- import your plugins
		{
			"nvim-telescope/telescope.nvim",
			requires = { "nvim-lua/plenary.nvim" }
		},
		{
			"nvim-telescope/telescope-ui-select.nvim"
		},
		{
			"rose-pine/neovim",
			config = function()
				vim.cmd("colorscheme rose-pine")
			end
		},
		{ "nvim-treesitter/nvim-treesitter" },
		{ 'neovim/nvim-lspconfig' },
		{ 'hrsh7th/nvim-cmp' },
		{ 'hrsh7th/cmp-nvim-lsp' },
		{ "mason-org/mason.nvim" },
		{
			"mason-org/mason-lspconfig.nvim",
			opts = {},
			requires = {
				{ "mason-org/mason.nvim", opts = {} },
				"neovim/nvim-lspconfig",
			},
		},
		{
			"nvim-lua/plenary.nvim"
		},
		{
			"mfussenegger/nvim-dap",
			requires = {
				{ "rcarriga/nvim-dap-ui" },
				{ "theHamsta/nvim-dap-virtual-text" },
				{ "nvim-neotest/nvim-nio" }
			}
		},
		{ "rcarriga/nvim-dap-ui" },
		{
			"stevearc/conform.nvim"
		},
		{
			"nvim-neotest/nvim-nio"
		},
		{
			"theHamsta/nvim-dap-virtual-text"
		},
		{
			"L3MON4D3/LuaSnip",
			version = "v2.*",
			build = "make install_jsregexp"
		}
	},
	-- automatically check for plugin updates
	checker = { enabled = true },
})
