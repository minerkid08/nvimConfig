vim.opt.signcolumn = "yes"

require("mason").setup();
require("mason-lspconfig").setup();

local lspconfig_defaults = require("lspconfig").util.default_config
lspconfig_defaults.capabilities = vim.tbl_deep_extend(
	"force",
	lspconfig_defaults.capabilities,
	require("cmp_nvim_lsp").default_capabilities()
)

vim.api.nvim_create_autocmd("LspAttach", {
	desc = "LSP actions",
	callback = function(event)
		local opts = { buffer = event.buf }

		vim.keymap.set("n", "<leader>h", vim.lsp.buf.hover, opts)
		vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, opts)
		vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, opts)
		vim.keymap.set("n", "<leader>gD", vim.lsp.buf.declaration, opts)
		vim.keymap.set("n", "<leader>gi", vim.lsp.buf.implementation, opts)
		vim.keymap.set("n", "<leader>go", vim.lsp.buf.type_definition, opts)
		vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, opts)
		vim.keymap.set("n", "<leader>gs", vim.lsp.buf.signature_help, opts)
		vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, opts)
		vim.keymap.set("n", "<leader>fm", vim.lsp.buf.format, opts)
		--vim.keymap.set("n", "<leader>f2", require("conform").format, opts)
		vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
	end,
})

local luasnip = require("luasnip")
local cmp = require("cmp")

cmp.setup({
	sources = {
		{ name = "nvim_lsp" },
	},
	snippet = {
		expand = function(args)
			luasnip.lsp_expand(args.body);
		end
	},
	mapping = cmp.mapping.preset.insert({
		["<Tab>"] = cmp.mapping(function(fallback)
			if (cmp.visible()) then
				cmp.select_next_item()
			elseif (luasnip.locally_jumpable(1)) then
				luasnip.jump(1)
			else
				fallback();
			end
		end, { "i" }),
		["<S-Tab>"] = cmp.mapping(function(fallback)
			if (cmp.visible()) then
				cmp.select_prev_item()
			elseif (luasnip.locally_jumpable(-1)) then
				luasnip.jump(-1)
			else
				fallback();
			end
		end, { "i" }),
		["<CR>"] = cmp.mapping(function(fallback)
			if (cmp.visible()) then
				if (luasnip.expandable()) then
					luasnip.expand()
				else
					cmp.confirm({ behavior = cmp.ConfirmBehavior.insert, select = true })
				end
			else
				fallback();
			end
		end, { "i" }),
	}),
})

local util = require("lspconfig.util");

local fqbn = "";

local cwd = vim.fn.getcwd();
local file = io.open(cwd .. "/arduino.cfg");
if (file ~= nil) then
	fqbn = file:read("*l");
	file:close();
end

if (fqbn == "") then
	vim.lsp.config("clangd", {});
else
	vim.lsp.config("clangd", { filetypes = {} });
end
vim.lsp.config("kotlin_language_server", {});
vim.lsp.config("ts_ls", {});
vim.lsp.config("lua_ls", {
	on_init = function(client)
		if client.workspace_folders then
			local path = client.workspace_folders[1].name
			if path ~= vim.fn.stdpath("config") and (vim.loop.fs_stat(path .. "/.luarc.json") or vim.loop.fs_stat(path .. "/.luarc.jsonc")) then
				return
			end
		end

		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
			runtime = {
				-- Tell the language server which version of Lua you"re using
				-- (most likely LuaJIT in the case of Neovim)
				version = "LuaJIT"
			},
			-- Make the server aware of Neovim runtime files
			workspace = {
				checkThirdParty = false,
				library = {
					vim.env.VIMRUNTIME
					-- Depending on the usage, you might want to add additional paths here.
					-- "${3rd}/luv/library"
					-- "${3rd}/busted/library",
				}
				-- or pull in all of "runtimepath". NOTE: this is a lot slower and will cause issues when working on your own configuration (see https://github.com/neovim/nvim-lspconfig/issues/3189)
				-- library = vim.api.nvim_get_runtime_file("", true)
			}
		})
	end,
	settings = {
		Lua = {}
	}
})


local filetypes = { "arduino" };
if (fqbn ~= "") then
	table.insert(filetypes, "cpp");
end

vim.lsp.config("arduino_language_server", {
	filetypes = filetypes,
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		on_dir(util.root_pattern('*.ino')(fname))
	end,
	cmd = {
		"arduino-language-server",
		"-clangd", "/bin/clangd",
		"-cli", "/bin/arduino-cli",
		"-cli-config", "$HOME/.arduino15/arduino-cli.yaml",
		"-fqbn", fqbn
	},
	capabilities = {
		textDocument = {
			semanticTokens = vim.NIL,
		},
		workspace = {
			semanticTokens = vim.NIL,
		},
	},
})
require("conform").setup({
	formatters_by_ft = {
		python = { "black" }
	}
});

file = io.open(cwd .. "/schemas.json");
if (file ~= nil) then
	local json = require("json");
	local data = file:read("*all");
	file:close();
	local schemas = json.parse(data);
	if (schemas ~= nil) then
		for _, v in pairs(schemas) do
			v.url = cwd .. "/" .. v.url;
		end
		vim.lsp.config("jsonls", {
			settings = {
				json = {
					schemas = schemas,
					validate = {
						enable = true
					}
				}
			}
		});
	end
else
	vim.lsp.config("jsonls", {});
end
