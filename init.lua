vim.g.mapleader = " "
vim.keymap.set("n", "<leader>ft", vim.cmd.Ex)

vim.cmd [[packadd packer.nvim]]

require("packer").startup(function(use)
	use("wbthomason/packer.nvim")
	use({ "nvim-telescope/telescope.nvim", requires = { { "nvim-lua/plenary.nvim" } } })
	use({ 'nvim-telescope/telescope-ui-select.nvim' })
	use({
		"rose-pine/neovim",
		as = "rose-pine",
		config = function()
			vim.cmd("colorscheme rose-pine")
		end
	})
	use({"nvim-treesitter/nvim-treesitter", branch = "main", run = ":TSUpdate" })
	use({ 'neovim/nvim-lspconfig' })
	use({ 'hrsh7th/nvim-cmp' })
	use({ 'hrsh7th/cmp-nvim-lsp' })
	use({ "mason-org/mason.nvim" })
	use({
		"mason-org/mason-lspconfig.nvim",
		run = function()
			require("mason-lspconfig").setup({
				automatic_installation = false,
				automatic_setup = false,
				automatic_enable = false,
				handlers = false
			});
		end
	});
	use({
		"L3MON4D3/LuaSnip",
		run = "make install_jsregexp"
	})
	use("nvim-lua/plenary.nvim")
	use({
		"ThePrimeagen/harpoon",
		branch = "harpoon2",
		requires = { { "nvim-lua/plenary.nvim" } }
	})

	use({
		"mfussenegger/nvim-dap",
		requires = {
			{ "rcarriga/nvim-dap-ui" },
			{ "theHamsta/nvim-dap-virtual-text" },
			{ "nvim-neotest/nvim-nio" }
		}
	});
	use({
		"iamcco/markdown-preview.nvim",
		run = function() vim.fn["mkdp#util#install"]() end,
	});
	use({
		"stevearc/conform.nvim"
	});
end)

vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = false
vim.opt.smartindent = false

vim.cmd("set relativenumber number")
vim.cmd("set mouse=")
